CREATE TABLE IF NOT EXISTS emergency_alerts (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES users(id),
  schedule_id UUID REFERENCES schedules(id),
  bus_id UUID REFERENCES buses(id),
  severity VARCHAR(20) DEFAULT 'high',
  message TEXT,
  latitude NUMERIC(10,7),
  longitude NUMERIC(10,7),
  status VARCHAR(20) DEFAULT 'open',
  created_at TIMESTAMP DEFAULT NOW(),
  resolved_at TIMESTAMP
);

CREATE TABLE IF NOT EXISTS seat_waitlist (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  schedule_id UUID REFERENCES schedules(id) ON DELETE CASCADE,
  user_id UUID REFERENCES users(id) ON DELETE CASCADE,
  requested_seat_count INT NOT NULL DEFAULT 1,
  distance_km NUMERIC(8,2) DEFAULT 0,
  is_free_travel BOOLEAN DEFAULT FALSE,
  status VARCHAR(20) NOT NULL DEFAULT 'waiting',
  notified_at TIMESTAMP,
  expires_at TIMESTAMP,
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_emergency_alerts_status_created
  ON emergency_alerts (status, created_at DESC);

CREATE INDEX IF NOT EXISTS idx_emergency_alerts_bus_created
  ON emergency_alerts (bus_id, created_at DESC);

CREATE INDEX IF NOT EXISTS idx_seat_waitlist_schedule_status
  ON seat_waitlist (schedule_id, status, created_at);

CREATE INDEX IF NOT EXISTS idx_seat_waitlist_user_schedule
  ON seat_waitlist (user_id, schedule_id);
