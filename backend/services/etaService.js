const axios = require('axios');

function haversineKm(aLat, aLng, bLat, bLng) {
  const toRad = (d) => (d * Math.PI) / 180;
  const R = 6371;
  const dLat = toRad(bLat - aLat);
  const dLng = toRad(bLng - aLng);
  const aa = Math.sin(dLat / 2) ** 2 + Math.cos(toRad(aLat)) * Math.cos(toRad(bLat)) * Math.sin(dLng / 2) ** 2;
  return 2 * R * Math.asin(Math.sqrt(aa));
}

async function calculateEta({ currentLat, currentLng, stopLat, stopLng }) {
  const apiKey = process.env.GOOGLE_MAPS_API_KEY;

  if (!apiKey) {
    const km = haversineKm(currentLat, currentLng, stopLat, stopLng);
    const avgSpeedKmph = 42;
    const minutes = Math.max(2, Math.round((km / avgSpeedKmph) * 60));
    return { minutes, method: 'haversine' };
  }

  const url = 'https://maps.googleapis.com/maps/api/directions/json';
  const response = await axios.get(url, {
    params: {
      origin: `${currentLat},${currentLng}`,
      destination: `${stopLat},${stopLng}`,
      key: apiKey,
      mode: 'driving',
      departure_time: 'now',
    },
    timeout: 10000,
  });

  const route = response.data.routes && response.data.routes[0];
  const leg = route && route.legs && route.legs[0];
  if (!leg || !leg.duration || !leg.duration.value) {
    const km = haversineKm(currentLat, currentLng, stopLat, stopLng);
    const minutes = Math.max(2, Math.round((km / 42) * 60));
    return { minutes, method: 'fallback' };
  }

  return { minutes: Math.ceil(leg.duration.value / 60), method: 'google_directions' };
}

module.exports = { calculateEta };
