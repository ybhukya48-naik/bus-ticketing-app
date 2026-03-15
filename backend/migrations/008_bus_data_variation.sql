WITH new_routes(source_city, destination_city, distance_km) AS (
  VALUES
    ('Hyderabad', 'Vijayawada', 275),
    ('Hyderabad', 'Bangalore', 570),
    ('Hyderabad', 'Chennai', 630),
    ('Hyderabad', 'Warangal', 152),
    ('Hyderabad', 'Karimnagar', 165),
    ('Hyderabad', 'Visakhapatnam', 620)
)
INSERT INTO routes (source_city, destination_city, distance_km)
SELECT nr.source_city, nr.destination_city, nr.distance_km
FROM new_routes nr
WHERE NOT EXISTS (
  SELECT 1 FROM routes r
  WHERE lower(r.source_city) = lower(nr.source_city)
    AND lower(r.destination_city) = lower(nr.destination_city)
);

WITH new_operators(name, rating) AS (
  VALUES
    ('Transitra', 4.4),
    ('APSRTC', 4.2),
    ('VRL Travels', 4.5),
    ('Orange Travels', 4.3),
    ('Sri Atluri Travels', 4.1),
    ('Morning Star Travels', 4.0)
)
INSERT INTO operators (name, rating)
SELECT no.name, no.rating
FROM new_operators no
WHERE NOT EXISTS (
  SELECT 1 FROM operators o WHERE lower(o.name) = lower(no.name)
);

WITH bus_seed(operator_name, bus_number, bus_type, amenities, seat_layout) AS (
  VALUES
    ('Transitra', 'Transitra-2001', 'AC Seater 2+2', ARRAY['Live Tracking','Charging','Emergency SOS']::text[], '{"layout_type":"seater_2_2","decks":1,"rows":11,"columns":4}'::jsonb),
    ('APSRTC', 'APSRTC-3401', 'Non AC Sleeper', ARRAY['Live Tracking','Reading Light']::text[], '{"layout_type":"sleeper_2_1","decks":2,"rows":8,"columns":3}'::jsonb),
    ('VRL Travels', 'VRL-8801', 'Luxury Volvo', ARRAY['Live Tracking','Blanket','Wi-Fi','Charging']::text[], '{"layout_type":"volvo_luxury","decks":1,"rows":10,"columns":4}'::jsonb),
    ('Orange Travels', 'ORANGE-1250', 'AC Sleeper 2+1', ARRAY['Live Tracking','Blanket','Water Bottle']::text[], '{"layout_type":"sleeper_2_1","decks":2,"rows":9,"columns":3}'::jsonb),
    ('Sri Atluri Travels', 'SAT-4012', 'AC Seater 2+2', ARRAY['Live Tracking','Charging']::text[], '{"layout_type":"seater_2_2","decks":1,"rows":11,"columns":4}'::jsonb),
    ('Morning Star Travels', 'MSTAR-7781', 'AC Sleeper 2+1', ARRAY['Live Tracking','Blanket']::text[], '{"layout_type":"sleeper_2_1","decks":2,"rows":8,"columns":3}'::jsonb)
),
operator_pick AS (
  SELECT lower(name) AS name_key, MIN(id::text)::uuid AS operator_id
  FROM operators
  GROUP BY lower(name)
)
INSERT INTO buses (operator_id, bus_number, bus_type, amenities, seat_layout)
SELECT op.operator_id, bs.bus_number, bs.bus_type, bs.amenities, bs.seat_layout
FROM bus_seed bs
JOIN operator_pick op ON op.name_key = lower(bs.operator_name)
WHERE NOT EXISTS (
  SELECT 1 FROM buses b WHERE b.bus_number = bs.bus_number
)
ON CONFLICT (bus_number) DO UPDATE
SET operator_id = EXCLUDED.operator_id,
    bus_type = EXCLUDED.bus_type,
    amenities = EXCLUDED.amenities,
    seat_layout = EXCLUDED.seat_layout;

