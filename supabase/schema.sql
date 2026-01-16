-- Enable UUID extension
create extension if not exists "uuid-ossp";

-- ROLES
create type app_role as enum ('admin', 'org_admin', 'user');

-- PROFILES
create table profiles (
  id uuid references auth.users on delete cascade not null primary key,
  email text,
  full_name text,
  role app_role default 'user',
  created_at timestamp with time zone default timezone('utc'::text, now()) not null
);

-- ORGANIZATIONS
create table organizations (
  id uuid default uuid_generate_v4() primary key,
  created_at timestamp with time zone default timezone('utc'::text, now()) not null,
  name text not null,
  owner_id uuid references profiles(id) not null,
  logo_url text,
  website text,
  is_verified boolean default false
);

-- CERTIFICATE TEMPLATES
create table certificate_templates (
  id uuid default uuid_generate_v4() primary key,
  created_at timestamp with time zone default timezone('utc'::text, now()) not null,
  org_id uuid references organizations(id) not null,
  title text not null,
  description text,
  html_template text, -- We can store a simple HTML structure or JSON for the canvas
  badge_logo_url text
);

-- CERTIFICATES
create table certificates (
  id uuid default uuid_generate_v4() primary key,
  created_at timestamp with time zone default timezone('utc'::text, now()) not null,
  template_id uuid references certificate_templates(id) not null,
  recipient_name text not null,
  recipient_email text not null,
  issue_date date default CURRENT_DATE,
  user_id uuid references profiles(id) -- Optional link if user claims it
);

-- RLS POLICIES

-- Profiles
alter table profiles enable row level security;
create policy "Public profiles are viewable by everyone." on profiles for select using (true);
create policy "Users can insert their own profile." on profiles for insert with check (auth.uid() = id);
create policy "Users can update own profile." on profiles for update using (auth.uid() = id);

-- Organizations
alter table organizations enable row level security;
create policy "Organizations are viewable by everyone" on organizations for select using (true);
create policy "Users can create organizations" on organizations for insert with check (auth.uid() = owner_id);
create policy "Owners can update organization" on organizations for update using (auth.uid() = owner_id);

-- Templates
alter table certificate_templates enable row level security;
create policy "Templates viewable by everyone" on certificate_templates for select using (true);
create policy "Org owners can insert templates" on certificate_templates for insert with check (
  exists (select 1 from organizations where id = org_id and owner_id = auth.uid())
);
create policy "Org owners can update templates" on certificate_templates for update using (
  exists (select 1 from organizations where id = org_id and owner_id = auth.uid())
);

-- Certificates
alter table certificates enable row level security;
create policy "Certificates viewable by everyone (Public Verify)" on certificates for select using (true);
create policy "Org owners can issue certificates" on certificates for insert with check (
  exists (
    select 1 from certificate_templates t
    join organizations o on t.org_id = o.id
    where t.id = template_id and o.owner_id = auth.uid()
  )
);

-- FUNCTIONS
-- Handle new user signup -> trigger to create profile?
-- For now we can handle profile creation in frontend or a simple trigger.
create function public.handle_new_user() 
returns trigger as $$
begin
  insert into public.profiles (id, email)
  values (new.id, new.email);
  return new;
end;
$$ language plpgsql security definer;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute procedure public.handle_new_user();

-- STORAGE SETUP (Run this in Supabase SQL Editor if bucket is missing)
insert into storage.buckets (id, name, public)
values ('organization-logos', 'organization-logos', true)
on conflict (id) do nothing;

-- Storage Policies
create policy "Logos are publicly accessible"
  on storage.objects for select
  using ( bucket_id = 'organization-logos' );

create policy "Authenticated users can upload logos"
  on storage.objects for insert
  with check ( bucket_id = 'organization-logos' and auth.role() = 'authenticated' );

create policy "Users can update their own logos" 
  on storage.objects for update
  using ( bucket_id = 'organization-logos' and auth.role() = 'authenticated' );
