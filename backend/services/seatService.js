const db = require('../config/db');

function normalizeDistance(distanceKm) {
  const distance = Number(distanceKm) || 0;
  if (distance >= 100) return 'long';
  if (distance >= 40) return 'medium';
  return 'short';
}

async function suggestSeats({ scheduleId, seatCount = 1, distanceKm = 0, isFreeTravel = false }) {
  const count = Math.max(1, Number(seatCount) || 1);

  const seatsRes = await db.query(
    `
    SELECT seat_number, row_no, column_no, deck, seat_type, is_female_reserved
    FROM seats
    WHERE schedule_id = $1
      AND is_booked = FALSE
      AND (
        status = 'available'
        OR status = 'female_reserved'
        OR (status = 'locked' AND (locked_until IS NULL OR locked_until <= NOW()))
      )
    ORDER BY row_no ASC, column_no ASC
    `,
    [scheduleId]
  );

  const availableSeats = seatsRes.rows;
  if (availableSeats.length < count) {
    const error = new Error('Not enough seats available for smart allocation');
    error.statusCode = 409;
    throw error;
  }

  const travelClass = normalizeDistance(distanceKm);
  const middleIndex = Math.floor(availableSeats.length / 2);

  let ordered = availableSeats;
  if (travelClass === 'long') {
    // Prefer front and lower deck for long-distance comfort.
    ordered = [...availableSeats].sort((a, b) => {
      if (a.deck !== b.deck) {
        return a.deck === 'lower' ? -1 : 1;
      }
      return a.row_no - b.row_no;
    });
  } else if (travelClass === 'short') {
    // Keep prime seats for long-distance by assigning rear seats first.
    ordered = [...availableSeats].sort((a, b) => {
      if (a.deck !== b.deck) {
        return a.deck === 'upper' ? -1 : 1;
      }
      return b.row_no - a.row_no;
    });
  } else {
    // Medium-distance passengers get balanced allocation around center rows.
    ordered = [...availableSeats].sort((a, b) => {
      const da = Math.abs(a.row_no - middleIndex);
      const dbv = Math.abs(b.row_no - middleIndex);
      return da - dbv;
    });
  }

  const recommended = ordered.slice(0, count).map((seat) => seat.seat_number);
  const strategy = isFreeTravel
    ? 'balanced_general_pool'
    : (travelClass === 'long' ? 'long_distance_priority' : 'standard_priority');

  return {
    recommendedSeats: recommended,
    strategy,
    travelClass,
    availableSeats: availableSeats.length,
  };
}

async function lockSeats({ scheduleId, seats, userId, lockMinutes = 5 }) {
  const client = await db.pool.connect();
  try {
    await client.query('BEGIN');

    const rowsRes = await client.query(
      `
      SELECT id, seat_number, is_booked, status, locked_until, locked_by_user
      FROM seats
      WHERE schedule_id = $1 AND seat_number = ANY($2::text[])
      FOR UPDATE
      `,
      [scheduleId, seats]
    );

    if (rowsRes.rows.length !== seats.length) {
      throw Object.assign(new Error('Some selected seats are invalid'), { statusCode: 400 });
    }

    const now = Date.now();
    const unavailable = rowsRes.rows.find((row) => {
      if (row.is_booked || row.status === 'booked' || row.status === 'blocked') {
        return true;
      }
      if (row.status === 'locked' && row.locked_until && new Date(row.locked_until).getTime() > now) {
        return row.locked_by_user !== userId;
      }
      return false;
    });

    if (unavailable) {
      throw Object.assign(new Error(`Seat ${unavailable.seat_number} is unavailable`), { statusCode: 409 });
    }

    await client.query(
      `
      UPDATE seats
      SET status = 'locked',
          locked_until = NOW() + ($3 || ' minutes')::interval,
          locked_by_user = $4,
          updated_at = NOW()
      WHERE schedule_id = $1
        AND seat_number = ANY($2::text[])
      `,
      [scheduleId, seats, String(lockMinutes), userId]
    );

    await client.query('COMMIT');
    return { locked: true, expiresInMinutes: lockMinutes, seats };
  } catch (error) {
    await client.query('ROLLBACK');
    throw error;
  } finally {
    client.release();
  }
}

async function releaseSeats({ scheduleId, seats, userId = null }) {
  const values = [scheduleId, seats];
  let where = 'schedule_id = $1 AND seat_number = ANY($2::text[])';

  if (userId) {
    values.push(userId);
    where += ' AND locked_by_user = $3';
  }

  await db.query(
    `
    UPDATE seats
    SET status = 'available',
        locked_until = NULL,
        locked_by_user = NULL,
        updated_at = NOW()
    WHERE ${where}
      AND is_booked = FALSE
    `,
    values
  );

  return { released: true };
}

async function releaseExpiredLocks(scheduleId) {
  const result = await db.query(
    `
    UPDATE seats
    SET status = 'available',
        locked_until = NULL,
        locked_by_user = NULL,
        updated_at = NOW()
    WHERE schedule_id = $1
      AND status = 'locked'
      AND locked_until IS NOT NULL
      AND locked_until <= NOW()
      AND is_booked = FALSE
    `,
    [scheduleId]
  );

  return { releasedSeats: result.rowCount || 0 };
}

module.exports = { lockSeats, releaseSeats, suggestSeats, releaseExpiredLocks };
