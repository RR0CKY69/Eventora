-- Eventora demo data.
-- All demo accounts use the password:  password123
-- Apply with:  psql $env:DATABASE_URL -f db/seed.sql
-- Safe to re-run: every insert is idempotent.

BEGIN;

INSERT INTO clubs (id, name, description) VALUES
  ('aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa', 'ACM Student Chapter',
   'Computer science society: hackathons, tech talks and workshops.'),
  ('bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb', 'Photography Club',
   'Photo walks, exhibitions and editing sessions on campus.'),
  ('cccccccc-cccc-4ccc-8ccc-cccccccccccc', 'Robotics Society',
   'Build robots, compete and learn embedded systems together.')
ON CONFLICT (id) DO NOTHING;

INSERT INTO users (id, name, email, password_hash, role, club_id) VALUES
  ('11111111-1111-4111-8111-111111111111', 'Ava Admin', 'admin@campus.edu',
   crypt('password123', gen_salt('bf')), 'admin', NULL),
  ('22222222-2222-4222-8222-222222222222', 'Omar Organizer', 'organizer@campus.edu',
   crypt('password123', gen_salt('bf')), 'organizer', 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa'),
  ('33333333-3333-4333-8333-333333333333', 'Sam Student', 'student@campus.edu',
   crypt('password123', gen_salt('bf')), 'student', NULL)
ON CONFLICT (id) DO NOTHING;

INSERT INTO events
  (id, club_id, created_by, title, description, category, location,
   starts_at, ends_at, capacity)
VALUES
  ('10000000-0000-4000-8000-000000000001',
   'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa', '22222222-2222-4222-8222-222222222222',
   'Intro to Flutter Workshop',
   'Build your first cross-platform app with Flutter and Dart. Bring a laptop.',
   'tech', 'Engineering Hall 204',
   now() + interval '3 days', now() + interval '3 days 2 hours', 40),
  ('10000000-0000-4000-8000-000000000002',
   'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb', '11111111-1111-4111-8111-111111111111',
   'Golden Hour Photo Walk',
   'Campus photo walk at sunset. All cameras (and phones) welcome.',
   'social', 'Main Quad',
   now() + interval '5 days', now() + interval '5 days 90 minutes', NULL),
  ('10000000-0000-4000-8000-000000000003',
   'cccccccc-cccc-4ccc-8ccc-cccccccccccc', '11111111-1111-4111-8111-111111111111',
   'Robotics Mini Hackathon',
   'One day to build a line-following robot. Teams of up to four.',
   'tech', 'Innovation Lab B',
   now() + interval '10 days', now() + interval '10 days 8 hours', 20),
  ('10000000-0000-4000-8000-000000000004',
   'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa', '22222222-2222-4222-8222-222222222222',
   'Career Talk: Internships in Tech',
   'Alumni share how they landed internships and what they look for.',
   'career', 'Auditorium A',
   now() + interval '14 days', now() + interval '14 days 2 hours', 100)
ON CONFLICT (id) DO NOTHING;

-- Sam Student already has a ticket for the Flutter workshop.
-- The QR token is fixed so the check-in flow can be tested immediately.
INSERT INTO rsvps (id, event_id, user_id, status, qr_token) VALUES
  ('20000000-0000-4000-8000-000000000001',
   '10000000-0000-4000-8000-000000000001',
   '33333333-3333-4333-8333-333333333333',
   'going', 'deadbeef-dead-4ead-8ead-deadbeef0001')
ON CONFLICT (event_id, user_id) DO NOTHING;

COMMIT;
