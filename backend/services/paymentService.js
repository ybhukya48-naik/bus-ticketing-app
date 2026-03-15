const axios = require('axios');
const crypto = require('crypto');
const db = require('../config/db');
const { generateTicketForBooking } = require('./ticketService');

async function initiateUpiPayment({ bookingId, amount, upiId }) {
  if (!bookingId) {
    const error = new Error('bookingId is required');
    error.statusCode = 400;
    throw error;
  }

  const bookingLookup = await db.query(
    'SELECT id FROM bookings WHERE booking_id = $1 LIMIT 1',
    [bookingId]
  );
  const booking = bookingLookup.rows[0];
  if (!booking) {
    const error = new Error('Booking not found. Please create booking again.');
    error.statusCode = 404;
    throw error;
  }

  const normalizedUpi = String(upiId || '').trim();
  if (!normalizedUpi || !normalizedUpi.includes('@')) {
    const error = new Error('Valid UPI ID is required');
    error.statusCode = 400;
    throw error;
  }

  const isRazorpayConfigured = process.env.RAZORPAY_KEY_ID && process.env.RAZORPAY_KEY_SECRET;

  if (!isRazorpayConfigured) {
    const mockOrderId = `mock_order_${Date.now()}`;
    await db.query(
      `INSERT INTO payments (booking_id, provider_order_id, provider_payment_id, payment_method, status, amount, currency)
       VALUES ($1, $2, NULL, 'upi', 'initiated', $3, 'INR')`,
      [booking.id, mockOrderId, amount]
    );

    return {
      paymentProvider: 'mock',
      paymentOrderId: mockOrderId,
      upiIntentUrl: `upi://pay?pa=${encodeURIComponent(normalizedUpi)}&pn=BussApp&am=${amount}&cu=INR`
    };
  }

  const auth = Buffer.from(`${process.env.RAZORPAY_KEY_ID}:${process.env.RAZORPAY_KEY_SECRET}`).toString('base64');
  const orderPayload = {
    amount: Math.round(Number(amount) * 100),
    currency: 'INR',
    receipt: bookingId,
    notes: { bookingId }
  };

  const response = await axios.post('https://api.razorpay.com/v1/orders', orderPayload, {
    headers: { Authorization: `Basic ${auth}` }
  });

  await db.query(
    `INSERT INTO payments (booking_id, provider_order_id, provider_payment_id, payment_method, status, amount, currency, raw_payload)
     VALUES ($1, $2, NULL, 'upi', 'initiated', $3, $4, $5)`,
    [booking.id, response.data.id, response.data.amount / 100, response.data.currency, response.data]
  );

  return {
    paymentProvider: 'razorpay',
    paymentOrderId: response.data.id,
    amount: response.data.amount / 100,
    currency: response.data.currency,
    keyId: process.env.RAZORPAY_KEY_ID,
    upiIntentUrl: `upi://pay?pa=${encodeURIComponent(normalizedUpi)}&pn=BussApp&am=${amount}&cu=INR`
  };
}

