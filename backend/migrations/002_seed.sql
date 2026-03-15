INSERT INTO operators (name, rating)
VALUES
  ('Orange Travels', 4.5),
  ('SRS Travels', 4.2),
  ('VRL Travels', 4.3)
ON CONFLICT DO NOTHING;

INSERT INTO routes (source_city, destination_city, distance_km)
VALUES
  ('Hyderabad', 'Bengaluru', 570),
  ('Hyderabad', 'Chennai', 630),
  ('Vijayawada', 'Bengaluru', 650),
  ('Hyderabad', 'Warangal', 150),
  ('Warangal', 'Hyderabad', 150)
ON CONFLICT DO NOTHING;

WITH op AS (
  SELECT id FROM operators WHERE name = 'Orange Travels' LIMIT 1
), rt AS (
  SELECT id FROM routes WHERE source_city = 'Hyderabad' AND destination_city = 'Bengaluru' LIMIT 1
), bus AS (
  INSERT INTO buses (operator_id, bus_number, bus_type, amenities, seat_layout)
  SELECT op.id, 'TS09AB1234', 'AC Sleeper', ARRAY['Wi-Fi', 'Charging', 'Blanket'], '{"decks":2}'::jsonb
  FROM op
  ON CONFLICT (bus_number) DO UPDATE SET bus_type = EXCLUDED.bus_type
  RETURNING id
)
INSERT INTO schedules (bus_id, route_id, departure_time, arrival_time, base_fare, rating, cancellation_policy)
SELECT bus.id, rt.id, NOW() + INTERVAL '1 day', NOW() + INTERVAL '1 day 8 hours', 999, 4.5, 'Free cancellation up to 12 hours'
FROM bus, rt
ON CONFLICT DO NOTHING;

WITH sch AS (
  SELECT id, base_fare FROM schedules ORDER BY created_at DESC LIMIT 1
)
INSERT INTO seats (schedule_id, seat_number, deck, row_no, column_no, fare)
SELECT sch.id, 'L' || gs::text, 'lower', ((gs - 1) / 4) + 1, ((gs - 1) % 4) + 1, sch.base_fare
FROM sch, generate_series(1, 20) AS gs
ON CONFLICT (schedule_id, seat_number) DO NOTHING;

WITH sch AS (
  SELECT id, base_fare FROM schedules ORDER BY created_at DESC LIMIT 1
)
INSERT INTO seats (schedule_id, seat_number, deck, row_no, column_no, fare)
SELECT sch.id, 'U' || gs::text, 'upper', ((gs - 1) / 4) + 1, ((gs - 1) % 4) + 1, sch.base_fare + 100
FROM sch, generate_series(1, 20) AS gs
ON CONFLICT (schedule_id, seat_number) DO NOTHING;

WITH sch AS (
  SELECT id, departure_time, arrival_time FROM schedules ORDER BY created_at DESC LIMIT 1
)
INSERT INTO boarding_points (schedule_id, point_type, stop_name, address, stop_time)
SELECT id, 'boarding', 'Ameerpet Metro', 'Ameerpet, Hyderabad', departure_time - INTERVAL '15 minutes' FROM sch
ON CONFLICT DO NOTHING;

WITH sch AS (
  SELECT id, departure_time FROM schedules ORDER BY created_at DESC LIMIT 1
)
INSERT INTO boarding_points (schedule_id, point_type, stop_name, address, stop_time)
SELECT id, 'boarding', 'Miyapur X Road', 'Miyapur, Hyderabad', departure_time - INTERVAL '45 minutes' FROM sch
ON CONFLICT DO NOTHING;

WITH sch AS (
  SELECT id, arrival_time FROM schedules ORDER BY created_at DESC LIMIT 1
)
INSERT INTO boarding_points (schedule_id, point_type, stop_name, address, stop_time)
SELECT id, 'dropping', 'Majestic Circle', 'Majestic, Bengaluru', arrival_time - INTERVAL '20 minutes' FROM sch
ON CONFLICT DO NOTHING;

WITH sch AS (
  SELECT id, arrival_time FROM schedules ORDER BY created_at DESC LIMIT 1
)
INSERT INTO boarding_points (schedule_id, point_type, stop_name, address, stop_time)
SELECT id, 'dropping', 'Silk Board', 'BTM Layout, Bengaluru', arrival_time FROM sch
ON CONFLICT DO NOTHING;

WITH op AS (
  SELECT id FROM operators WHERE name = 'SRS Travels' LIMIT 1
), rt AS (
  SELECT id FROM routes WHERE source_city = 'Hyderabad' AND destination_city = 'Warangal' LIMIT 1
), bus AS (
  INSERT INTO buses (operator_id, bus_number, bus_type, amenities, seat_layout)
  SELECT op.id, 'TS10HW2026', 'AC Seater', ARRAY['Wi-Fi', 'Charging'], '{"decks":1}'::jsonb
  FROM op
  ON CONFLICT (bus_number) DO UPDATE SET bus_type = EXCLUDED.bus_type
  RETURNING id
)
INSERT INTO schedules (bus_id, route_id, departure_time, arrival_time, base_fare, rating, cancellation_policy)
SELECT bus.id, rt.id, NOW() + INTERVAL '6 hours', NOW() + INTERVAL '10 hours', 499, 4.3, 'Partial refund up to 6 hours'
FROM bus, rt
ON CONFLICT DO NOTHING;

