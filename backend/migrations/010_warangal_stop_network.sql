WITH warangal_routes(source_city, destination_city, distance_km) AS (
  VALUES
    ('Warangal', 'Khammam', 125),
    ('Khammam', 'Warangal', 125),
    ('Warangal', 'Nizamabad', 195),
    ('Nizamabad', 'Warangal', 195),
    ('Warangal', 'Adilabad', 310),
    ('Adilabad', 'Warangal', 310),
    ('Warangal', 'Tirupati', 570),
    ('Tirupati', 'Warangal', 570),
    ('Warangal', 'Vizianagaram', 640),
    ('Vizianagaram', 'Warangal', 640)
)
INSERT INTO routes (source_city, destination_city, distance_km)
SELECT wr.source_city, wr.destination_city, wr.distance_km
FROM warangal_routes wr
WHERE NOT EXISTS (
  SELECT 1
  FROM routes r
  WHERE lower(r.source_city) = lower(wr.source_city)
    AND lower(r.destination_city) = lower(wr.destination_city)
);

WITH bus_templates(operator_name, bus_number, bus_type, seat_layout, amenities) AS (
  VALUES
    ('Transitra', 'WGL-Transitra-05', 'Non AC Seater 3+2', '{"layout_type":"seater_3_2","decks":1,"rows":10,"columns":5}'::jsonb, ARRAY['Live Tracking','Women Seats']::text[]),
    ('APSRTC', 'WGL-APSRTC-06', 'AC Seater Sleeper 2+1', '{"layout_type":"seater_sleeper_mix","decks":2,"rows":10,"columns":4}'::jsonb, ARRAY['Live Tracking','Charging','Blanket']::text[]),
    ('VRL Travels', 'WGL-VRL-07', 'Multi Axle Volvo', '{"layout_type":"volvo_multi_axle","decks":1,"rows":11,"columns":4}'::jsonb, ARRAY['Wi-Fi','Charging','Water Bottle']::text[]),
    ('Morning Star Travels', 'WGL-MSTAR-08', 'Non AC Seater 2+2', '{"layout_type":"seater_2_2","decks":1,"rows":11,"columns":4}'::jsonb, ARRAY['Live Tracking','Reading Light']::text[]),
    ('Transitra', 'WGL-Transitra-09', 'AC Sleeper 1+1', '{"layout_type":"sleeper_1_1","decks":2,"rows":9,"columns":2}'::jsonb, ARRAY['Live Tracking','Blanket','Charging']::text[])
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
    ('WGL-Transitra-05', 'Warangal', 'Khammam', 1, 3, 329, 4.1),
    ('WGL-APSRTC-06', 'Warangal', 'Nizamabad', 2, 4, 589, 4.2),
    ('WGL-VRL-07', 'Warangal', 'Tirupati', 4, 9, 1299, 4.5),
    ('WGL-MSTAR-08', 'Khammam', 'Warangal', 3, 3, 349, 4.0),
    ('WGL-Transitra-09', 'Warangal', 'Vizianagaram', 6, 10, 1449, 4.4)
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
  SELECT 1
  FROM schedules s
  WHERE s.bus_id = b.id
    AND s.route_id = rp.route_id
    AND DATE(s.departure_time) = CURRENT_DATE
);

WITH target AS (
  SELECT s.id AS schedule_id, s.base_fare, b.bus_type
  FROM schedules s
  JOIN buses b ON b.id = s.bus_id
  WHERE b.bus_number IN ('WGL-Transitra-05','WGL-APSRTC-06','WGL-VRL-07','WGL-MSTAR-08','WGL-Transitra-09')
)
INSERT INTO seats (schedule_id, seat_number, deck, row_no, column_no, fare, seat_type, status, is_booked)
SELECT
  t.schedule_id,
  'S' || gs::text,
  CASE
    WHEN lower(t.bus_type) LIKE '%sleeper%' AND gs > 18 THEN 'upper'
    ELSE 'lower'
  END,
  ((gs - 1) / 5) + 1,
  ((gs - 1) % 5) + 1,
  t.base_fare + CASE WHEN lower(t.bus_type) LIKE '%volvo%' THEN 250 ELSE 0 END,
  CASE WHEN lower(t.bus_type) LIKE '%sleeper%' THEN 'sleeper' ELSE 'seater' END,
  'available',
  FALSE
FROM target t, generate_series(1, 40) AS gs
ON CONFLICT (schedule_id, seat_number) DO NOTHING;

WITH selected_schedules AS (
  SELECT s.id, r.source_city, r.destination_city, s.departure_time, s.arrival_time
  FROM schedules s
  JOIN routes r ON r.id = s.route_id
  WHERE lower(r.source_city) LIKE '%warangal%'
     OR lower(r.destination_city) LIKE '%warangal%'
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
      ('boarding'::varchar, 'Warangal Bus Station', 'Hanamkonda Main Road', -50),
      ('boarding'::varchar, 'Hanamkonda Chowrasta', 'Hanamkonda Junction', -35),
      ('boarding'::varchar, 'Kazipet Railway Feeder', 'Kazipet Railway Station', -20),
      ('boarding'::varchar, 'Mulugu X Road', 'Mulugu Cross Road', -10),
      ('boarding'::varchar, 'Mamnoor Junction', 'Mamnoor Bypass Point', -5),
      ('dropping'::varchar, 'Warangal Bypass', 'Warangal Highway Bypass', -25),
      ('dropping'::varchar, 'Hanamkonda', 'Hanamkonda Core City Stop', -15),
      ('dropping'::varchar, 'Kazipet', 'Kazipet Main Stand', -10),
      ('dropping'::varchar, 'Warangal Railway Station', 'Railway Colony Road', -5),
      ('dropping'::varchar, 'Warangal Main Stand', 'Warangal Central Bus Stand', 0)
  ) AS x(point_type, stop_name, address, offset_mins)
)
INSERT INTO boarding_points (schedule_id, point_type, stop_name, address, stop_time)
SELECT st.schedule_id, st.point_type, st.stop_name, st.address, st.stop_time
FROM stops st
WHERE NOT EXISTS (
  SELECT 1
  FROM boarding_points bp
  WHERE bp.schedule_id = st.schedule_id
    AND bp.point_type = st.point_type
    AND bp.stop_name = st.stop_name
);
