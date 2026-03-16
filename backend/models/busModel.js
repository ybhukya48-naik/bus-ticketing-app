const db = require('../config/db');

async function searchBuses({ source, destination, journeyDate, minPrice, maxPrice, busType }) {
  const query = `
    SELECT
      s.id AS schedule_id,
      b.id AS bus_id,
      b.bus_number,
      b.bus_type,
      o.name AS operator_name,
      r.source_city,
      r.destination_city,
      r.distance_km,
      s.departure_time,
      s.arrival_time,
      s.base_fare,
      s.rating,
      (
        SELECT COUNT(*) FROM seats st
        WHERE st.schedule_id = s.id AND st.is_booked = FALSE
      )::int AS seats_available
    FROM schedules s
    JOIN buses b ON b.id = s.bus_id
    JOIN operators o ON o.id = b.operator_id
    JOIN routes r ON r.id = s.route_id
    WHERE EXISTS (
        SELECT 1
        FROM (
          SELECT r.source_city AS stop_name, s.departure_time AS stop_time
          UNION ALL
          SELECT bp.stop_name, bp.stop_time
          FROM boarding_points bp
          WHERE bp.schedule_id = s.id
          UNION ALL
          SELECT r.destination_city AS stop_name, s.arrival_time AS stop_time
        ) src_points
        JOIN (
          SELECT r.source_city AS stop_name, s.departure_time AS stop_time
          UNION ALL
          SELECT bp.stop_name, bp.stop_time
          FROM boarding_points bp
          WHERE bp.schedule_id = s.id
          UNION ALL
          SELECT r.destination_city AS stop_name, s.arrival_time AS stop_time
        ) dst_points
          ON src_points.stop_time < dst_points.stop_time
        WHERE src_points.stop_name ILIKE ('%' || $1 || '%')
          AND dst_points.stop_name ILIKE ('%' || $2 || '%')
      )
      AND DATE(s.departure_time) = $3
      AND EXISTS (
        SELECT 1 FROM seats sx
        WHERE sx.schedule_id = s.id
      )
      AND ($4::numeric IS NULL OR s.base_fare >= $4)
      AND ($5::numeric IS NULL OR s.base_fare <= $5)
      AND ($6::text IS NULL OR b.bus_type = $6)
    ORDER BY s.departure_time ASC
  `;

  const values = [source, destination, journeyDate, minPrice || null, maxPrice || null, busType || null];
  const { rows } = await db.query(query, values);
  return rows;
}

async function getSearchableStops() {
  const query = `
    WITH route_cities AS (
      SELECT source_city AS name FROM routes
      UNION
      SELECT destination_city AS name FROM routes
    ),
    route_stops AS (
      SELECT stop_name AS name
      FROM boarding_points
    )
    SELECT DISTINCT trim(name) AS name
    FROM (
      SELECT name FROM route_cities
      UNION ALL
      SELECT name FROM route_stops
    ) all_names
    WHERE name IS NOT NULL
      AND length(trim(name)) > 0
    ORDER BY name ASC
  `;

  const { rows } = await db.query(query);
  return rows.map((row) => row.name);
}

async function getBusByScheduleId(scheduleId) {
  const query = `
    SELECT
      s.id AS schedule_id,
      b.id AS bus_id,
      b.bus_number,
      b.bus_type,
      b.amenities,
      o.name AS operator_name,
      o.rating AS operator_rating,
      r.source_city,
      r.destination_city,
      r.distance_km,
      s.departure_time,
      s.arrival_time,
      s.base_fare,
      s.cancellation_policy
    FROM schedules s
    JOIN buses b ON b.id = s.bus_id
    JOIN operators o ON o.id = b.operator_id
    JOIN routes r ON r.id = s.route_id
    WHERE s.id = $1
  `;

  const { rows } = await db.query(query, [scheduleId]);
  return rows[0] || null;
}

async function getSeatsByScheduleId(scheduleId) {
  const query = `
    SELECT
      b.id AS bus_id,
      b.bus_type,
      b.seat_layout,
      st.id,
      st.seat_number,
      st.deck,
      st.row_no,
      st.column_no,
      st.fare,
      st.seat_type,
      st.status,
      st.is_booked,
      st.is_female_reserved,
      st.locked_until
    FROM seats st
    JOIN schedules s ON s.id = st.schedule_id
    JOIN buses b ON b.id = s.bus_id
    WHERE st.schedule_id = $1
    ORDER BY st.deck, st.row_no, st.column_no
  `;

  const { rows } = await db.query(query, [scheduleId]);
  if (rows.length === 0) {
    return {
      bus_id: null,
      layout_type: 'seater_2_2',
      decks: { lower: [], upper: [] },
    };
  }

  const now = Date.now();
  const layoutType = rows[0].seat_layout && rows[0].seat_layout.layout_type
    ? rows[0].seat_layout.layout_type
    : (String(rows[0].bus_type || '').toLowerCase().includes('sleeper') ? 'sleeper_2_1' : 'seater_2_2');

  const mapSeat = (seat) => {
    const lockActive = seat.status === 'locked' && seat.locked_until && new Date(seat.locked_until).getTime() > now;

    let resolvedStatus = 'available';
    if (seat.status === 'blocked') {
      resolvedStatus = 'blocked';
    } else if (seat.is_booked || seat.status === 'booked') {
      resolvedStatus = 'booked';
    } else if (seat.is_female_reserved || seat.status === 'female_reserved') {
      resolvedStatus = 'female_reserved';
    } else if (lockActive) {
      resolvedStatus = 'booked';
    }

    return {
      seat_id: seat.seat_number,
      row: seat.row_no,
      column: seat.column_no,
      type: seat.seat_type || (String(layoutType).includes('sleeper') ? 'sleeper' : 'seater'),
      price: Number(seat.fare),
      status: resolvedStatus,
    };
  };

  return {
    bus_id: rows[0].bus_id,
    layout_type: layoutType,
    decks: {
      lower: rows.filter((r) => r.deck === 'lower').map(mapSeat),
      upper: rows.filter((r) => r.deck === 'upper').map(mapSeat),
    },
  };
}

async function getBoardingByScheduleId(scheduleId) {
  const query = `
    SELECT
      bp.id,
      bp.point_type,
      bp.stop_name,
      bp.address,
      bp.stop_time
    FROM boarding_points bp
    WHERE bp.schedule_id = $1
    ORDER BY bp.stop_time
  `;
  let { rows } = await db.query(query, [scheduleId]);

  if (rows.length === 0) {
    await db.query(
      `
      INSERT INTO boarding_points (schedule_id, point_type, stop_name, address, stop_time)
      SELECT $1, x.point_type, x.stop_name, x.address, x.stop_time
      FROM (
        SELECT
          'boarding'::varchar AS point_type,
          r.source_city AS stop_name,
          r.source_city || ' Main Boarding Point' AS address,
          s.departure_time AS stop_time
        FROM schedules s
        JOIN routes r ON r.id = s.route_id
        WHERE s.id = $1
        UNION ALL
        SELECT
          'dropping'::varchar AS point_type,
          r.destination_city AS stop_name,
          r.destination_city || ' Main Dropping Point' AS address,
          s.arrival_time AS stop_time
        FROM schedules s
        JOIN routes r ON r.id = s.route_id
        WHERE s.id = $1
      ) x
      `,
      [scheduleId]
    );

    const refreshed = await db.query(query, [scheduleId]);
    rows = refreshed.rows;
  }

  return rows;
}

module.exports = {
  searchBuses,
  getSearchableStops,
  getBusByScheduleId,
  getSeatsByScheduleId,
  getBoardingByScheduleId
};
