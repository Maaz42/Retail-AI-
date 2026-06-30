create extension if not exists "pgcrypto";

create table public.businesses (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  phone_number text not null,
  forward_number text not null,
  business_hours jsonb not null default '{}'::jsonb,
  ai_voice_mode text not null default 'after_hours',
  vapi_assistant_id text,
  created_at timestamptz not null default now(),
  constraint businesses_ai_voice_mode_check
    check (ai_voice_mode in ('always', 'after_hours', 'off'))
);

create table public.conversations (
  id uuid primary key default gen_random_uuid(),
  business_id uuid not null references public.businesses(id) on delete cascade,
  channel text not null,
  customer_name text,
  customer_phone text,
  status text not null default 'open',
  summary text,
  created_at timestamptz not null default now(),
  constraint conversations_channel_check
    check (channel in ('voice', 'sms', 'chat')),
  constraint conversations_status_check
    check (status in ('open', 'needs_human', 'resolved'))
);

create table public.messages (
  id uuid primary key default gen_random_uuid(),
  conversation_id uuid not null references public.conversations(id) on delete cascade,
  role text not null,
  content text not null,
  created_at timestamptz not null default now(),
  constraint messages_role_check
    check (role in ('customer', 'ai', 'human_agent'))
);

create table public.calls (
  id uuid primary key default gen_random_uuid(),
  conversation_id uuid not null references public.conversations(id) on delete cascade,
  vapi_call_id text not null,
  recording_url text,
  full_transcript text,
  duration_seconds int,
  ended_reason text,
  created_at timestamptz not null default now()
);

create table public.appointments (
  id uuid primary key default gen_random_uuid(),
  business_id uuid not null references public.businesses(id) on delete cascade,
  conversation_id uuid references public.conversations(id) on delete set null,
  customer_name text not null,
  customer_phone text not null,
  requested_time timestamptz not null,
  reason text,
  status text not null default 'pending',
  created_at timestamptz not null default now(),
  constraint appointments_status_check
    check (status in ('pending', 'confirmed', 'cancelled'))
);

create index conversations_business_id_idx
  on public.conversations(business_id);

create index messages_conversation_id_idx
  on public.messages(conversation_id);

create index calls_conversation_id_idx
  on public.calls(conversation_id);

create index appointments_business_id_idx
  on public.appointments(business_id);

create index appointments_conversation_id_idx
  on public.appointments(conversation_id);
