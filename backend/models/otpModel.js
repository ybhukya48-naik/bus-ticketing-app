const db = require('../config/db');

async function storeOtp({ phoneNumber, otpCode, expiresAt }) {
  const query = `
    INSERT INTO otp_verifications (phone_number, otp_code, expires_at)
    VALUES ($1, $2, $3)
  `;
  await db.query(query, [phoneNumber, otpCode, expiresAt]);
}

async function fetchLatestActiveOtp(phoneNumber) {
  const query = `
    SELECT id, otp_code, expires_at, is_used
    FROM otp_verifications
    WHERE phone_number = $1
    ORDER BY created_at DESC
    LIMIT 1
  `;
  const { rows } = await db.query(query, [phoneNumber]);
  return rows[0] || null;
}

async function markOtpUsed(id) {
  await db.query('UPDATE otp_verifications SET is_used = TRUE WHERE id = $1', [id]);
}

module.exports = { storeOtp, fetchLatestActiveOtp, markOtpUsed };
