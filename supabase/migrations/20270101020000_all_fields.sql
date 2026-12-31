-- Fields with enough quick questions for the full test. The questions are kept only in the database.
create view public.interview_full with (security_invoker=on) as
  select category from public.interview_options group by category
  having count(*) filter (where band='junior') >= 10 and count(*) filter (where band='senior') >= 10;
revoke all on public.interview_full from public, anon, authenticated;
grant select on public.interview_full to service_role;
