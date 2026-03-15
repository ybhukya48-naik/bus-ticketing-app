const { Pool } = require('pg');

const connectionString =
  process.env.DATABASE_URL ||
  process.env.POSTGRES_URL ||
  process.env.POSTGRESQL_URL ||
  process.env.PG_CONNECTION_STRING;

if (!connectionString || !connectionString.trim()) {
  throw new Error(
    'Database connection string is missing. Set DATABASE_URL (or POSTGRES_URL/POSTGRESQL_URL/PG_CONNECTION_STRING) in environment variables.'
  );
}

const pool = new Pool({
  connectionString
});

module.exports = {
  query: (text, params) => pool.query(text, params),
  pool
};
