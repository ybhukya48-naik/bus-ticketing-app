const db = require('../config/db');

function clamp(value, min, max) {
  return Math.max(min, Math.min(max, value));
}

function buildCrowdIndicator(predictedUtilizationPct) {
  if (predictedUtilizationPct >= 90) {
    return {
      level: 'high',
      color: 'red',
      label: 'Full / Rush expected',
    };
  }

  if (predictedUtilizationPct >= 65) {
    return {
      level: 'medium',
      color: 'yellow',
      label: 'Moderate crowd expected',
    };
  }

  return {
    level: 'low',
    color: 'green',
    label: 'Comfortably available',
  };
}

function buildJourneyAssurance({ availableSeats, seatCount, predictedUtilizationPct }) {
  if (availableSeats >= seatCount && predictedUtilizationPct < 85) {
    return {
      code: 'seat_confirmed',
      label: 'Seat Confirmed',
      confidencePercent: clamp(96 - Math.round(predictedUtilizationPct * 0.3), 70, 99),
      message: 'Seats are available with low risk of sell-out.',
    };
  }

  if (availableSeats >= seatCount) {
    return {
      code: 'high_chance',
      label: 'High Chance',
      confidencePercent: clamp(80 - Math.round((predictedUtilizationPct - 70) * 0.8), 50, 90),
      message: 'Book soon. This service is likely to fill quickly.',
    };
  }

  return {
    code: 'not_available',
    label: 'No Seat',
    confidencePercent: 0,
    message: 'Requested seats are not available. Try the next service.',
  };
}

function buildSmartAllocation({ distanceKm, totalSeats, isFreeTravel }) {
  const distance = Number(distanceKm) || 0;
  let travelClass = 'short';
  let priorityScore = 45;

  if (distance >= 100) {
    travelClass = 'long';
    priorityScore = 92;
  } else if (distance >= 40) {
    travelClass = 'medium';
    priorityScore = 70;
  }

  const longDistanceReserve = Math.max(1, Math.round(totalSeats * 0.35));
  const paidReserve = Math.max(1, Math.round(totalSeats * 0.25));
  const generalPool = Math.max(totalSeats - longDistanceReserve - paidReserve, 0);

  let recommendation = 'Use general pool allocation.';
  if (travelClass === 'long') {
    recommendation = 'Assign from long-distance reserve for better journey comfort.';
  } else if (travelClass === 'medium' && isFreeTravel) {
    recommendation = 'Assign from general pool and preserve long-distance reserve.';
  }

  return {
    distanceKm: distance,
    travelClass,
    priorityScore,
    quotaPlan: {
      longDistanceReserve,
      paidReserve,
      generalPool,
    },
    recommendation,
  };
}

