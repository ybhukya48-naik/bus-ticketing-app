#!/usr/bin/env node

const { Pool } = require('pg');

// First, connect to the default 'postgres' database to create our app database
const adminPool = new Pool({
  host: 'localhost',
  port: 5432,
  user: 'postgres',
  password: '', // Trust authentication - no password
  database: 'postgres'
});

async function setupDatabase() {
  const client = await adminPool.connect();
  
  try {
    console.log('📡 Connecting to PostgreSQL...');
    
    // Try to create database if it doesn't exist
    console.log('📦 Ensuring database: bussapp...');
    try {
      await client.query('CREATE DATABASE bussapp');
      console.log('✅ Database created successfully');
    } catch (err) {
      if (err.code === '42P04') {
        // Database already exists
        console.log('✅ Database already exists');
      } else {
        throw err;
      }
    }
    
    // Now connect to the new database to create tables
    await client.end();
    
    const appPool = new Pool({
      host: 'localhost',
      port: 5432,
      user: 'postgres',
      password: '',
      database: 'bussapp'
    });
    
    const appClient = await appPool.connect();
    
    // Create schema_migrations table
    console.log('📋 Creating schema_migrations table...');
    await appClient.query(`
      CREATE TABLE IF NOT EXISTS schema_migrations (
        id SERIAL PRIMARY KEY,
        filename VARCHAR(255) UNIQUE NOT NULL,
        applied_at TIMESTAMP DEFAULT NOW()
      )
    `);
    console.log('✅ Schema migrations table created');
    
    await appClient.end();
    await appPool.end();
    
    console.log('\n✨ Database setup completed successfully!');
    console.log('You can now run: npm run dev');
    
  } catch (error) {
    console.error('❌ Error setting up database:', error.message);
    
    if (error.message.includes('password')) {
      console.error('\n⚠️  Password authentication issue detected.');
      console.error('Possible solutions:');
      console.error('1. Open pgAdmin and reset the postgres password to "postgres"');
      console.error('2. Update the .env file with correct credentials');
      console.error('3. Try running: npm run setup-db -- --password=your_password');
    }
    
    process.exit(1);
  } finally {
    await adminPool.end();
  }
}

setupDatabase();
