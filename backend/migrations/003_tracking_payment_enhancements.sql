CREATE TABLE IF NOT EXISTS bus_stops (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  city VARCHAR(120) NOT NULL,
  stop_name VARCHAR(150) NOT NULL,
  latitude NUMERIC(10,7),
  longitude NUMERIC(10,7),
  created_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS route_stops (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  route_id UUID REFERENCES routes(id) ON DELETE CASCADE,
  bus_stop_id UUID REFERENCES bus_stops(id) ON DELETE CASCADE,
  stop_order INT NOT NULL,
  distance_from_source_km NUMERIC(8,2) DEFAULT 0,
  UNIQUE(route_id, bus_stop_id)
);

ALTER TABLE tracking_data
  ADD COLUMN IF NOT EXISTS event_timestamp TIMESTAMP DEFAULT NOW(),
  ADD COLUMN IF NOT EXISTS data_source VARCHAR(40) DEFAULT 'simulator',
  ADD COLUMN IF NOT EXISTS bus_number VARCHAR(40);

ALTER TABLE bookings
  ADD COLUMN IF NOT EXISTS base_fare NUMERIC(10,2) DEFAULT 0,
  ADD COLUMN IF NOT EXISTS platform_fee NUMERIC(10,2) DEFAULT 0,
  ADD COLUMN IF NOT EXISTS commission_amount NUMERIC(10,2) DEFAULT 0,
  ADD COLUMN IF NOT EXISTS gst_amount NUMERIC(10,2) DEFAULT 0,
  ADD COLUMN IF NOT EXISTS tac_amount NUMERIC(10,2) DEFAULT 0,
  ADD COLUMN IF NOT EXISTS discount_amount NUMERIC(10,2) DEFAULT 0,
  ADD COLUMN IF NOT EXISTS operator_payout NUMERIC(10,2) DEFAULT 0,
  ADD COLUMN IF NOT EXISTS ticket_qr_data TEXT,
  ADD COLUMN IF NOT EXISTS ticket_url TEXT;

ALTER TABLE payments
  ADD COLUMN IF NOT EXISTS provider_order_id VARCHAR(120),
  ADD COLUMN IF NOT EXISTS amount NUMERIC(10,2) DEFAULT 0,
  ADD COLUMN IF NOT EXISTS currency VARCHAR(10) DEFAULT 'INR',
  ADD COLUMN IF NOT EXISTS raw_payload JSONB;

CREATE INDEX IF NOT EXISTS idx_tracking_data_bus_updated_at ON tracking_data (bus_id, updated_at DESC);
CREATE INDEX IF NOT EXISTS idx_route_stops_route_order ON route_stops (route_id, stop_order);
