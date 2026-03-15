ALTER TABLE seats
  ADD COLUMN IF NOT EXISTS seat_type VARCHAR(30) DEFAULT 'seater',
  ADD COLUMN IF NOT EXISTS status VARCHAR(30) DEFAULT 'available',
  ADD COLUMN IF NOT EXISTS is_female_reserved BOOLEAN DEFAULT FALSE,
  ADD COLUMN IF NOT EXISTS locked_until TIMESTAMP,
  ADD COLUMN IF NOT EXISTS locked_by_user UUID REFERENCES users(id);

UPDATE seats
SET status = CASE
  WHEN is_booked = TRUE THEN 'booked'
  ELSE COALESCE(status, 'available')
END;

CREATE INDEX IF NOT EXISTS idx_seats_schedule_status ON seats (schedule_id, status);
CREATE INDEX IF NOT EXISTS idx_seats_schedule_lock ON seats (schedule_id, locked_until);