WITH schedule_seed(bus_number, source_city, destination_city, dep_offset_hours, duration_hours, fare, rating) AS (
  VALUES
    ('Transitra-2001', 'Hyderabad', 'Warangal', 3, 3, 499, 4.2),
    ('APSRTC-3401', 'Hyderabad', 'Karimnagar', 4, 4, 459, 4.0),
    ('VRL-8801', 'Hyderabad', 'Bangalore', 6, 10, 1399, 4.6),
    ('ORANGE-1250', 'Hyderabad', 'Vijayawada', 2, 6, 799, 4.3),
    ('SAT-4012', 'Hyderabad', 'Chennai', 5, 12, 1499, 4.1),
    ('MSTAR-7781', 'Hyderabad', 'Visakhapatnam', 7, 13, 1599, 4.2)
),
route_pick AS (
  SELECT lower(source_city) AS source_key, lower(destination_city) AS destination_key, MIN(id::text)::uuid AS route_id
  FROM routes
  GROUP BY lower(source_city), lower(destination_city)
)
INSERT INTO schedules (bus_id, route_id, departure_time, arrival_time, base_fare, rating, cancellation_policy)
SELECT
  b.id,
  rp.route_id,
  NOW() + (ss.dep_offset_hours::text || ' hour')::interval,
  NOW() + (ss.dep_offset_hours::text || ' hour')::interval + (ss.duration_hours::text || ' hour')::interval,
  ss.fare,
  ss.rating,
  'Free cancellation up to 8 hours before departure'
FROM schedule_seed ss
JOIN buses b ON b.bus_number = ss.bus_number
JOIN route_pick rp
  ON rp.source_key = lower(ss.source_city)
 AND rp.destination_key = lower(ss.destination_city)
WHERE NOT EXISTS (
  SELECT 1 FROM schedules s
  WHERE s.bus_id = b.id
    AND s.route_id = rp.route_id
    AND DATE(s.departure_time) = CURRENT_DATE
);

WITH target_schedules AS (
  SELECT s.id AS schedule_id, s.base_fare, b.bus_type
  FROM schedules s
  JOIN buses b ON b.id = s.bus_id
  WHERE b.bus_number IN ('Transitra-2001', 'APSRTC-3401', 'VRL-8801', 'ORANGE-1250', 'SAT-4012', 'MSTAR-7781')
),
seat_series AS (
  SELECT
    ts.schedule_id,
    ts.base_fare,
    ts.bus_type,
    gs AS seat_no
  FROM target_schedules ts
  CROSS JOIN generate_series(1, 36) AS gs
)
INSERT INTO seats (schedule_id, seat_number, deck, row_no, column_no, fare, seat_type, status, is_booked)
SELECT
  ss.schedule_id,
  'S' || ss.seat_no::text,
  CASE
    WHEN lower(ss.bus_type) LIKE '%sleeper%' AND ss.seat_no > 18 THEN 'upper'
    ELSE 'lower'
  END,
  ((ss.seat_no - 1) / 4) + 1,
  ((ss.seat_no - 1) % 4) + 1,
  ss.base_fare + (CASE WHEN lower(ss.bus_type) LIKE '%luxury%' THEN 200 ELSE 0 END),
  CASE WHEN lower(ss.bus_type) LIKE '%sleeper%' THEN 'sleeper' ELSE 'seater' END,
  'available',
  FALSE
FROM seat_series ss
ON CONFLICT (schedule_id, seat_number) DO NOTHING;

WITH random_booked AS (
  SELECT id
  FROM seats
  WHERE is_booked = FALSE
  ORDER BY random()
  LIMIT 60
)
UPDATE seats
SET is_booked = TRUE,
    status = 'booked',
    updated_at = NOW()
WHERE id IN (SELECT id FROM random_booked);

WITH female_reserved AS (
  SELECT id
  FROM seats
  WHERE is_booked = FALSE
  ORDER BY random()
  LIMIT 40
)
UPDATE seats
SET is_female_reserved = TRUE,
    status = 'female_reserved',
    updated_at = NOW()
WHERE id IN (SELECT id FROM female_reserved);
