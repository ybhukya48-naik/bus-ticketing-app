const db = require('../config/db');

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

module.exports = { lockSeats, releaseSeats };
