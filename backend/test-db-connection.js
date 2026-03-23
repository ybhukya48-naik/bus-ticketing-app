#!/usr/bin/env node

const { Pool } = require('pg');

// Try different password combinations
const passwords = ['postgres', '', 'password', 'admin'];
const hosts = ['localhost', '127.0.0.1'];

async function testConnection(host, password) {
  return new Promise((resolve) => {
    const pool = new Pool({
      host,
      port: 5432,
      user: 'postgres',
      password,
      database: 'postgres',
      connectionTimeoutMillis: 3000,
    });

    pool.connect((err, client, release) => {
      if (err) {
        resolve({ host, password, success: false, error: err.message.split('\n')[0] });
      } else {
        resolve({ host, password, success: true });
        release();
        pool.end();
      }
    });

    setTimeout(() => {
      pool.end();
      resolve({ host, password, success: false, error: 'Timeout' });
    }, 3000);
  });
}

async function findWorkingPassword() {
  console.log('🔍 Testing PostgreSQL connections...\n');

  for (const host of hosts) {
    for (const pwd of passwords) {
      const result = await testConnection(host, pwd);
      const status = result.success ? '✅' : '❌';
      const display = pwd === '' ? '(empty)' : pwd;
      console.log(`${status} ${host}:5432 with password "${display}" - ${result.error || 'Connected!'}`);

      if (result.success) {
        console.log(`\n✨ Found working credentials!`);
        console.log(`Host: ${host}`);
        console.log(`Password: ${display}`);
        return { host, password: pwd };
      }
    }
  }

  console.log('\n❌ No working credentials found.');
  console.log('⚠️  Please check your PostgreSQL installation and password.');
  process.exit(1);
}

findWorkingPassword();
