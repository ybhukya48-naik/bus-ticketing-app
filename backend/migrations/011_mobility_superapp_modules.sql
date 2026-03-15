CREATE TABLE IF NOT EXISTS parcel_bookings (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  parcel_id VARCHAR(80) UNIQUE NOT NULL,
  user_id UUID REFERENCES users(id),
  sender_name VARCHAR(150) NOT NULL,
  receiver_name VARCHAR(150) NOT NULL,
  pickup_location VARCHAR(180) NOT NULL,
  destination_location VARCHAR(180) NOT NULL,
  weight_kg NUMERIC(10,2) NOT NULL,
  price NUMERIC(10,2) NOT NULL,
  bus_route VARCHAR(220),
  tracking_status VARCHAR(40) NOT NULL DEFAULT 'booked',
  status_history JSONB NOT NULL DEFAULT '[]'::jsonb,
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_parcel_bookings_user_id ON parcel_bookings(user_id);
CREATE INDEX IF NOT EXISTS idx_parcel_bookings_parcel_id ON parcel_bookings(parcel_id);

CREATE TABLE IF NOT EXISTS offers (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  title VARCHAR(180) NOT NULL,
  description TEXT,
  cta_label VARCHAR(60) DEFAULT 'Explore',
  start_color VARCHAR(20) NOT NULL,
  end_color VARCHAR(20) NOT NULL,
  is_active BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS advertisements (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  business_name VARCHAR(180) NOT NULL,
  business_type VARCHAR(100) NOT NULL,
  location VARCHAR(180),
  ad_image TEXT,
  ad_description TEXT,
  monthly_plan VARCHAR(80),
  is_active BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS travel_partners (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  partner_type VARCHAR(50) NOT NULL,
  name VARCHAR(180) NOT NULL,
  location VARCHAR(180),
  description TEXT,
  contact_phone VARCHAR(30),
  commission_rate NUMERIC(5,2) DEFAULT 0,
  is_active BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMP DEFAULT NOW()
);

INSERT INTO offers (title, description, cta_label, start_color, end_color)
SELECT data.title, data.description, data.cta_label, data.start_color, data.end_color
FROM (
  VALUES
    ('Weekend Travel Discount', 'Save up to 20% on selected routes every Friday to Sunday.', 'Book Now', '#4A90E2', '#56CCF2'),
    ('Festival Cashback', 'Get INR 100 wallet cashback on return journey tickets.', 'Claim Offer', '#F2994A', '#F2C94C'),
    ('Early Booking Rewards', 'Unlock premium rewards for bookings made 5+ days in advance.', 'Explore', '#6C5CE7', '#A29BFE')
) AS data(title, description, cta_label, start_color, end_color)
WHERE NOT EXISTS (
  SELECT 1 FROM offers o WHERE lower(o.title) = lower(data.title)
);

INSERT INTO advertisements (business_name, business_type, location, ad_image, ad_description, monthly_plan)
SELECT data.business_name, data.business_type, data.location, data.ad_image, data.ad_description, data.monthly_plan
FROM (
  VALUES
    ('Highway Restaurant', 'Restaurant', 'Warangal', 'https://images.unsplash.com/photo-1555396273-367ea4eb4db5?w=900', 'Fresh meals and family combos near major Transitra boarding points.', 'Gold'),
    ('City Budget Hotels', 'Hotel', 'Hyderabad', 'https://images.unsplash.com/photo-1566073771259-6a8506099945?w=900', 'Affordable stay packages for overnight passengers.', 'Silver'),
    ('QuickRide Taxi', 'Taxi', 'Karimnagar', 'https://images.unsplash.com/photo-1549317661-bd32c8ce0db2?w=900', 'Airport and bus stand last-mile transfers with fixed pricing.', 'Gold')
) AS data(business_name, business_type, location, ad_image, ad_description, monthly_plan)
WHERE NOT EXISTS (
  SELECT 1 FROM advertisements a WHERE lower(a.business_name) = lower(data.business_name)
);

INSERT INTO travel_partners (partner_type, name, location, description, contact_phone, commission_rate)
SELECT data.partner_type, data.name, data.location, data.description, data.contact_phone, data.commission_rate
FROM (
  VALUES
    ('Hotel', 'Metro Grand Inn', 'Hyderabad', 'Smart-stay partner with instant check-in for Transitra users.', '+91-9000001111', 7.50),
    ('Restaurant', 'Spice Junction', 'Warangal', 'Partner meal packs available near central bus station.', '+91-9000002222', 5.00),
    ('Taxi', 'TS City Cabs', 'Nizamabad', 'Reliable last-mile taxi rides for arriving passengers.', '+91-9000003333', 8.00)
) AS data(partner_type, name, location, description, contact_phone, commission_rate)
WHERE NOT EXISTS (
  SELECT 1 FROM travel_partners p WHERE lower(p.name) = lower(data.name)
);
