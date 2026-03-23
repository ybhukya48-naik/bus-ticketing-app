const db = require('../config/db');
const { sendPushNotification } = require('./notificationService');

async function triggerSosAlert({ userId, scheduleId, busId, latitude, longitude, message, severity = 'high' }) {
  const insertRes = await db.query(
    `
    INSERT INTO emergency_alerts (
      user_id, schedule_id, bus_id, severity, message, latitude, longitude, status
    )
    VALUES ($1, $2, $3, $4, $5, $6, $7, 'open')
    RETURNING *
    `,
    [
      userId,
      scheduleId || null,
      busId || null,
      String(severity || 'high').toLowerCase(),
      message || 'Passenger requested emergency assistance',
      latitude || null,
      longitude || null,
    ]
  );

  const alert = insertRes.rows[0];

  const controlMessage = `SOS from user ${userId}. Bus: ${busId || 'N/A'}, Schedule: ${scheduleId || 'N/A'}.`;
  await db.query(
    `
    INSERT INTO notifications (user_id, title, message, is_read)
    VALUES ($1, $2, $3, FALSE)
    `,
    [userId, 'SOS submitted', 'Emergency alert sent to control room team.']
  );

  const userRes = await db.query('SELECT fcm_token FROM users WHERE id = $1 LIMIT 1', [userId]);
  const fcmToken = userRes.rows[0]?.fcm_token || null;

  if (fcmToken) {
    try {
      await sendPushNotification({
        fcmToken,
        title: 'SOS received',
        body: 'Control room has been alerted. Stay calm, help is being coordinated.',
        data: {
          type: 'sos_ack',
          alertId: String(alert.id),
        },
      });
    } catch (_) {
      // Persisted alert + notification are sufficient for reliability.
    }
  }

  return {
    alertId: alert.id,
    status: alert.status,
    controlRoomMessage: controlMessage,
    createdAt: alert.created_at,
  };
}

module.exports = { triggerSosAlert };
