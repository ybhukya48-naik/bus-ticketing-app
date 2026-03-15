const db = require('../config/db');

async function operatorLogin(req, res, next) {
  try {
    const { name } = req.body;
    const { rows } = await db.query('SELECT id, name FROM operators WHERE name = $1 LIMIT 1', [name]);
    if (!rows[0]) {
      return res.status(404).json({ message: 'Operator not found' });
    }
    return res.json({ operator: rows[0] });
  } catch (error) {
    next(error);
  }
}

async function buses(req, res, next) {
  try {
    const { rows } = await db.query('SELECT * FROM buses ORDER BY created_at DESC LIMIT 100');
    res.json({ buses: rows });
  } catch (error) {
    next(error);
  }
}

async function routes(_req, res, next) {
  try {
    const { rows } = await db.query('SELECT * FROM routes ORDER BY created_at DESC LIMIT 100');
    res.json({ routes: rows });
  } catch (error) {
    next(error);
  }
}

async function schedules(_req, res, next) {
  try {
    const { rows } = await db.query('SELECT * FROM schedules ORDER BY departure_time DESC LIMIT 100');
    res.json({ schedules: rows });
  } catch (error) {
    next(error);
  }
}

async function bookings(_req, res, next) {
  try {
    const { rows } = await db.query('SELECT booking_id, status, total_fare, created_at FROM bookings ORDER BY created_at DESC LIMIT 100');
    res.json({ bookings: rows });
  } catch (error) {
    next(error);
  }
}

async function createBus(req, res, next) {
  try {
    const { operatorId, busNumber, busType, amenities = [] } = req.body;
    const { rows } = await db.query(
      `INSERT INTO buses (operator_id, bus_number, bus_type, amenities, seat_layout)
       VALUES ($1, $2, $3, $4, $5)
       RETURNING *`,
      [operatorId, busNumber, busType, amenities, req.body.seatLayout || null]
    );
    res.status(201).json(rows[0]);
  } catch (error) {
    next(error);
  }
}

async function createRoute(req, res, next) {
  try {
    const { sourceCity, destinationCity, distanceKm = 0 } = req.body;
    const { rows } = await db.query(
      `INSERT INTO routes (source_city, destination_city, distance_km)
       VALUES ($1, $2, $3)
       RETURNING *`,
      [sourceCity, destinationCity, distanceKm]
    );
    res.status(201).json(rows[0]);
  } catch (error) {
    next(error);
  }
}

async function createSchedule(req, res, next) {
  try {
    const { busId, routeId, departureTime, arrivalTime, baseFare } = req.body;
    const { rows } = await db.query(
      `INSERT INTO schedules (bus_id, route_id, departure_time, arrival_time, base_fare)
       VALUES ($1, $2, $3, $4, $5)
       RETURNING *`,
      [busId, routeId, departureTime, arrivalTime, baseFare]
    );
    res.status(201).json(rows[0]);
  } catch (error) {
    next(error);
  }
}

module.exports = { operatorLogin, buses, routes, schedules, bookings, createBus, createRoute, createSchedule };
