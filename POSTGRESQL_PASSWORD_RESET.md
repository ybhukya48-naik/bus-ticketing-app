# 🔐 PostgreSQL Password Reset Guide for Windows

## Problem
PostgreSQL password authentication is failing for the `postgres` user.

## Solution: Reset PostgreSQL Password in Windows

### Method 1: Using pgAdmin 4 (Easiest)

1. **Open pgAdmin 4** from Start Menu
2. **Default login:**
   - Email: `postgres@pgadmin.org`
   - Password: `admin`
3. Navigate to **Servers → PostgreSQL 18 → Login/Group Roles**
4. **Right-click `postgres` user → Properties**
5. Go to the **Definition** tab
6. Set **Password** to: `postgres`
7. **Save** (button top-right)

### Method 2: Using Windows Services (If pgAdmin doesn't work)

1. **Open postgresql.conf file:**
   - Path: `C:\Program Files\PostgreSQL\18\data\postgresql.conf`
   
2. **Find and modify:** 
   - Search for `enforce_login_security`
   - Change to: `enforce_login_security = off` (if it exists)

3. **Restart PostgreSQL Service:**
   - Press `Win + R`
   - Type: `services.msc`
   - Find `postgresql-x64-18`
   - Right-click → Restart

4. **Connect without password temporarily:**
   ```bash
   $env:PGPASSWORD=""; psql -U postgres -h localhost
   ```

5. **Inside psql, set password:**
   ```sql
   ALTER USER postgres WITH PASSWORD 'postgres';
   \q
   ```

### Method 3: Using Command Line (As Administrator)

1. **Open Command Prompt as Administrator**

2. **Stop PostgreSQL service:**
   ```bash
   net stop postgresql-x64-18
   ```

3. **Modify pg_hba.conf for trust authentication temporarily:**
   - Edit: `C:\Program Files\PostgreSQL\18\data\pg_hba.conf`
   - Find the line: `host    all             all             127.0.0.1/32            md5`
   - Change `md5` to `trust`

4. **Start PostgreSQL service:**
   ```bash
   net start postgresql-x64-18
   ```

5. **Connect and reset password:**
   ```bash
   psql -U postgres -h localhost -d postgres
   ```
   
   Then in psql:
   ```sql
   ALTER USER postgres WITH PASSWORD 'postgres';
   \q
   ```

6. **Restore pg_hba.conf** (change `trust` back to `md5` or `scram-sha-256`)

7. **Restart service:**
   ```bash
   net stop postgresql-x64-18
   net start postgresql-x64-18
   ```

---

## After Resetting Password

Once you've reset the password to `postgres`, run:

```bash
cd "c:\Users\Yakub\OneDrive\Documents\Desktop\bus app\TSRTC\backend"
node setup-db.js
```

This will:
- ✅ Create the `bussapp` database
- ✅ Initialize the schema
- ✅ Prepare for migrations

Then you can start:
```bash
npm run dev
```

---

**Need help?** The most reliable method is **Method 1 (pgAdmin)** as it's the official PostgreSQL management tool.
