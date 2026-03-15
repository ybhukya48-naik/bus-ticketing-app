const db = require('../config/db');

async function listOffers() {
  const query = `
    SELECT id, title, description, cta_label, start_color, end_color, created_at
    FROM offers
    WHERE is_active = TRUE
    ORDER BY created_at DESC
  `;
  const { rows } = await db.query(query);
  return rows;
}

async function listAdvertisements() {
  const query = `
    SELECT id, business_name, business_type, location, ad_image, ad_description, monthly_plan, created_at
    FROM advertisements
    WHERE is_active = TRUE
    ORDER BY created_at DESC
  `;
  const { rows } = await db.query(query);
  return rows;
}

async function createAdvertisement(payload) {
  const {
    businessName,
    businessType,
    location,
    adImage,
    adDescription,
    monthlyPlan,
  } = payload;

  if (!businessName || !businessType) {
    const error = new Error('businessName and businessType are required');
    error.statusCode = 400;
    throw error;
  }

  const query = `
    INSERT INTO advertisements (business_name, business_type, location, ad_image, ad_description, monthly_plan)
    VALUES ($1, $2, $3, $4, $5, $6)
    RETURNING id, business_name, business_type, location, ad_image, ad_description, monthly_plan, created_at
  `;

  const { rows } = await db.query(query, [
    businessName,
    businessType,
    location || null,
    adImage || null,
    adDescription || null,
    monthlyPlan || null,
  ]);

  return rows[0];
}

async function listPartners() {
  const query = `
    SELECT id, partner_type, name, location, description, contact_phone, commission_rate, created_at
    FROM travel_partners
    WHERE is_active = TRUE
    ORDER BY created_at DESC
  `;
  const { rows } = await db.query(query);
  return rows;
}

async function createPartner(payload) {
  const { partnerType, name, location, description, contactPhone, commissionRate } = payload;
  if (!partnerType || !name) {
    const error = new Error('partnerType and name are required');
    error.statusCode = 400;
    throw error;
  }

  const query = `
    INSERT INTO travel_partners (partner_type, name, location, description, contact_phone, commission_rate)
    VALUES ($1, $2, $3, $4, $5, $6)
    RETURNING id, partner_type, name, location, description, contact_phone, commission_rate, created_at
  `;

  const { rows } = await db.query(query, [
    partnerType,
    name,
    location || null,
    description || null,
    contactPhone || null,
    Number(commissionRate || 0),
  ]);

  return rows[0];
}

async function listHotels() {
  const query = `
    SELECT id, name, location, description, contact_phone, commission_rate, created_at
    FROM travel_partners
    WHERE is_active = TRUE
      AND lower(partner_type) = 'hotel'
    ORDER BY created_at DESC
  `;
  const { rows } = await db.query(query);
  return rows;
}

async function profileStats(userId) {
  const query = `
    SELECT
      COUNT(b.id)::int AS trips_completed,
      COALESCE(SUM(r.distance_km), 0)::numeric(12,2) AS distance_travelled_km,
      COALESCE(SUM(CASE WHEN b.status IN ('confirmed', 'completed') THEN b.total_fare * 0.03 ELSE 0 END), 0)::numeric(12,2) AS rewards_earned
    FROM bookings b
    LEFT JOIN schedules s ON s.id = b.schedule_id
    LEFT JOIN routes r ON r.id = s.route_id
    WHERE b.user_id = $1
      AND b.status <> 'cancelled'
  `;

  const { rows } = await db.query(query, [userId]);
  const row = rows[0] || {};

  return {
    tripsCompleted: Number(row.trips_completed || 0),
    distanceTravelledKm: Number(row.distance_travelled_km || 0),
    rewardsEarned: Number(row.rewards_earned || 0),
  };
}

module.exports = {
  listOffers,
  listAdvertisements,
  createAdvertisement,
  listPartners,
  createPartner,
  listHotels,
  profileStats,
};
