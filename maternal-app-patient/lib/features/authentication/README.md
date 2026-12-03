# Authentication Feature

This feature handles user authentication, session management, and profile creation using Supabase.

## Supabase Setup Instructions

Before running the application, you must configure Supabase:

1. Go to your Supabase Dashboard -> **Authentication** -> **Providers**.
2. Enable **Email** provider.
3. Configure your SMTP settings or use the default test limits for development.

## SQL Migrations

You must create a `profiles` table in Supabase to store patient and doctor profiles. Run the following SQL query in the Supabase SQL Editor:

```sql
-- Create a table for public profiles
create table profiles (
  id text not null primary key, -- This will store the Firebase Auth UID
  role text not null check (role in ('patient', 'doctor')),
  full_name text,
  phone_number text unique,
  avatar_path text,
  created_at timestamp with time zone default timezone('utc'::text, now()) not null,
  
  -- Patient specific fields
  date_of_birth date,
  weight_kg numeric,
  consulting_doctor_id text,
  
  -- Doctor specific fields
  license_id text,
  specialization text
);

-- Set up Row Level Security (RLS)
-- NOTE: Since we are using Firebase Auth, Supabase RLS cannot easily map to the user.
-- For this setup, we will disable RLS on the profiles table so the frontend can read/write directly.
-- In production, you should use a custom JWT or a backend to enforce security.
alter table profiles disable row level security;

-- Create a table for the Doctor Whitelist
create table doctors_whitelist (
  id uuid default uuid_generate_v4() primary key,
  license_id text not null,
  phone_number text not null,
  is_claimed boolean default false not null,
  created_at timestamp with time zone default timezone('utc'::text, now()) not null
);

-- Note: Ensure phone number includes country code like +91
-- Seed some demo data:
-- insert into doctors_whitelist (license_id, phone_number) values ('DOC123', '+919876543210');
```
