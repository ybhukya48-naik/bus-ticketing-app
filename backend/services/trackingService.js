const db = require('../config/db');
const { broadcastTrackingUpdate } = require('../sockets/trackingSocket');
const { calculateEta } = require('./etaService');

async function getTracking(busId) {
  const query = `
    SELECT id, bus_id, latitude, longitude, speed, heading, eta, updated_at
    FROM tracking_data
    WHERE bus_id = $1
    ORDER BY updated_at DESC
    LIMIT 1
  `;

  const { rows } = await db.query(query, [busId]);
  return rows[0] || null;
}

async function updateTracking(payload) {
  const { busId, latitude, longitude, speed, heading, eta, dataSource, busNumber } = payload;
  let resolvedEta = eta || null;

  if (!resolvedEta) {
    const stopResult = await db.query(
      `
      SELECT bs.latitude, bs.longitude
      FROM schedules s
      JOIN buses b ON b.id = s.bus_id
      JOIN routes r ON r.id = s.route_id
      LEFT JOIN route_stops rs ON rs.route_id = r.id
      LEFT JOIN bus_stops bs ON bs.id = rs.bus_stop_id
      WHERE b.id = $1
      ORDER BY rs.stop_order DESC
      LIMIT 1
      `,
      [busId]
    );

    if (stopResult.rows[0] && stopResult.rows[0].latitude && stopResult.rows[0].longitude) {
      const etaResult = await calculateEta({
        currentLat: Number(latitude),
        currentLng: Number(longitude),
        stopLat: Number(stopResult.rows[0].latitude),
        stopLng: Number(stopResult.rows[0].longitude),
      });
      resolvedEta = new Date(Date.now() + etaResult.minutes * 60000).toISOString();
    }
  }

  const query = `
    INSERT INTO tracking_data (bus_id, latitude, longitude, speed, heading, eta, event_timestamp, data_source, bus_number)
    VALUES ($1, $2, $3, $4, $5, $6, NOW(), $7, $8)
    RETURNING *
  `;

  const { rows } = await db.query(query, [
    busId,
    latitude,
    longitude,
    speed || null,
    heading || null,
    resolvedEta,
    dataSource || 'simulator',
    busNumber || null,
  ]);
  const update = rows[0];

  broadcastTrackingUpdate(busId, update);
  return update;
}

async function getLiveBusesByCity(city) {
  const query = `
    SELECT
      b.id AS bus_id,
      b.bus_number,
      r.source_city,
      r.destination_city,
      td.latitude,
      td.longitude,
      td.speed,
      td.eta,
      td.updated_at
    FROM buses b
    JOIN schedules s ON s.bus_id = b.id
    JOIN routes r ON r.id = s.route_id
    JOIN LATERAL (
      SELECT latitude, longitude, speed, eta, updated_at
      FROM tracking_data tx
      WHERE tx.bus_id = b.id
      ORDER BY updated_at DESC
      LIMIT 1
    ) td ON TRUE
    WHERE (r.source_city ILIKE $1 OR r.destination_city ILIKE $1)
    ORDER BY td.updated_at DESC
    LIMIT 50
  `;

  const { rows } = await db.query(query, [city]);
  return rows;
}

async function getStopsByBus(busId) {
  const query = `
    SELECT bp.point_type, bp.stop_name, bp.address, bp.stop_time
    FROM schedules s
    JOIN boarding_points bp ON bp.schedule_id = s.id
    JOIN buses b ON b.id = s.bus_id
    WHERE b.id = $1
    ORDER BY bp.stop_time ASC
  `;

  const { rows } = await db.query(query, [busId]);
  return rows;
}

async function getRouteByBus(busId) {
  const query = `
    SELECT
      r.id AS route_id,
      r.source_city,
      r.destination_city,
      b.bus_number,
      b.bus_type,
      op.name AS operator_name,
      MAX(s.departure_time) AS last_departure_time,
      COALESCE(
        json_agg(
          json_build_object(
            'stop_name', bp.stop_name,
            'address', bp.address,
            'point_type', bp.point_type,
            'stop_time', bp.stop_time
          ) ORDER BY bp.stop_time
        ) FILTER (WHERE bp.id IS NOT NULL),
        '[]'::json
      ) AS stops
    FROM buses b
    JOIN operators op ON op.id = b.operator_id
    JOIN schedules s ON s.bus_id = b.id
    JOIN routes r ON r.id = s.route_id
    LEFT JOIN boarding_points bp ON bp.schedule_id = s.id
    WHERE b.id = $1
    GROUP BY r.id, b.id, op.id
    ORDER BY last_departure_time DESC
    LIMIT 1
  `;

  const { rows } = await db.query(query, [busId]);
  return rows[0] || null;
}

module.exports = { getTracking, updateTracking, getLiveBusesByCity, getStopsByBus, getRouteByBus };
