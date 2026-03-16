const { v4: uuidv4 } = require('uuid');

const db = require('../config/db');

function normalizeParcelStatus(status) {
  const normalized = String(status || '').trim().toLowerCase();
  const allowed = new Set(['booked', 'loaded on bus', 'in transit', 'arrived', 'delivered']);
  return allowed.has(normalized) ? normalized : 'booked';
}

async function estimateParcelPricing({ weightKg, pickupLocation, destinationLocation }) {
  const weight = Number(weightKg || 0);
  if (!Number.isFinite(weight) || weight <= 0) {
    const error = new Error('weightKg must be greater than zero');
    error.statusCode = 400;
    throw error;
  }

  const route = `${pickupLocation || 'Pickup'} -> ${destinationLocation || 'Destination'}`;
  const base = 60;
  const perKg = 18;
  const routeFactor = Math.max(1, Math.min(4, Math.ceil(route.length / 40)));
  const price = Number((base + weight * perKg * (routeFactor * 0.75)).toFixed(2));

  return {
    estimatedPrice: price,
    currency: 'INR',
    weightKg: weight,
    busRoute: route,
    pricingBreakdown: {
      base,
      perKg,
      routeFactor,
    },
  };
}

async function createParcelBooking({
  userId,
  senderName,
  receiverName,
  pickupLocation,
  destinationLocation,
  weightKg,
  busRoute,
  price,
}) {
  if (!senderName || !receiverName || !pickupLocation || !destinationLocation) {
    const error = new Error('senderName, receiverName, pickupLocation and destinationLocation are required');
    error.statusCode = 400;
    throw error;
  }

  const normalizedWeight = Number(weightKg || 0);
  if (!Number.isFinite(normalizedWeight) || normalizedWeight <= 0) {
    const error = new Error('weightKg must be greater than zero');
    error.statusCode = 400;
    throw error;
  }

  const estimate = await estimateParcelPricing({
    weightKg: normalizedWeight,
    pickupLocation,
    destinationLocation,
  });
  const parcelId = `PARCEL-${Date.now()}-${uuidv4().slice(0, 6).toUpperCase()}`;
  const route = busRoute || estimate.busRoute;
  const parsedPrice = Number(price);
  const finalPrice = Number.isFinite(parsedPrice) && parsedPrice > 0
    ? parsedPrice
    : estimate.estimatedPrice;
  const history = [
    {
      status: 'booked',
      note: 'Parcel booking created',
      at: new Date().toISOString(),
    },
  ];

  const query = `
    INSERT INTO parcel_bookings (
      parcel_id, user_id, sender_name, receiver_name, pickup_location,
      destination_location, weight_kg, price, bus_route, tracking_status, status_history
    )
    VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, 'booked', $10::jsonb)
    RETURNING parcel_id, sender_name, receiver_name, pickup_location, destination_location,
              weight_kg, price, bus_route, tracking_status, status_history, created_at
  `;

  const { rows } = await db.query(query, [
    parcelId,
    userId,
    senderName,
    receiverName,
    pickupLocation,
    destinationLocation,
    normalizedWeight,
    finalPrice,
    route,
    JSON.stringify(history),
  ]);

  return rows[0];
}

async function trackParcel(parcelId) {
  if (!parcelId) {
    const error = new Error('parcelId is required');
    error.statusCode = 400;
    throw error;
  }

  const query = `
    SELECT parcel_id, sender_name, receiver_name, pickup_location, destination_location,
           weight_kg, price, bus_route, tracking_status, status_history, created_at, updated_at
    FROM parcel_bookings
    WHERE parcel_id = $1
    LIMIT 1
  `;

  const { rows } = await db.query(query, [parcelId]);
  if (!rows.length) {
    const error = new Error('Parcel not found');
    error.statusCode = 404;
    throw error;
  }

  return rows[0];
}

async function listUserParcels(userId) {
  const query = `
    SELECT parcel_id, sender_name, receiver_name, pickup_location, destination_location,
           weight_kg, price, bus_route, tracking_status, created_at, updated_at
    FROM parcel_bookings
    WHERE user_id = $1
    ORDER BY created_at DESC
  `;
  const { rows } = await db.query(query, [userId]);
  return rows;
}

async function updateParcelStatus({ parcelId, status, note }) {
  const nextStatus = normalizeParcelStatus(status);
  const current = await trackParcel(parcelId);
  const history = Array.isArray(current.status_history) ? [...current.status_history] : [];
  history.push({ status: nextStatus, note: note || '', at: new Date().toISOString() });

  const query = `
    UPDATE parcel_bookings
    SET tracking_status = $2,
        status_history = $3::jsonb,
        updated_at = NOW()
    WHERE parcel_id = $1
    RETURNING parcel_id, tracking_status, status_history, updated_at
  `;

  const { rows } = await db.query(query, [parcelId, nextStatus, JSON.stringify(history)]);
  return rows[0];
}

module.exports = {
  estimateParcelPricing,
  createParcelBooking,
  trackParcel,
  listUserParcels,
  updateParcelStatus,
};
