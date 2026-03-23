const { v4: uuidv4 } = require('uuid');
const db = require('../config/db');
const {
  createBookingWithPassengers,
  getBookingsByUserId,
  getBookingTicketByBookingId,
  cancelBookingByBookingId,
} = require('../models/bookingModel');
const { calculateFareBreakdown } = require('./pricingService');
const { generateTicketForBooking } = require('./ticketService');
const { suggestSeats } = require('./seatService');

async function createBooking({ userId, scheduleId, boardingPointId, droppingPointId, seats, passengers, totalFare, autoAllocate, distanceKm, isFreeTravel }) {
  let selectedSeats = Array.isArray(seats) ? [...seats] : [];
  if (selectedSeats.length === 0 && autoAllocate) {
    const seatCount = Array.isArray(passengers) && passengers.length > 0 ? passengers.length : 1;
    const suggested = await suggestSeats({
      scheduleId,
      seatCount,
      distanceKm,
      isFreeTravel,
    });
    selectedSeats = suggested.recommendedSeats;
  }

  if (selectedSeats.length === 0) {
    const error = new Error('At least one seat must be selected');
    error.statusCode = 400;
    throw error;
  }

  const client = await db.pool.connect();
  try {
    await client.query('BEGIN');

    const seatQuery = `
      SELECT id, seat_number, is_booked, status, locked_until, locked_by_user
      FROM seats
      WHERE schedule_id = $1 AND seat_number = ANY($2::text[])
      FOR UPDATE
    `;

    const seatResult = await client.query(seatQuery, [scheduleId, selectedSeats]);
    if (seatResult.rows.length !== selectedSeats.length) {
      throw Object.assign(new Error('Some seats are invalid'), { statusCode: 400 });
    }

    const bookedSeats = seatResult.rows.filter((row) => row.is_booked || row.status === 'booked' || row.status === 'blocked');
    if (bookedSeats.length > 0) {
      throw Object.assign(new Error('Selected seats are already booked'), { statusCode: 409 });
    }

    const now = Date.now();
    const conflictSeat = seatResult.rows.find((row) => {
      if (row.status !== 'locked') {
        return false;
      }

      const lockExpired = !row.locked_until || new Date(row.locked_until).getTime() <= now;
      if (lockExpired) {
        return false;
      }

      return row.locked_by_user !== userId;
    });

    if (conflictSeat) {
      throw Object.assign(new Error('Seat lock expired or unavailable, please reselect seats'), { statusCode: 409 });
    }

    await client.query(
      `
      UPDATE seats
      SET status = 'locked',
          locked_until = NOW() + INTERVAL '5 minutes',
          locked_by_user = $3,
          updated_at = NOW()
      WHERE schedule_id = $1
        AND seat_number = ANY($2::text[])
        AND is_booked = FALSE
      `,
      [scheduleId, selectedSeats, userId]
    );

    const fareRes = await client.query(
      `
      SELECT s.base_fare, op.name AS operator_name
      FROM schedules s
      JOIN buses b ON b.id = s.bus_id
      JOIN operators op ON op.id = b.operator_id
      WHERE s.id = $1
      LIMIT 1
      `,
      [scheduleId]
    );

    const scheduleInfo = fareRes.rows[0];
    const computedFare = calculateFareBreakdown({
      seatCount: selectedSeats.length,
      seatFare: Number(scheduleInfo ? scheduleInfo.base_fare : 0),
      isTgsrtc: scheduleInfo && String(scheduleInfo.operator_name).toUpperCase().includes('TGSRTC'),
    });

    const booking = await createBookingWithPassengers({
      client,
      bookingId: `BUS-${Date.now()}-${uuidv4().slice(0, 8).toUpperCase()}`,
      userId,
      scheduleId,
      boardingPointId,
      droppingPointId,
      seats: selectedSeats,
      passengers,
      totalFare: totalFare || computedFare.totalFare,
      status: 'payment_pending',
      fareBreakdown: computedFare,
    });

    await client.query('COMMIT');

    try {
      await generateTicketForBooking(booking.booking_id);
    } catch (_) {
      // Do not fail booking creation if QR generation fails transiently.
    }

    return booking;
  } catch (error) {
    await client.query('ROLLBACK');
    throw error;
  } finally {
    client.release();
  }
}

async function listUserBookings(userId) {
  return getBookingsByUserId(userId);
}

async function getTicket(bookingId, userId) {
  const ticket = await getBookingTicketByBookingId(bookingId, userId);
  if (!ticket) {
    const error = new Error('Ticket not found');
    error.statusCode = 404;
    throw error;
  }
  return ticket;
}

async function getTicketByScan(bookingId) {
  const ticket = await getBookingTicketByBookingId(bookingId, null);
  if (!ticket) {
    const error = new Error('Ticket not found');
    error.statusCode = 404;
    throw error;
  }
  return ticket;
}

async function cancelBooking({ bookingId, userId }) {
  const cancelled = await cancelBookingByBookingId(bookingId, userId);
  if (!cancelled) {
    const error = new Error('Booking not found for this user');
    error.statusCode = 404;
    throw error;
  }

  await db.query(
    `
    UPDATE seats
    SET is_booked = FALSE,
        status = 'available',
        locked_until = NULL,
        locked_by_user = NULL,
        updated_at = NOW()
    WHERE schedule_id = $1
      AND seat_number = ANY($2::text[])
    `,
    [cancelled.schedule_id, cancelled.seat_numbers]
  );

  return cancelled;
}

module.exports = { createBooking, listUserBookings, getTicket, getTicketByScan, cancelBooking };
