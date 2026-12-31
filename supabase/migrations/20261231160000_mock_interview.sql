-- Mock interview site: paid credits and short-lived interview sessions.
-- Two kinds of credit: 'interview' (interview with scores) and 'switch' (career test: interview plus full report,
-- for people changing field or moving up in their own field).
-- Only the edge function (service role) can touch these tables.
create table public.interview_wallets (
  user_id uuid not null references auth.users(id) on delete cascade,
  kind text not null check (kind in ('interview','switch')),
  credits int not null default 0 check (credits >= 0),
  created_at timestamptz not null default now(),
  primary key (user_id, kind)
);
create table public.interview_orders (
  id text primary key,                 -- Razorpay order id
  user_id uuid not null,
  kind text not null check (kind in ('interview','switch')),
  amount_paise int not null check (amount_paise >= 100),
  payment_id text unique,
  paid_at timestamptz,
  created_at timestamptz not null default now()
);
create index interview_orders_user_idx on public.interview_orders (user_id, created_at);
create table public.interview_spends (
  id bigint generated always as identity primary key,
  user_id uuid not null,
  kind text not null,
  refunded boolean not null default false,
  at timestamptz not null default now(),
  foreign key (user_id, kind) references public.interview_wallets(user_id, kind) on delete cascade
);
create index interview_spends_user_idx on public.interview_spends (user_id, at);
create table public.interview_sessions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  created_at timestamptz not null default now(),
  kind text not null check (kind in ('interview','switch')),
  category text,
  resume text not null default '',
  goal text not null default '',
  path text check (path in ('switch','grow')),
  current_level text,
  target_level text,
  jd text not null default '',
  language text not null check (language in ('en','kn','hi')),
  focus text not null check (focus in ('mixed','technical','behavioral')),
  total int not null,
  answered int not null default 0,
  question text not null,
  history jsonb not null default '[]',
  last_result jsonb,
  calls int not null default 0,
  busy_until timestamptz not null default now(),
  done boolean not null default false
);
create index interview_sessions_created_idx on public.interview_sessions (created_at);
-- Finished results, kept in the person's account until they delete them.
create table public.interview_reports (
  id uuid primary key,                 -- same id as the interview session
  user_id uuid not null references auth.users(id) on delete cascade,
  kind text not null check (kind in ('interview','switch')),
  category text,
  language text not null,
  data jsonb not null,
  created_at timestamptz not null default now()
);
create index interview_reports_user_idx on public.interview_reports (user_id, created_at);

alter table public.interview_wallets enable row level security;
alter table public.interview_orders enable row level security;
alter table public.interview_spends enable row level security;
alter table public.interview_sessions enable row level security;
alter table public.interview_reports enable row level security;
revoke all on public.interview_wallets, public.interview_orders, public.interview_spends, public.interview_sessions, public.interview_reports from public, anon, authenticated;
grant select, insert, update, delete on public.interview_wallets, public.interview_orders, public.interview_spends, public.interview_sessions, public.interview_reports to service_role;

-- Takes one credit. Ten failed-and-refunded starts in a day pauses the wallet, so a broken AI cannot be hammered.
create function public.interview_spend(p_user uuid, p_kind text) returns jsonb
language plpgsql security definer set search_path = '' as $$
declare left_now int; new_id bigint;
begin
  if (select count(*) from public.interview_spends where user_id = p_user and refunded and at > now() - interval '1 day') >= 10 then
    return jsonb_build_object('ok', false, 'reason', 'too_many');
  end if;
  update public.interview_wallets set credits = credits - 1 where user_id = p_user and kind = p_kind and credits > 0 returning credits into left_now;
  if left_now is null then return jsonb_build_object('ok', false, 'reason', 'no_credits'); end if;
  insert into public.interview_spends(user_id, kind) values (p_user, p_kind) returning id into new_id;
  return jsonb_build_object('ok', true, 'id', new_id, 'left', left_now);
end $$;

-- Gives a credit back, once.
create function public.interview_refund(p_id bigint) returns void
language sql security definer set search_path = '' as $$
  with r as (update public.interview_spends set refunded = true where id = p_id and not refunded returning user_id, kind)
  update public.interview_wallets w set credits = w.credits + 1 from r where w.user_id = r.user_id and w.kind = r.kind;
$$;

-- Adds the credit of a paid order, once.
create function public.interview_pay(p_order text, p_payment text) returns void
language plpgsql security definer set search_path = '' as $$
declare o record;
begin
  update public.interview_orders set payment_id = p_payment, paid_at = now()
    where id = p_order and paid_at is null returning user_id, kind into o;
  if not found then return; end if;
  insert into public.interview_wallets(user_id, kind, credits) values (o.user_id, o.kind, 1)
    on conflict (user_id, kind) do update set credits = public.interview_wallets.credits + 1;
end $$;

revoke all on function public.interview_spend(uuid,text), public.interview_refund(bigint), public.interview_pay(text,text) from public, anon, authenticated;
grant execute on function public.interview_spend(uuid,text), public.interview_refund(bigint), public.interview_pay(text,text) to service_role;

-- Resumes and answers left behind by unfinished interviews go after 24 hours.
do $$ begin
  if exists (select 1 from pg_extension where extname = 'pg_cron') then
    perform cron.schedule('interview-cleanup', '17 * * * *', $c$delete from public.interview_sessions where created_at < now() - interval '24 hours'$c$);
  end if;
end $$;
