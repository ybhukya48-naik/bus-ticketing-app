const axios = require('axios');
const db = require('../config/db');

async function syncTgsrtcRoutes() {
  if (!process.env.TGSRTC_API_BASE_URL) {
    return { synced: false, reason: 'TGSRTC API base URL not configured' };
  }

  const response = await axios.get(`${process.env.TGSRTC_API_BASE_URL}/routes`, {
    headers: process.env.TGSRTC_API_TOKEN ? { Authorization: `Bearer ${process.env.TGSRTC_API_TOKEN}` } : {},
    timeout: 15000,
  });

  const routes = response.data.routes || response.data || [];
  for (const route of routes) {
    await db.query(
      `INSERT INTO routes (source_city, destination_city, distance_km)
       VALUES ($1, $2, $3)
       ON CONFLICT DO NOTHING`,
      [route.source_city || route.source, route.destination_city || route.destination, route.distance_km || 0]
    );
  }

  return { synced: true, count: routes.length };
}

async function fetchTgsrtcTrackingFeed() {
  if (!process.env.TGSRTC_API_BASE_URL) {
    return [];
  }

  const response = await axios.get(`${process.env.TGSRTC_API_BASE_URL}/tracking`, {
    headers: process.env.TGSRTC_API_TOKEN ? { Authorization: `Bearer ${process.env.TGSRTC_API_TOKEN}` } : {},
    timeout: 15000,
  });

  return response.data.buses || response.data || [];
}

module.exports = { syncTgsrtcRoutes, fetchTgsrtcTrackingFeed };