async function verifyPayment({ bookingId, paymentStatus, providerPaymentId, providerOrderId }) {
  if (!bookingId) {
    const error = new Error('bookingId is required');
    error.statusCode = 400;
    throw error;
  }

  const bookingLookup = await db.query(
    'SELECT id FROM bookings WHERE booking_id = $1 LIMIT 1',
    [bookingId]
  );
  if (!bookingLookup.rows[0]) {
    const error = new Error('Booking not found for payment verification');
    error.statusCode = 404;
    throw error;
  }

  let status = paymentStatus === 'success' ? 'confirmed' : 'payment_failed';

  const isRazorpayConfigured = process.env.RAZORPAY_KEY_ID && process.env.RAZORPAY_KEY_SECRET;
  if (isRazorpayConfigured && providerPaymentId) {
    const auth = Buffer.from(`${process.env.RAZORPAY_KEY_ID}:${process.env.RAZORPAY_KEY_SECRET}`).toString('base64');
    const paymentResponse = await axios.get(`https://api.razorpay.com/v1/payments/${providerPaymentId}`, {
      headers: { Authorization: `Basic ${auth}` }
    });

    if (paymentResponse.data.status !== 'captured' && paymentResponse.data.status !== 'authorized') {
      status = 'payment_failed';
    }
  }

  await db.query('UPDATE bookings SET status = $1, updated_at = NOW() WHERE booking_id = $2', [status, bookingId]);

  const bookingRes = await db.query(
    'SELECT schedule_id, seat_numbers FROM bookings WHERE booking_id = $1 LIMIT 1',
    [bookingId]
  );
  const booking = bookingRes.rows[0];

  await db.query(
    `UPDATE payments
     SET provider_payment_id = COALESCE($2, provider_payment_id),
         provider_order_id = COALESCE($3, provider_order_id),
         status = $4,
         paid_at = NOW()
     WHERE booking_id = (SELECT id FROM bookings WHERE booking_id = $1)
       AND payment_method = 'upi'`,
    [bookingId, providerPaymentId || null, providerOrderId || null, status]
  );

  if (status === 'confirmed') {
    if (booking) {
      await db.query(
        `
        UPDATE seats
        SET is_booked = TRUE,
            status = 'booked',
            locked_until = NULL,
            locked_by_user = NULL,
            updated_at = NOW()
        WHERE schedule_id = $1
          AND seat_number = ANY($2::text[])
        `,
        [booking.schedule_id, booking.seat_numbers]
      );
    }

    await generateTicketForBooking(bookingId);

    // Cashback-style wallet credit for customer retention.
    await db.query(
      `INSERT INTO wallet_transactions (wallet_id, transaction_type, amount, description)
       SELECT w.id, 'cashback', 20, 'Booking cashback'
       FROM wallets w
       JOIN bookings b ON b.user_id = w.user_id
       WHERE b.booking_id = $1
       LIMIT 1`,
      [bookingId]
    );

    await db.query(
      `UPDATE wallets
       SET balance = balance + 20,
           promotional_balance = promotional_balance + 20,
           updated_at = NOW()
       WHERE user_id = (SELECT user_id FROM bookings WHERE booking_id = $1 LIMIT 1)`,
      [bookingId]
    );
  } else if (booking) {
    await db.query(
      `
      UPDATE seats
      SET status = 'available',
          locked_until = NULL,
          locked_by_user = NULL,
          updated_at = NOW()
      WHERE schedule_id = $1
        AND seat_number = ANY($2::text[])
        AND is_booked = FALSE
      `,
      [booking.schedule_id, booking.seat_numbers]
    );
  }

  return { bookingId, status };
}

function verifyRazorpayWebhookSignature(rawBodyBuffer, signature) {
  const secret = process.env.RAZORPAY_WEBHOOK_SECRET;
  if (!secret) {
    return false;
  }

  const expected = crypto.createHmac('sha256', secret).update(rawBodyBuffer).digest('hex');
  return expected === signature;
}

async function processWebhookEvent(event) {
  const eventType = event.event;
  const payload = event.payload || {};
  const payment = payload.payment ? payload.payment.entity : null;
  const notes = payment && payment.notes ? payment.notes : {};
  const bookingId = notes.bookingId;

  if (!bookingId) {
    return { processed: false, reason: 'bookingId missing in payment notes' };
  }

  if (eventType === 'payment.captured') {
    await verifyPayment({
      bookingId,
      paymentStatus: 'success',
      providerPaymentId: payment.id,
    });
    return { processed: true, status: 'confirmed' };
  }

  if (eventType === 'payment.failed') {
    await verifyPayment({
      bookingId,
      paymentStatus: 'failed',
      providerPaymentId: payment ? payment.id : null,
    });
    return { processed: true, status: 'payment_failed' };
  }

  return { processed: true, status: 'ignored' };
}

module.exports = { initiateUpiPayment, verifyPayment, verifyRazorpayWebhookSignature, processWebhookEvent };
