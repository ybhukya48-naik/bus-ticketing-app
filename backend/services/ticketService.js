const QRCode = require('qrcode');
const { updateTicketInfo } = require('../models/bookingModel');

async function generateTicketForBooking(bookingId) {
  const ticketUrl = `${process.env.PUBLIC_APP_URL || 'http://localhost:8095'}/#/ticket/${bookingId}`;
  const qrPayload = JSON.stringify({ bookingId, ticketUrl, issuedAt: new Date().toISOString() });
  const ticketQrData = await QRCode.toDataURL(qrPayload);

  await updateTicketInfo(bookingId, ticketQrData, ticketUrl);
  return { ticketQrData, ticketUrl };
}

module.exports = { generateTicketForBooking };
