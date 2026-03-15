const db = require('../config/db');
const jwt = require('jsonwebtoken');

async function adminLogin(req, res) {
  const { email, password } = req.body;
  const adminEmail = process.env.ADMIN_EMAIL || 'admin@bussapp.com';
  const adminPassword = process.env.ADMIN_PASSWORD || 'Admin@123';

  if (email !== adminEmail || password !== adminPassword) {
    return res.status(401).json({ message: 'Invalid admin credentials' });
  }

  const token = jwt.sign(
    { id: 'admin-001', role: 'admin', email: adminEmail },
    process.env.JWT_SECRET,
    { expiresIn: '12h' }
  );

  return res.json({ token, admin: { email: adminEmail, role: 'admin' } });
}

async function dashboard(_req, res, next) {
  try {
    const [bookings, users] = await Promise.all([
      db.query('SELECT COUNT(*)::int AS total FROM bookings'),
      db.query('SELECT COUNT(*)::int AS total FROM users'),
    ]);

    res.json({
      totalBookings: bookings.rows[0].total,
      activeUsers: users.rows[0].total,
    });
  } catch (error) {
    next(error);
  }
}

async function bookings(_req, res, next) {
  try {
    const { rows } = await db.query('SELECT booking_id, total_fare, status, created_at FROM bookings ORDER BY created_at DESC LIMIT 100');
    res.json({ bookings: rows });
  } catch (error) {
    next(error);
  }
}

async function revenue(_req, res, next) {
  try {
    const { rows } = await db.query("SELECT DATE(created_at) AS day, SUM(total_fare)::numeric(10,2) AS revenue FROM bookings WHERE status = 'confirmed' GROUP BY DATE(created_at) ORDER BY day DESC LIMIT 30");
    res.json({ dailyRevenue: rows });
  } catch (error) {
    next(error);
  }
}

async function manageEntities(req, res, next) {
  try {
    const allowed = ['users', 'operators', 'buses', 'routes', 'schedules', 'coupons'];
    const entity = req.params.entity;
    if (!allowed.includes(entity)) {
      return res.status(400).json({ message: 'Unsupported entity' });
    }

    const { rows } = await db.query(`SELECT * FROM ${entity} LIMIT 100`);
    return res.json({ entity, data: rows });
  } catch (error) {
    return next(error);
  }
}

async function liveTracking(_req, res, next) {
  try {
    const { rows } = await db.query(
      `
      SELECT b.id AS bus_id, b.bus_number, op.name AS operator_name, r.source_city, r.destination_city,
             td.latitude, td.longitude, td.speed, td.eta, td.updated_at
      FROM buses b
      JOIN operators op ON op.id = b.operator_id
      JOIN schedules s ON s.bus_id = b.id
      JOIN routes r ON r.id = s.route_id
      JOIN LATERAL (
        SELECT latitude, longitude, speed, eta, updated_at
        FROM tracking_data tx
        WHERE tx.bus_id = b.id
        ORDER BY tx.updated_at DESC
        LIMIT 1
      ) td ON TRUE
      ORDER BY td.updated_at DESC
      LIMIT 200
      `
    );

    res.json({ live: rows });
  } catch (error) {
    next(error);
  }
}

async function refundBooking(req, res, next) {
  try {
    const { bookingId, reason } = req.body;
    const result = await db.query(
      `
      UPDATE bookings
      SET status = 'refunded', updated_at = NOW()
      WHERE booking_id = $1
      RETURNING booking_id, total_fare
      `,
      [bookingId]
    );

    if (!result.rows[0]) {
      return res.status(404).json({ message: 'Booking not found' });
    }

    return res.json({ refunded: true, booking: result.rows[0], reason: reason || 'admin_refund' });
  } catch (error) {
    return next(error);
  }
}

module.exports = { adminLogin, dashboard, bookings, revenue, manageEntities, liveTracking, refundBooking };
