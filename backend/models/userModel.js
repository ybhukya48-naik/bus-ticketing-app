const db = require('../config/db');

async function createUser({ phone, email, name }) {
  const query = `
    INSERT INTO users (phone, phone_number, email, full_name, name, auth_provider)
    VALUES ($1, $1, $2, $3, $3, 'phone_otp')
    ON CONFLICT (phone_number) DO UPDATE
    SET email = EXCLUDED.email,
        full_name = EXCLUDED.full_name,
        name = EXCLUDED.name,
        auth_provider = 'phone_otp',
        updated_at = NOW()
    RETURNING id, phone_number, email, name, full_name, username, auth_provider
  `;
  const { rows } = await db.query(query, [phone, email || null, name || null]);
  await ensureUserProfile(rows[0].id);
  return rows[0];
}

async function findUserByPhone(phone) {
  const { rows } = await db.query(
    `SELECT id, phone, phone_number, email, full_name, name, username, password_hash,
            google_sub, google_id, auth_provider
     FROM users
     WHERE phone_number = $1 OR phone = $1
     LIMIT 1`,
    [phone]
  );
  return rows[0] || null;
}

async function createPasswordUser({ username, passwordHash, phone, email, name }) {
  const query = `
    INSERT INTO users (username, password_hash, phone, phone_number, email, full_name, name, auth_provider)
    VALUES ($1, $2, $3, $3, $4, $5, $5, 'password')
    RETURNING id, phone_number, email, name, full_name, username, password_hash, auth_provider
  `;
  const values = [username, passwordHash, phone || null, email || null, name || null];
  try {
    const { rows } = await db.query(query, values);
    await ensureUserProfile(rows[0].id);
    return rows[0];
  } catch (err) {
    // Handle unique constraint violations
    if (err.code === '23505') { // Unique constraint violation
      if (err.constraint === 'users_phone_number_key' || err.constraint === 'users_phone_key') {
        const error = new Error('Phone number already registered');
        error.statusCode = 409;
        throw error;
      }
      if (err.constraint === 'users_email_key') {
        const error = new Error('Email already registered');
        error.statusCode = 409;
        throw error;
      }
      if (err.constraint === 'users_username_key') {
        const error = new Error('Username already exists');
        error.statusCode = 409;
        throw error;
      }
    }
    throw err;
  }
}

async function findUserByIdentifier(identifier) {
  const query = `
    SELECT id, phone, phone_number, email, full_name, name, username, password_hash,
           google_sub, google_id, auth_provider
    FROM users
    WHERE lower(username) = lower($1)
       OR phone_number = $1
       OR phone = $1
       OR lower(email) = lower($1)
    LIMIT 1
  `;
  const { rows } = await db.query(query, [identifier]);
  return rows[0] || null;
}

async function findUserByGoogleSub(googleSub) {
  const query = `
    SELECT id, phone, phone_number, email, full_name, name, username, password_hash,
           google_sub, google_id, auth_provider
    FROM users
    WHERE google_sub = $1 OR google_id = $1
    LIMIT 1
  `;
  const { rows } = await db.query(query, [googleSub]);
  return rows[0] || null;
}

async function upsertGoogleUser({ googleSub, email, name }) {
  const query = `
    INSERT INTO users (google_sub, google_id, email, full_name, name, auth_provider)
    VALUES ($1, $1, $2, $3, $3, 'google')
    ON CONFLICT (google_sub) DO UPDATE
    SET email = EXCLUDED.email,
        full_name = EXCLUDED.full_name,
        name = EXCLUDED.name,
        google_id = EXCLUDED.google_id,
        auth_provider = 'google',
        updated_at = NOW()
    RETURNING id, phone_number, email, name, full_name, username, auth_provider
  `;
  const { rows } = await db.query(query, [googleSub, email || null, name || null]);
  await ensureUserProfile(rows[0].id);
  return rows[0] || null;
}

async function updateLastLogin(userId) {
  await db.query('UPDATE users SET last_login = NOW(), updated_at = NOW() WHERE id = $1', [userId]);
}

async function ensureUserProfile(userId) {
  await db.query(
    `INSERT INTO user_profiles (user_id)
     VALUES ($1)
     ON CONFLICT (user_id) DO NOTHING`,
    [userId]
  );
}

async function getUserWithProfileById(userId) {
  const query = `
    SELECT
      u.id,
      u.name,
      u.full_name,
      u.email,
      u.phone_number,
      u.username,
      u.auth_provider,
      u.last_login,
      up.city,
      up.saved_passengers,
      up.wallet_balance
    FROM users u
    LEFT JOIN user_profiles up ON up.user_id = u.id
    WHERE u.id = $1
    LIMIT 1
  `;

  const { rows } = await db.query(query, [userId]);
  return rows[0] || null;
}

module.exports = {
  createUser,
  findUserByPhone,
  createPasswordUser,
  findUserByIdentifier,
  findUserByGoogleSub,
  upsertGoogleUser,
  updateLastLogin,
  ensureUserProfile,
  getUserWithProfileById,
};
