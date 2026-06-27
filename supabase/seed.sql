-- Demo data for the optional Supabase reference schema.
-- Replace UUIDs with real auth.users IDs before running in a live project.

insert into public.profiles (
  id,
  name,
  creator_niche,
  language,
  youtube_channel_link,
  credits_balance,
  trust_score,
  is_admin,
  suspicious
) values
  ('00000000-0000-0000-0000-000000000001', 'Maya Rivers', 'Creator Education', 'English', 'https://youtube.com/@mayarivers', 14, 92, true, false),
  ('00000000-0000-0000-0000-000000000002', 'Arjun Frames', 'Filmmaking', 'English', 'https://youtube.com/@arjunframes', 7, 84, false, false),
  ('00000000-0000-0000-0000-000000000003', 'Nila Eats', 'Food', 'Tamil', 'https://youtube.com/@nilaeats', 21, 76, false, true);

insert into public.videos (
  owner_id,
  video_url,
  video_id,
  title,
  niche,
  language,
  description,
  status,
  required_feedback,
  declared_duration_seconds,
  in_app_engagements,
  reports_count,
  boost_credits
) values
  ('00000000-0000-0000-0000-000000000002', 'https://www.youtube.com/watch?v=dQw4w9WgXcQ', 'dQw4w9WgXcQ', 'Three cuts that make tutorial intros feel faster', 'Filmmaking', 'English', 'Looking for notes on the opening hook and pacing.', 'active', true, 76, 18, 0, 3),
  ('00000000-0000-0000-0000-000000000003', 'https://youtube.com/shorts/aqz-KE-bpKQ', 'aqz-KE-bpKQ', 'Street food plating in 20 seconds', 'Food', 'Tamil', 'Does the title match the payoff?', 'active', false, 25, 31, 2, 0);
