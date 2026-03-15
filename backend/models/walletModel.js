const db = require('../config/db');

async function getOrCreateWallet(userId) {
  const existing = await db.query('SELECT * FROM wallets WHERE user_id = $1 LIMIT 1', [userId]);
  if (existing.rows.length > 0) {
    return existing.rows[0];
  }

  const created = await db.query(
    'INSERT INTO wallets (user_id, balance, promotional_balance, redeemable_balance) VALUES ($1, 0, 0, 0) RETURNING *',
    [userId]
  );

  return created.rows[0];
}

async function getWalletHistory(userId) {
  const query = `
    SELECT wt.id, wt.transaction_type, wt.amount, wt.description, wt.created_at
    FROM wallet_transactions wt
    JOIN wallets w ON w.id = wt.wallet_id
    WHERE w.user_id = $1
    ORDER BY wt.created_at DESC
  `;
  const { rows } = await db.query(query, [userId]);
  return rows;
}

module.exports = { getOrCreateWallet, getWalletHistory };
