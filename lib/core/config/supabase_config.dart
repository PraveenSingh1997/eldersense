/// Replace with your Supabase project credentials.
/// Dashboard → Project Settings → API
class SupabaseConfig {
  static const String url = 'YOUR_SUPABASE_URL';
  static const String anonKey = 'YOUR_SUPABASE_ANON_KEY';
}

// ── Required SQL (run once in Supabase SQL editor) ────────────────────────────
//
// create table alerts (
//   id text primary key,
//   user_id text not null,
//   type text not null,
//   status text not null,
//   latitude double precision,
//   longitude double precision,
//   note text,
//   acknowledged_by text,
//   created_at timestamptz not null default now(),
//   cancelled_at timestamptz,
//   server_created_at timestamptz default now()
// );
// alter table alerts enable row level security;
// create policy "public read/write" on alerts for all using (true) with check (true);
//
// create table activity_logs (
//   id text primary key,
//   user_id text not null,
//   kind text not null,
//   recorded_at timestamptz not null,
//   metadata jsonb
// );
// alter table activity_logs enable row level security;
// create policy "public read/write" on activity_logs for all using (true) with check (true);
//
// create table users (
//   id text primary key,
//   name text,
//   phone text,
//   photo_url text,
//   family_contact_ids text[] default '{}'
// );
// alter table users enable row level security;
// create policy "public read/write" on users for all using (true) with check (true);
//
// create table user_devices (
//   user_id text not null,
//   token text not null,
//   platform text,
//   updated_at timestamptz default now(),
//   primary key (user_id, token)
// );
// alter table user_devices enable row level security;
// create policy "public read/write" on user_devices for all using (true) with check (true);
//
// create table invites (
//   code text primary key,
//   senior_id text not null,
//   created_at timestamptz default now(),
//   expires_at timestamptz not null,
//   accepted boolean default false,
//   accepted_by text
// );
// alter table invites enable row level security;
// create policy "public read/write" on invites for all using (true) with check (true);
//
// create table guard_links (
//   guard_id text primary key,
//   senior_id text not null,
//   linked_at timestamptz default now()
// );
// alter table guard_links enable row level security;
// create policy "public read/write" on guard_links for all using (true) with check (true);
//
// -- Enable realtime for alerts (required for guard stream)
// alter publication supabase_realtime add table alerts;
