-- FIXIFY DATABASE SEED (V9 - EARNINGS ENABLED)
-- Run this AFTER DATABASE_SCHEMA.sql.

-- 1. CATEGORIES
INSERT INTO categories (id, name, icon_name, color_hex, providers_count) VALUES
('elec', 'Electrician', 'electrical_services', '#FF6D00', 15),
('plumb', 'Plumbing', 'plumbing', '#1A73E8', 12),
('clean', 'Cleaning', 'cleaning_services', '#00C853', 20),
('repair', 'Appliance Repair', 'build', '#9C27B0', 10),
('paint', 'Painting', 'format_paint', '#E91E63', 8),
('ac', 'AC Service', 'ac_unit', '#00BCD4', 14),
('pest', 'Pest Control', 'bug_report', '#795548', 6),
('security', 'Security/CCTV', 'security', '#607D8B', 9)
ON CONFLICT (id) DO UPDATE SET name = EXCLUDED.name;

-- 2. DEMO PROFILES
INSERT INTO profiles (id, name, email, role, wallet_balance) VALUES
('00000000-0000-0000-0000-000000000001', 'Rahul Sharma', 'provider@fixify.com', 'provider', 1500.00),
('00000000-0000-0000-0000-000000000002', 'Sarah Jenkins', 'sarah@demo.com', 'provider', 2400.00),
('00000000-0000-0000-0000-000000000007', 'Demo Customer', 'user@fixify.com', 'customer', 5000.00)
ON CONFLICT (id) DO NOTHING;

-- 3. PROVIDER STATS
INSERT INTO providers (id, category_id, rating, review_count, distance_km, status, price_per_hour, experience_years, bio, image_initial, avatar_color_hex, completed_jobs) VALUES
('00000000-0000-0000-0000-000000000001', 'elec', 4.9, 124, 1.2, 'available', 499.00, 8, 'Expert in residential wiring.', 'RS', '#FF6D00', 45)
ON CONFLICT (id) DO NOTHING;

-- 4. DEMO JOBS (Mixed Status to test all Tabs)
INSERT INTO bookings (customer_id, provider_id, service_category, scheduled_at, status, total_amount, user_note) VALUES
-- Pending Jobs (Show in "Jobs" tab)
('00000000-0000-0000-0000-000000000007', '00000000-0000-0000-0000-000000000001', 'Electrical Repair', NOW() + INTERVAL '2 hours', 'pending', 649.00, 'Fan regulator needs replacement.'),
-- Completed Jobs (Show in "History" tab and calculate Earnings)
('00000000-0000-0000-0000-000000000007', '00000000-0000-0000-0000-000000000001', 'House Wiring', NOW() - INTERVAL '1 day', 'completed', 1200.00, 'Finished wiring for new kitchen.');
