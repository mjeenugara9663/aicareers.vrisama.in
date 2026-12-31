-- Admins start interviews without paying and without the daily limit. Add one by hand:
--   insert into public.interview_admins values ('<auth user id>');
--   insert into public.interview_wallets(user_id, kind, credits) values ('<id>','interview',1), ('<id>','switch',1)
--     on conflict (user_id, kind) do update set credits = greatest(public.interview_wallets.credits, 1);
create table public.interview_admins (user_id uuid primary key references auth.users(id) on delete cascade);
alter table public.interview_admins enable row level security;
revoke all on public.interview_admins from public, anon, authenticated;
grant select on public.interview_admins to service_role;

create or replace function public.interview_spend(p_user uuid, p_kind text) returns jsonb
language plpgsql security definer set search_path = '' as $$
declare left_now int; new_id bigint;
begin
  if exists (select 1 from public.interview_admins where user_id = p_user) then
    return jsonb_build_object('ok', true, 'id', null, 'left', 1);
  end if;
  if (select count(*) from public.interview_spends where user_id = p_user and refunded and at > now() - interval '1 day') >= 10 then
    return jsonb_build_object('ok', false, 'reason', 'too_many');
  end if;
  update public.interview_wallets set credits = credits - 1 where user_id = p_user and kind = p_kind and credits > 0 returning credits into left_now;
  if left_now is null then return jsonb_build_object('ok', false, 'reason', 'no_credits'); end if;
  insert into public.interview_spends(user_id, kind) values (p_user, p_kind) returning id into new_id;
  return jsonb_build_object('ok', true, 'id', new_id, 'left', left_now);
end $$;