async function getJourneyIntelligence({ scheduleId, seatCount = 1, distanceKm, isFreeTravel = false }) {
  const scheduleRes = await db.query(
    `
    SELECT
      s.id,
      s.departure_time,
      s.arrival_time,
      r.distance_km,
      r.source_city,
      r.destination_city
    FROM schedules s
    JOIN routes r ON r.id = s.route_id
    WHERE s.id = $1
    LIMIT 1
    `,
    [scheduleId]
  );

  const schedule = scheduleRes.rows[0];
  if (!schedule) {
    const error = new Error('Bus schedule not found');
    error.statusCode = 404;
    throw error;
  }

  const seatStatsRes = await db.query(
    `
    SELECT
      COUNT(*)::int AS total_seats,
      COUNT(*) FILTER (WHERE is_booked = TRUE OR status = 'booked')::int AS booked_seats,
      COUNT(*) FILTER (
        WHERE status = 'locked'
          AND locked_until IS NOT NULL
          AND locked_until > NOW()
      )::int AS locked_seats,
      COUNT(*) FILTER (
        WHERE is_booked = FALSE
          AND (status = 'available' OR status = 'female_reserved' OR (status = 'locked' AND (locked_until IS NULL OR locked_until <= NOW())))
      )::int AS available_seats,
      COUNT(*) FILTER (
        WHERE status = 'locked'
          AND locked_until IS NOT NULL
          AND locked_until > NOW()
          AND locked_until <= NOW() + INTERVAL '10 minutes'
      )::int AS expiring_locks_10m
    FROM seats
    WHERE schedule_id = $1
    `,
    [scheduleId]
  );

  const seatStats = seatStatsRes.rows[0] || {
    total_seats: 0,
    booked_seats: 0,
    locked_seats: 0,
    available_seats: 0,
    expiring_locks_10m: 0,
  };

  const demandRes = await db.query(
    `
    SELECT
      COUNT(*) FILTER (WHERE b.created_at >= NOW() - INTERVAL '2 hours' AND b.status <> 'cancelled')::int AS recent_bookings,
      COUNT(*) FILTER (WHERE b.status <> 'cancelled')::int AS active_bookings,
      COUNT(*) FILTER (
        WHERE bp.stop_time IS NOT NULL
          AND dp.stop_time IS NOT NULL
          AND dp.stop_time < s.arrival_time - INTERVAL '15 minutes'
          AND b.status <> 'cancelled'
      )::int AS mid_stop_drop_count
    FROM bookings b
    JOIN schedules s ON s.id = b.schedule_id
    LEFT JOIN boarding_points bp ON bp.id = b.boarding_point_id
    LEFT JOIN boarding_points dp ON dp.id = b.dropping_point_id
    WHERE b.schedule_id = $1
    `,
    [scheduleId]
  );

  const demandStats = demandRes.rows[0] || {
    recent_bookings: 0,
    active_bookings: 0,
    mid_stop_drop_count: 0,
  };

  const totalSeats = Number(seatStats.total_seats) || 0;
  const bookedSeats = Number(seatStats.booked_seats) || 0;
  const lockedSeats = Number(seatStats.locked_seats) || 0;
  const availableSeats = Number(seatStats.available_seats) || 0;
  const expiringLocks10m = Number(seatStats.expiring_locks_10m) || 0;
  const seatCountRequested = Math.max(1, Number(seatCount) || 1);

  const currentUtilizationPct = totalSeats > 0 ? ((bookedSeats + lockedSeats) / totalSeats) * 100 : 0;
  const bookingVelocityPerHour = (Number(demandStats.recent_bookings) || 0) / 2;
  const predictedAdditionalFill30m = Math.round(bookingVelocityPerHour * 0.5);
  const predictedUtilizationPct = totalSeats > 0
    ? clamp(((bookedSeats + lockedSeats + predictedAdditionalFill30m) / totalSeats) * 100, 0, 100)
    : 0;

  const crowd = buildCrowdIndicator(predictedUtilizationPct);
  const assurance = buildJourneyAssurance({
    availableSeats,
    seatCount: seatCountRequested,
    predictedUtilizationPct,
  });
  const smartAllocation = buildSmartAllocation({
    distanceKm: distanceKm || schedule.distance_km,
    totalSeats,
    isFreeTravel,
  });

  const midStopDropCount = Number(demandStats.mid_stop_drop_count) || 0;
  const dynamicReleaseSeats = Math.min(expiringLocks10m, Math.max(availableSeats, 0));
  const zeroEmptySeatPotentialPct = totalSeats > 0
    ? clamp(Math.round(((midStopDropCount + dynamicReleaseSeats) / totalSeats) * 100), 0, 100)
    : 0;

  const freeTravelLoadFactor = isFreeTravel ? 1 : 0;
  const paidLoadFactor = 1 - freeTravelLoadFactor;

  const routeDemandIndex = clamp(
    Math.round((predictedUtilizationPct * 0.65) + (bookingVelocityPerHour * 3.5)),
    0,
    100
  );

  let demandAction = 'Maintain current frequency.';
  if (routeDemandIndex >= 85) {
    demandAction = 'Add an extra bus in peak slots for this route.';
  } else if (routeDemandIndex <= 35) {
    demandAction = 'Consider smaller capacity bus or reduced off-peak frequency.';
  }

  return {
    scheduleId,
    route: {
      source: schedule.source_city,
      destination: schedule.destination_city,
      distanceKm: Number(schedule.distance_km) || 0,
    },
    seatUtilization: {
      totalSeats,
      bookedSeats,
      lockedSeats,
      availableSeats,
      currentUtilizationPercent: Number(currentUtilizationPct.toFixed(1)),
      predictedUtilizationPercent30m: Number(predictedUtilizationPct.toFixed(1)),
    },
    journeyAssurance: assurance,
    crowdIndicator: {
      ...crowd,
      score: Math.round(predictedUtilizationPct),
    },
    smartSeatAllocation: smartAllocation,
    midStopSeatReuse: {
      estimatedUpcomingDrops: midStopDropCount,
      reusePotentialPercent: zeroEmptySeatPotentialPct,
      recommendation: midStopDropCount > 0
        ? 'Enable automatic reassignment for mid-stop drop seats.'
        : 'No major mid-stop drop trend detected for this service.',
    },
    dynamicSeatRelease: {
      releaseableInNext10Minutes: dynamicReleaseSeats,
      recommendation: dynamicReleaseSeats > 0
        ? 'Auto-release expiring locks and notify waiting passengers.'
        : 'No immediate lock release opportunities found.',
    },
    hybridFreePaidBalance: {
      freeTravelLoadFactor,
      paidLoadFactor,
      recommendation: isFreeTravel
        ? 'Keep paid reserve protected while allocating from general pool.'
        : 'Use paid reserve first, then shift to general pool.',
    },
    revenueLeakageControl: {
      digitalCoveragePercent: totalSeats > 0 ? Math.round((bookedSeats / totalSeats) * 100) : 0,
      leakageRisk: bookedSeats < totalSeats * 0.4 ? 'medium' : 'low',
      recommendation: 'Capture all onboard passengers through QR validation.',
    },
    demandOptimization: {
      routeDemandIndex,
      suggestedAction: demandAction,
    },
    parcelSmartUtilization: {
      dualModeEnabled: true,
      suggestedParcelSlots: availableSeats <= 3 ? 2 : 0,
      recommendation: availableSeats <= 3
        ? 'Promote last-mile parcel booking for remaining cargo capacity.'
        : 'Prioritize passenger occupancy before enabling parcel slots.',
    },
    policyInsights: {
      freeSchemeOptimizationReady: true,
      recommendation: 'Use route-wise free vs paid load factors for scheme planning.',
    },
    emergencySafety: {
      sosReady: true,
      controlRoomIntegration: 'ready',
      recommendation: 'Keep one-tap SOS with live bus location sharing enabled.',
    },
  };
}

module.exports = { getJourneyIntelligence };