WITH op AS (
  SELECT id FROM operators WHERE name = 'VRL Travels' LIMIT 1
), rt AS (
  SELECT id FROM routes WHERE source_city = 'Warangal' AND destination_city = 'Hyderabad' LIMIT 1
), bus AS (
  INSERT INTO buses (operator_id, bus_number, bus_type, amenities, seat_layout)
  SELECT op.id, 'TS11WH2026', 'Non-AC Seater', ARRAY['Water Bottle'], '{"decks":1}'::jsonb
  FROM op
  ON CONFLICT (bus_number) DO UPDATE SET bus_type = EXCLUDED.bus_type
  RETURNING id
)
INSERT INTO schedules (bus_id, route_id, departure_time, arrival_time, base_fare, rating, cancellation_policy)
SELECT bus.id, rt.id, NOW() + INTERVAL '8 hours', NOW() + INTERVAL '12 hours', 449, 4.1, 'Partial refund up to 6 hours'
FROM bus, rt
ON CONFLICT DO NOTHING;

WITH sch AS (
  SELECT s.id, s.base_fare
  FROM schedules s
  JOIN buses b ON b.id = s.bus_id
  WHERE b.bus_number = 'TS10HW2026'
  ORDER BY s.created_at DESC
  LIMIT 1
)
INSERT INTO seats (schedule_id, seat_number, deck, row_no, column_no, fare)
SELECT sch.id, 'S' || gs::text, 'lower', ((gs - 1) / 4) + 1, ((gs - 1) % 4) + 1, sch.base_fare
FROM sch, generate_series(1, 28) AS gs
ON CONFLICT (schedule_id, seat_number) DO NOTHING;

WITH sch AS (
  SELECT s.id, s.base_fare
  FROM schedules s
  JOIN buses b ON b.id = s.bus_id
  WHERE b.bus_number = 'TS11WH2026'
  ORDER BY s.created_at DESC
  LIMIT 1
)
INSERT INTO seats (schedule_id, seat_number, deck, row_no, column_no, fare)
SELECT sch.id, 'S' || gs::text, 'lower', ((gs - 1) / 4) + 1, ((gs - 1) % 4) + 1, sch.base_fare
FROM sch, generate_series(1, 24) AS gs
ON CONFLICT (schedule_id, seat_number) DO NOTHING;

WITH sch AS (
  SELECT s.id, s.departure_time, s.arrival_time
  FROM schedules s
  JOIN buses b ON b.id = s.bus_id
  WHERE b.bus_number = 'TS10HW2026'
  ORDER BY s.created_at DESC
  LIMIT 1
)
INSERT INTO boarding_points (schedule_id, point_type, stop_name, address, stop_time)
SELECT sch.id, x.point_type, x.stop_name, x.address,
  CASE
    WHEN x.point_type = 'boarding' THEN sch.departure_time + x.offset_minutes * INTERVAL '1 minute'
    ELSE sch.arrival_time + x.offset_minutes * INTERVAL '1 minute'
  END
FROM sch,
LATERAL (
  VALUES
    ('boarding'::varchar, 'MGBS', 'MGBS, Hyderabad', -30),
    ('boarding'::varchar, 'Uppal X Road', 'Uppal, Hyderabad', -10),
    ('dropping'::varchar, 'Hanamkonda Chowrasta', 'Hanamkonda, Warangal', -20),
    ('dropping'::varchar, 'Warangal Bus Station', 'Warangal', 0)
) AS x(point_type, stop_name, address, offset_minutes)
ON CONFLICT DO NOTHING;

WITH sch AS (
  SELECT s.id, s.departure_time, s.arrival_time
  FROM schedules s
  JOIN buses b ON b.id = s.bus_id
  WHERE b.bus_number = 'TS11WH2026'
  ORDER BY s.created_at DESC
  LIMIT 1
)
INSERT INTO boarding_points (schedule_id, point_type, stop_name, address, stop_time)
SELECT sch.id, x.point_type, x.stop_name, x.address,
  CASE
    WHEN x.point_type = 'boarding' THEN sch.departure_time + x.offset_minutes * INTERVAL '1 minute'
    ELSE sch.arrival_time + x.offset_minutes * INTERVAL '1 minute'
  END
FROM sch,
LATERAL (
  VALUES
    ('boarding'::varchar, 'Warangal Bus Station', 'Warangal', -20),
    ('boarding'::varchar, 'Hanamkonda Chowrasta', 'Hanamkonda, Warangal', -5),
    ('dropping'::varchar, 'Uppal X Road', 'Uppal, Hyderabad', -20),
    ('dropping'::varchar, 'MGBS', 'MGBS, Hyderabad', 0)
) AS x(point_type, stop_name, address, offset_minutes)
ON CONFLICT DO NOTHING;

INSERT INTO tracking_data (bus_id, latitude, longitude, speed, heading, eta)
SELECT b.id, 17.3850, 78.4867, 58, 70, NOW() + INTERVAL '2 hour'
FROM buses b
WHERE b.bus_number = 'TS10HW2026'
ON CONFLICT DO NOTHING;

INSERT INTO tracking_data (bus_id, latitude, longitude, speed, heading, eta)
SELECT b.id, 18.0047, 79.5748, 54, 250, NOW() + INTERVAL '2 hour'
FROM buses b
WHERE b.bus_number = 'TS11WH2026'
ON CONFLICT DO NOTHING;
