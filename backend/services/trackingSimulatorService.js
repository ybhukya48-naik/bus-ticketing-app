const db = require('../config/db');
const { updateTracking } = require('./trackingService');

let started = false;

const routePoints = [
  { lat: 17.385, lng: 78.4867 },
  { lat: 17.5505, lng: 78.5772 },
  { lat: 17.9689, lng: 79.5941 },
  { lat: 18.0047, lng: 79.5748 },
];

async function fetchDemoBusIds() {
  const query = `
    SELECT DISTINCT b.id, b.bus_number
    FROM buses b
    JOIN schedules s ON s.bus_id = b.id
    JOIN routes r ON r.id = s.route_id
    WHERE (r.source_city = 'Hyderabad' AND r.destination_city = 'Warangal')
       OR (r.source_city = 'Warangal' AND r.destination_city = 'Hyderabad')
    LIMIT 3
  `;

  const { rows } = await db.query(query);
  return rows;
}

function interpolate(a, b, factor) {
  return {
    lat: a.lat + (b.lat - a.lat) * factor,
    lng: a.lng + (b.lng - a.lng) * factor,
  };
}

function buildPathSamples() {
  const points = [];
  for (let i = 0; i < routePoints.length - 1; i += 1) {
    const from = routePoints[i];
    const to = routePoints[i + 1];
    for (let step = 0; step < 10; step += 1) {
      points.push(interpolate(from, to, step / 10));
    }
  }
  points.push(routePoints[routePoints.length - 1]);
  return points;
}

function startTrackingSimulator() {
  if (started) {
    return;
  }

  started = true;
  const path = buildPathSamples();

  fetchDemoBusIds()
    .then((buses) => {
      if (buses.length === 0) {
        console.log('Tracking simulator skipped: no Hyderabad/Warangal buses found');
        return;
      }

      let tick = 0;
      setInterval(async () => {
        try {
          for (let idx = 0; idx < buses.length; idx += 1) {
            const p = path[(tick + idx * 3) % path.length];
            await updateTracking({
              busId: buses[idx].id,
              latitude: p.lat,
              longitude: p.lng,
              speed: 62,
              heading: 74,
              eta: new Date(Date.now() + 90 * 60 * 1000).toISOString(),
              dataSource: 'simulator',
              busNumber: buses[idx].bus_number,
            });
          }
          tick += 1;
        } catch (error) {
          console.error('Tracking simulator error:', error.message);
        }
      }, 10000);

      console.log(`Tracking simulator started for ${buses.length} Hyderabad/Warangal buses`);
    })
    .catch((error) => {
      console.error('Tracking simulator failed to initialize:', error.message);
    });
}

module.exports = { startTrackingSimulator };
