const bookingService = require('../services/bookingService');

async function createBooking(req, res, next) {
  try {
    const booking = await bookingService.createBooking({ ...req.body, userId: req.user.id });
    res.status(201).json(booking);
  } catch (error) {
    next(error);
  }
}

async function getUserBookings(req, res, next) {
  try {
    const bookings = await bookingService.listUserBookings(req.user.id);
    res.json({ bookings });
  } catch (error) {
    next(error);
  }
}

async function cancelBooking(req, res, next) {
  try {
    const cancelled = await bookingService.cancelBooking({
      bookingId: req.body.bookingId,
      userId: req.user.id
    });
    res.json(cancelled);
  } catch (error) {
    next(error);
  }
}

async function getTicket(req, res, next) {
  try {
    const ticket = await bookingService.getTicket(req.params.bookingId, req.user.id);
    res.json(ticket);
  } catch (error) {
    next(error);
  }
}

async function scanTicket(req, res, next) {
  try {
    const ticket = await bookingService.getTicketByScan(req.params.bookingId);
    res.json(ticket);
  } catch (error) {
    next(error);
  }
}

module.exports = { createBooking, getUserBookings, cancelBooking, getTicket, scanTicket };
