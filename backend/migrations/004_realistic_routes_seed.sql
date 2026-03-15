INSERT INTO routes (source_city, destination_city, distance_km)
VALUES
  ('Hyderabad', 'Vijayawada', 275),
  ('Hyderabad', 'Karimnagar', 165)
ON CONFLICT DO NOTHING;

INSERT INTO operators (name, rating)
VALUES
  ('TGSRTC', 4.4),
  ('Orange Intercity', 4.3),
  ('Metro Luxe', 4.2)
ON CONFLICT DO NOTHING;

WITH op AS (
  SELECT id FROM operators WHERE name = 'TGSRTC' LIMIT 1
)
INSERT INTO buses (operator_id, bus_number, bus_type, amenities, seat_layout)
SELECT op.id, x.bus_number, x.bus_type, x.amenities, x.layout::jsonb
FROM op,
LATERAL (
  VALUES
    ('TS09Z1234', 'Super Luxury', ARRAY['Live Tracking','Women Seats','Emergency SOS']::text[], '{"decks":1,"rows":10,"columns":4}'),
    ('TS09Z2345', 'Rajdhani AC', ARRAY['Live Tracking','Charging','Women Seats']::text[], '{"decks":1,"rows":10,"columns":4}')
) AS x(bus_number, bus_type, amenities, layout)
ON CONFLICT (bus_number) DO UPDATE SET bus_type = EXCLUDED.bus_type;

WITH op AS (
  SELECT id FROM operators WHERE name = 'Orange Intercity' LIMIT 1
)
INSERT INTO buses (operator_id, bus_number, bus_type, amenities, seat_layout)
SELECT op.id, x.bus_number, x.bus_type, x.amenities, x.layout::jsonb
FROM op,
LATERAL (
  VALUES
    ('TS08AA1088', 'AC Sleeper', ARRAY['Live Tracking','Blanket','Charging']::text[], '{"decks":2,"rows":10,"columns":4}'),
    ('TS07BB2201', 'AC Seater', ARRAY['Live Tracking','Wi-Fi','Women Seats']::text[], '{"decks":1,"rows":10,"columns":4}')
) AS x(bus_number, bus_type, amenities, layout)
ON CONFLICT (bus_number) DO UPDATE SET bus_type = EXCLUDED.bus_type;

WITH route_bus_map AS (
  SELECT r.id AS route_id, b.id AS bus_id, b.bus_number,
    CASE
      WHEN b.bus_number IN ('TS09Z1234','TS09Z2345') AND r.destination_city = 'Warangal' THEN 699
      WHEN b.bus_number = 'TS08AA1088' AND r.destination_city = 'Bengaluru' THEN 1099
      WHEN b.bus_number = 'TS07BB2201' AND r.destination_city = 'Vijayawada' THEN 649
      WHEN b.bus_number = 'TS10HW2026' THEN 499
      WHEN b.bus_number = 'TS11WH2026' THEN 449
      ELSE 799
    END AS fare
  FROM routes r
  JOIN buses b ON (
    (r.source_city = 'Hyderabad' AND r.destination_city = 'Warangal' AND b.bus_number IN ('TS09Z1234','TS10HW2026')) OR
    (r.source_city = 'Warangal' AND r.destination_city = 'Hyderabad' AND b.bus_number IN ('TS11WH2026','TS09Z2345')) OR
    (r.source_city = 'Hyderabad' AND r.destination_city = 'Bengaluru' AND b.bus_number = 'TS08AA1088') OR
    (r.source_city = 'Hyderabad' AND r.destination_city = 'Vijayawada' AND b.bus_number = 'TS07BB2201')
  )
)
INSERT INTO schedules (bus_id, route_id, departure_time, arrival_time, base_fare, rating, cancellation_policy)
SELECT
  rbm.bus_id,
  rbm.route_id,
  NOW() + (ROW_NUMBER() OVER (ORDER BY rbm.bus_id) * INTERVAL '2 hour'),
  NOW() + (ROW_NUMBER() OVER (ORDER BY rbm.bus_id) * INTERVAL '2 hour') + INTERVAL '5 hour',
  rbm.fare,
  4.3,
  'Free cancellation up to 8 hours before departure'
FROM route_bus_map rbm
ON CONFLICT DO NOTHING;

WITH schedule_pick AS (
  SELECT s.id AS schedule_id, s.base_fare, b.bus_number
  FROM schedules s
  JOIN buses b ON b.id = s.bus_id
  WHERE b.bus_number IN ('TS09Z1234','TS09Z2345','TS08AA1088','TS07BB2201')
)
INSERT INTO seats (schedule_id, seat_number, deck, row_no, column_no, fare)
SELECT sp.schedule_id, 'S' || gs::text, 'lower', ((gs - 1) / 4) + 1, ((gs - 1) % 4) + 1, sp.base_fare
FROM schedule_pick sp, generate_series(1, 32) AS gs
ON CONFLICT (schedule_id, seat_number) DO NOTHING;

INSERT INTO bus_stops (city, stop_name, latitude, longitude)
VALUES
  ('Hyderabad', 'MGBS', 17.3850000, 78.4867000),
  ('Hyderabad', 'Uppal X Road', 17.4015500, 78.4957500),
  ('Warangal', 'Hanamkonda Chowrasta', 17.9689000, 79.5941000),
  ('Warangal', 'Warangal Bus Station', 18.0047000, 79.5748000),
  ('Vijayawada', 'Benz Circle', 16.5062000, 80.6480000),
  ('Bengaluru', 'Majestic Circle', 12.9777000, 77.5728000)
ON CONFLICT DO NOTHING;
