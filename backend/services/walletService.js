const db = require('../config/db');
const { getOrCreateWallet, getWalletHistory } = require('../models/walletModel');

async function walletBalance(userId) {
  return getOrCreateWallet(userId);
}

async function walletHistory(userId) {
  return getWalletHistory(userId);
}

async function transferCredits({ userId, amount, description }) {
  if (amount <= 0) {
    const error = new Error('Transfer amount should be greater than zero');
    error.statusCode = 400;
    throw error;
  }

  const client = await db.pool.connect();
  try {
    await client.query('BEGIN');

    const walletResult = await client.query('SELECT * FROM wallets WHERE user_id = $1 FOR UPDATE', [userId]);
    if (walletResult.rows.length === 0) {
      throw Object.assign(new Error('Wallet does not exist'), { statusCode: 404 });
    }

    const wallet = walletResult.rows[0];
    if (Number(wallet.balance) < Number(amount)) {
      throw Object.assign(new Error('Insufficient wallet balance'), { statusCode: 400 });
    }

    await client.query(
      'UPDATE wallets SET balance = balance - $1, redeemable_balance = redeemable_balance + $1, updated_at = NOW() WHERE id = $2',
      [amount, wallet.id]
    );

    await client.query(
      `INSERT INTO wallet_transactions (wallet_id, transaction_type, amount, description)
       VALUES ($1, 'transfer', $2, $3)`,
      [wallet.id, amount, description || 'Wallet transfer']
    );

    await client.query('COMMIT');
    return { transferred: true };
  } catch (error) {
    await client.query('ROLLBACK');
    throw error;
  } finally {
    client.release();
  }
}

async function addMoney({ userId, amount }) {
  if (Number(amount) <= 0) {
    const error = new Error('Amount should be greater than zero');
    error.statusCode = 400;
    throw error;
  }

  const client = await db.pool.connect();
  try {
    await client.query('BEGIN');

    // Ensure wallet exists before top-up to avoid false 404s on first credit.
    await client.query(
      `INSERT INTO wallets (user_id, balance, promotional_balance, redeemable_balance)
       VALUES ($1, 0, 0, 0)
       ON CONFLICT (user_id) DO NOTHING`,
      [userId]
    );

    const walletResult = await client.query(
      'SELECT * FROM wallets WHERE user_id = $1 FOR UPDATE',
      [userId]
    );
    const wallet = walletResult.rows[0];
    if (!wallet) {
      throw Object.assign(new Error('Wallet does not exist'), {
        statusCode: 404,
      });
    }

    await client.query(
      'UPDATE wallets SET balance = balance + $1, updated_at = NOW() WHERE id = $2',
      [amount, wallet.id]
    );

    await client.query(
      `INSERT INTO wallet_transactions (wallet_id, transaction_type, amount, description)
       VALUES ($1, 'credit', $2, $3)`,
      [wallet.id, amount, 'Wallet top-up']
    );

    const updated = await client.query('SELECT * FROM wallets WHERE id = $1', [
      wallet.id,
    ]);

    await client.query('COMMIT');
    return updated.rows[0];
  } catch (error) {
    await client.query('ROLLBACK');
    throw error;
  } finally {
    client.release();
  }
}

module.exports = { walletBalance, walletHistory, transferCredits, addMoney };
