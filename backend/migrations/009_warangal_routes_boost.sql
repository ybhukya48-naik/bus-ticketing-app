WITH warangal_routes(source_city, destination_city, distance_km) AS (
  VALUES
    ('Warangal', 'Hyderabad', 152),
    ('Warangal', 'Vijayawada', 210),
    ('Warangal', 'Bangalore', 710),
    ('Warangal', 'Karimnagar', 80),
    ('Warangal', 'Visakhapatnam', 590),
    ('Hyderabad', 'Warangal', 152)
)
INSERT INTO routes (source_city, destination_city, distance_km)
SELECT wr.source_city, wr.destination_city, wr.distance_km
FROM warangal_routes wr
WHERE NOT EXISTS (
  SELECT 1 FROM routes r
  WHERE lower(r.source_city) = lower(wr.source_city)
    AND lower(r.destination_city) = lower(wr.destination_city)
);

WITH bus_templates(operator_name, bus_number, bus_type, seat_layout, amenities) AS (
  VALUES
    ('Transitra', 'WGL-Transitra-01', 'AC Seater 2+2', '{"layout_type":"seater_2_2","decks":1,"rows":11,"columns":4}'::jsonb, ARRAY['Live Tracking','Charging','Women Seats']::text[]),
    ('APSRTC', 'WGL-APSRTC-02', 'AC Sleeper 2+1', '{"layout_type":"sleeper_2_1","decks":2,"rows":9,"columns":3}'::jsonb, ARRAY['Live Tracking','Blanket','Charging']::text[]),
    ('VRL Travels', 'WGL-VRL-03', 'Luxury Volvo', '{"layout_type":"volvo_luxury","decks":1,"rows":10,"columns":4}'::jsonb, ARRAY['Live Tracking','Wi-Fi','Charging']::text[]),
    ('Morning Star Travels', 'WGL-MSTAR-04', 'Non AC Sleeper', '{"layout_type":"sleeper_2_1","decks":2,"rows":8,"columns":3}'::jsonb, ARRAY['Live Tracking','Reading Light']::text[])
),
operator_pick AS (
  SELECT lower(name) AS name_key, MIN(id::text)::uuid AS operator_id
  FROM operators
  GROUP BY lower(name)
)
INSERT INTO buses (operator_id, bus_number, bus_type, seat_layout, amenities)
SELECT op.operator_id, bt.bus_number, bt.bus_type, bt.seat_layout, bt.amenities
FROM bus_templates bt
JOIN operator_pick op ON op.name_key = lower(bt.operator_name)
ON CONFLICT (bus_number) DO UPDATE
SET bus_type = EXCLUDED.bus_type,
    seat_layout = EXCLUDED.seat_layout,
    amenities = EXCLUDED.amenities;

WITH schedule_seed(bus_number, source_city, destination_city, dep_hour, duration_hours, base_fare, rating) AS (
  VALUES
    ('WGL-Transitra-01', 'Warangal', 'Hyderabad', 2, 3, 449, 4.3),
    ('WGL-Transitra-01', 'Hyderabad', 'Warangal', 6, 3, 449, 4.2),
    ('WGL-APSRTC-02', 'Warangal', 'Vijayawada', 4, 5, 699, 4.2),
    ('WGL-VRL-03', 'Warangal', 'Bangalore', 7, 11, 1399, 4.5),
    ('WGL-MSTAR-04', 'Warangal', 'Karimnagar', 3, 2, 349, 4.1)
),
route_pick AS (
  SELECT lower(source_city) AS src, lower(destination_city) AS dst, MIN(id::text)::uuid AS route_id
  FROM routes
  GROUP BY lower(source_city), lower(destination_city)
)
INSERT INTO schedules (bus_id, route_id, departure_time, arrival_time, base_fare, rating, cancellation_policy)
SELECT
  b.id,
  rp.route_id,
  NOW() + (ss.dep_hour::text || ' hour')::interval,
  NOW() + (ss.dep_hour::text || ' hour')::interval + (ss.duration_hours::text || ' hour')::interval,
  ss.base_fare,
  ss.rating,
  'Free cancellation up to 8 hours before departure'
FROM schedule_seed ss
JOIN buses b ON b.bus_number = ss.bus_number
JOIN route_pick rp ON rp.src = lower(ss.source_city) AND rp.dst = lower(ss.destination_city)
WHERE NOT EXISTS (
  SELECT 1 FROM schedules s
  WHERE s.bus_id = b.id
    AND s.route_id = rp.route_id
    AND DATE(s.departure_time) = CURRENT_DATE
);

WITH target AS (
  SELECT s.id AS schedule_id, s.base_fare, b.bus_type
  FROM schedules s
  JOIN buses b ON b.id = s.bus_id
  WHERE b.bus_number IN ('WGL-Transitra-01','WGL-APSRTC-02','WGL-VRL-03','WGL-MSTAR-04')
)
INSERT INTO seats (schedule_id, seat_number, deck, row_no, column_no, fare, seat_type, status, is_booked)
SELECT
  t.schedule_id,
  'S' || gs::text,
  CASE WHEN lower(t.bus_type) LIKE '%sleeper%' AND gs > 18 THEN 'upper' ELSE 'lower' END,
  ((gs - 1) / 4) + 1,
  ((gs - 1) % 4) + 1,
  t.base_fare + CASE WHEN lower(t.bus_type) LIKE '%luxury%' THEN 200 ELSE 0 END,
  CASE WHEN lower(t.bus_type) LIKE '%sleeper%' THEN 'sleeper' ELSE 'seater' END,
  'available',
  FALSE
FROM target t, generate_series(1, 36) AS gs
ON CONFLICT (schedule_id, seat_number) DO NOTHING;

WITH selected_schedules AS (
  SELECT s.id, r.source_city, r.destination_city, s.departure_time, s.arrival_time
  FROM schedules s
  JOIN routes r ON r.id = s.route_id
  JOIN buses b ON b.id = s.bus_id
  WHERE b.bus_number IN ('WGL-Transitra-01','WGL-APSRTC-02','WGL-VRL-03','WGL-MSTAR-04')
),
stops AS (
  SELECT
    ss.id AS schedule_id,
    x.point_type,
    x.stop_name,
    x.address,
    CASE
      WHEN x.point_type = 'boarding' THEN ss.departure_time + (x.offset_mins::text || ' minutes')::interval
      ELSE ss.arrival_time + (x.offset_mins::text || ' minutes')::interval
    END AS stop_time
  FROM selected_schedules ss,
  LATERAL (
    VALUES
      ('boarding'::varchar, ss.source_city || ' Central', ss.source_city || ' Central Bus Point', -40),
      ('boarding'::varchar, ss.source_city || ' Ring Road', ss.source_city || ' Ring Road Stop', -15),
      ('boarding'::varchar, ss.source_city || ' Railway Station', ss.source_city || ' Railway Feeder', -5),
      ('dropping'::varchar, ss.destination_city || ' Bypass', ss.destination_city || ' Bypass Stop', -20),
      ('dropping'::varchar, ss.destination_city || ' Main Stand', ss.destination_city || ' Main Bus Stand', 0)
  ) AS x(point_type, stop_name, address, offset_mins)
)
INSERT INTO boarding_points (schedule_id, point_type, stop_name, address, stop_time)
SELECT st.schedule_id, st.point_type, st.stop_name, st.address, st.stop_time
FROM stops st
WHERE NOT EXISTS (
  SELECT 1 FROM boarding_points bp
  WHERE bp.schedule_id = st.schedule_id
    AND bp.point_type = st.point_type
    AND bp.stop_name = st.stop_name
);
