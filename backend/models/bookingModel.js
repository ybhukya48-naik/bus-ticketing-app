const db = require('../config/db');

async function createBookingWithPassengers({
  client,
  bookingId,
  userId,
  scheduleId,
  boardingPointId,
  droppingPointId,
  seats,
  passengers,
  totalFare,
  status,
  fareBreakdown,
}) {
  const bookingQuery = `
    INSERT INTO bookings (
      booking_id, user_id, schedule_id, boarding_point_id, dropping_point_id,
      seat_numbers, total_fare, status, base_fare, platform_fee, commission_amount,
      gst_amount, tac_amount, discount_amount, operator_payout
    )
    VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11, $12, $13, $14, $15)
    RETURNING *
  `;

  const bookingResult = await client.query(bookingQuery, [
    bookingId,
    userId,
    scheduleId,
    boardingPointId,
    droppingPointId,
    seats,
    totalFare,
    status,
    fareBreakdown.baseFare,
    fareBreakdown.platformFee,
    fareBreakdown.commissionAmount,
    fareBreakdown.gstAmount,
    fareBreakdown.tacAmount,
    fareBreakdown.discountAmount,
    fareBreakdown.operatorPayout,
  ]);

  for (const passenger of passengers) {
    await client.query(
      `INSERT INTO passengers (booking_id, full_name, age, gender)
       VALUES ($1, $2, $3, $4)`,
      [bookingResult.rows[0].id, passenger.fullName, passenger.age, passenger.gender]
    );
  }

  return bookingResult.rows[0];
}

async function getBookingsByUserId(userId) {
  const query = `
    SELECT
      b.id,
      b.booking_id,
      b.seat_numbers,
      b.total_fare,
      b.status,
      b.ticket_url,
      b.ticket_qr_data,
      b.platform_fee,
      b.gst_amount,
      b.tac_amount,
      b.created_at,
      s.departure_time,
      r.source_city,
      r.destination_city,
      op.name AS operator_name,
      bs.bus_number,
      bs.bus_type
    FROM bookings b
    JOIN schedules s ON s.id = b.schedule_id
    JOIN routes r ON r.id = s.route_id
    JOIN buses bs ON bs.id = s.bus_id
    JOIN operators op ON op.id = bs.operator_id
    WHERE b.user_id = $1
    ORDER BY b.created_at DESC
  `;

  const { rows } = await db.query(query, [userId]);
  return rows;
}

async function getBookingTicketByBookingId(bookingId, userId = null) {
  const query = `
    SELECT
      b.booking_id,
      b.seat_numbers,
      b.total_fare,
      b.base_fare,
      b.platform_fee,
      b.gst_amount,
      b.tac_amount,
      b.discount_amount,
      b.status,
      b.ticket_qr_data,
      b.ticket_url,
      b.created_at,
      r.source_city,
      r.destination_city,
      s.departure_time,
      s.arrival_time,
      bs.bus_number,
      bs.bus_type,
      op.name AS operator_name,
      bp.stop_name AS boarding_stop,
      bp.address AS boarding_address,
      dp.stop_name AS dropping_stop,
      dp.address AS dropping_address,
      json_agg(json_build_object('name', p.full_name, 'age', p.age, 'gender', p.gender)) AS passengers
    FROM bookings b
    JOIN schedules s ON s.id = b.schedule_id
    JOIN routes r ON r.id = s.route_id
    JOIN buses bs ON bs.id = s.bus_id
    JOIN operators op ON op.id = bs.operator_id
    LEFT JOIN boarding_points bp ON bp.id = b.boarding_point_id
    LEFT JOIN boarding_points dp ON dp.id = b.dropping_point_id
    LEFT JOIN passengers p ON p.booking_id = b.id
    WHERE b.booking_id = $1
      AND ($2::uuid IS NULL OR b.user_id = $2::uuid)
    GROUP BY b.id, r.id, s.id, op.id, bs.id, bp.id, dp.id
    LIMIT 1
  `;

  const { rows } = await db.query(query, [bookingId, userId]);
  return rows[0] || null;
}

async function updateTicketInfo(bookingId, ticketQrData, ticketUrl) {
  const query = `
    UPDATE bookings
    SET ticket_qr_data = $2,
        ticket_url = $3,
        updated_at = NOW()
    WHERE booking_id = $1
    RETURNING *
  `;
  const { rows } = await db.query(query, [bookingId, ticketQrData, ticketUrl]);
  return rows[0] || null;
}

async function cancelBookingByBookingId(bookingId, userId) {
  const query = `
    UPDATE bookings
    SET status = 'cancelled', updated_at = NOW()
    WHERE booking_id = $1 AND user_id = $2
    RETURNING *
  `;
  const { rows } = await db.query(query, [bookingId, userId]);
  return rows[0] || null;
}

module.exports = {
  createBookingWithPassengers,
  getBookingsByUserId,
  getBookingTicketByBookingId,
  updateTicketInfo,
  cancelBookingByBookingId
};
