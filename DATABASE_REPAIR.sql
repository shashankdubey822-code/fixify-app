-- FIXIFY DATABASE REPAIR & RLS FIX
-- Run this in your Supabase SQL Editor.

-- 1. FIX RLS (The "Demo" Fix)
-- Why: Your dashboard was blank because Supabase security blocks fake IDs by default.
-- This code tells Supabase: "Allow anyone to READ bookings for the demo."
DROP POLICY IF EXISTS "Users can see own bookings." ON bookings;
CREATE POLICY "Public read for demo bookings." ON bookings FOR SELECT USING (true);

-- 2. ENSURE DEMO DATA IS SYNCED
-- This ensures the IDs in Supabase match the "provider@fixify.com" login in the app.
INSERT INTO profiles (id, name, email, role, wallet_balance) VALUES
('00000000-0000-0000-0000-000000000001', 'Rahul Sharma', 'provider@fixify.com', 'provider', 1500.00),
('00000000-0000-0000-0000-000000000007', 'Demo Customer', 'user@fixify.com', 'customer', 5000.00)
ON CONFLICT (id) DO UPDATE SET email = EXCLUDED.email;

INSERT INTO providers (id, category_id, rating, review_count, distance_km, status, price_per_hour, experience_years, bio, image_initial, avatar_color_hex, completed_jobs) VALUES
('00000000-0000-0000-0000-000000000001', 'elec', 4.9, 124, 1.2, 'available', 499.00, 8, 'Expert in residential wiring.', 'RS', '#FF6D00', 45)
ON CONFLICT (id) DO NOTHING;

-- 3. INSERT JOBS (Pending & Completed)
-- These will show up in "Jobs" and "History" tabs.
INSERT INTO bookings (customer_id, provider_id, service_category, scheduled_at, status, total_amount, user_note) VALUES
('00000000-0000-0000-0000-000000000007', '00000000-0000-0000-0000-000000000001', 'Electrical Repair', NOW() + INTERVAL '2 hours', 'pending', 649.00, 'Fan regulator needs replacement.'),
('00000000-0000-0000-0000-000000000007', '00000000-0000-0000-0000-000000000001', 'House Wiring', NOW() - INTERVAL '1 day', 'completed', 1200.00, 'Finished wiring for new kitchen.');
