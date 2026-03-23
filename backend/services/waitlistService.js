const db = require('../config/db');
const { sendPushNotification } = require('./notificationService');
const { suggestSeats, lockSeats } = require('./seatService');

async function joinWaitlist({ scheduleId, userId, requestedSeatCount = 1, distanceKm = 0, isFreeTravel = false }) {
  const seatCount = Math.max(1, Number(requestedSeatCount) || 1);

  const existingRes = await db.query(
    `
    SELECT id, status
    FROM seat_waitlist
    WHERE schedule_id = $1
      AND user_id = $2
      AND status IN ('waiting', 'notified')
    ORDER BY created_at DESC
    LIMIT 1
    `,
    [scheduleId, userId]
  );

  if (existingRes.rows[0]) {
    return {
      waitlistId: existingRes.rows[0].id,
      status: existingRes.rows[0].status,
      alreadyJoined: true,
    };
  }

  const insertRes = await db.query(
    `
    INSERT INTO seat_waitlist (schedule_id, user_id, requested_seat_count, distance_km, is_free_travel, status)
    VALUES ($1, $2, $3, $4, $5, 'waiting')
    RETURNING id, status, created_at
    `,
    [scheduleId, userId, seatCount, Number(distanceKm) || 0, Boolean(isFreeTravel)]
  );

  return {
    waitlistId: insertRes.rows[0].id,
    status: insertRes.rows[0].status,
    joinedAt: insertRes.rows[0].created_at,
    alreadyJoined: false,
  };
}

async function listWaitlist({ scheduleId }) {
  const { rows } = await db.query(
    `
    SELECT id, user_id, requested_seat_count, distance_km, is_free_travel, status, created_at
    FROM seat_waitlist
    WHERE schedule_id = $1
      AND status IN ('waiting', 'notified')
    ORDER BY distance_km DESC, created_at ASC
    `,
    [scheduleId]
  );
  return rows;
}

async function notifyUserForSeatOpportunity({ userId, scheduleId, seats, waitlistId }) {
  const title = 'Seats available now';
  const message = `Seats ${seats.join(', ')} are temporarily locked for you. Complete booking within 5 minutes.`;

  await db.query(
    `
    INSERT INTO notifications (user_id, title, message, is_read)
    VALUES ($1, $2, $3, FALSE)
    `,
    [userId, title, message]
  );

  const userRes = await db.query('SELECT fcm_token FROM users WHERE id = $1 LIMIT 1', [userId]);
  const fcmToken = userRes.rows[0]?.fcm_token || null;

  if (fcmToken) {
    try {
      await sendPushNotification({
        fcmToken,
        title,
        body: message,
        data: {
          type: 'seat_waitlist_opportunity',
          scheduleId: String(scheduleId),
          waitlistId: String(waitlistId),
        },
      });
    } catch (_) {
      // Notification persistence is primary; push failures should not block flow.
    }
  }
}

async function processWaitlistForSchedule(scheduleId) {
  const waitingRes = await db.query(
    `
    SELECT id, user_id, requested_seat_count, distance_km, is_free_travel
    FROM seat_waitlist
    WHERE schedule_id = $1
      AND status = 'waiting'
    ORDER BY distance_km DESC, created_at ASC
    LIMIT 25
    `,
    [scheduleId]
  );

  const processed = [];

  for (const entry of waitingRes.rows) {
    const seatCount = Number(entry.requested_seat_count) || 1;

    let suggestion;
    try {
      suggestion = await suggestSeats({
        scheduleId,
        seatCount,
        distanceKm: Number(entry.distance_km) || 0,
        isFreeTravel: Boolean(entry.is_free_travel),
      });
    } catch (_) {
      continue;
    }

    if (!suggestion.recommendedSeats || suggestion.recommendedSeats.length < seatCount) {
      continue;
    }

    try {
      await lockSeats({
        scheduleId,
        seats: suggestion.recommendedSeats,
        userId: entry.user_id,
        lockMinutes: 5,
      });
    } catch (_) {
      continue;
    }

    await db.query(
      `
      UPDATE seat_waitlist
      SET status = 'notified',
          notified_at = NOW(),
          expires_at = NOW() + INTERVAL '5 minutes',
          updated_at = NOW()
      WHERE id = $1
      `,
      [entry.id]
    );

    await notifyUserForSeatOpportunity({
      userId: entry.user_id,
      scheduleId,
      seats: suggestion.recommendedSeats,
      waitlistId: entry.id,
    });

    processed.push({
      waitlistId: entry.id,
      userId: entry.user_id,
      seats: suggestion.recommendedSeats,
    });
  }

  return { processedCount: processed.length, processed };
}

module.exports = {
  joinWaitlist,
  listWaitlist,
  processWaitlistForSchedule,
};
