-- The full career test: quick questions with options, a short profile, and results by topic.
-- The questions and answers themselves are kept only in the database, because this repository is public.
create table public.interview_options (
  id text primary key,
  category text not null,
  band text not null check (band in ('junior','senior')),
  topic text not null,
  question text not null,
  options jsonb not null check (jsonb_array_length(options) = 4), -- the first one is right; the app shuffles them
  why text not null
);
alter table public.interview_options enable row level security;
revoke all on public.interview_options from public, anon, authenticated;
grant select, insert, update, delete on public.interview_options to service_role;

alter table public.interview_questions add column topic text;
alter table public.interview_questions drop constraint interview_questions_level_check;
alter table public.interview_questions add constraint interview_questions_level_check check (level in ('core','senior','manager','shared'));

alter table public.interview_sessions add column profile jsonb not null default '{}', add column quiz jsonb not null default '[]', add column quiz_done boolean not null default true;

update public.interview_questions set topic = case id when 'cloud-1' then 'IaaS' when 'cloud-2' then 'IaaS' when 'cloud-4' then 'DevOps' when 'cloud-5' then 'DevOps' when 'cloud-s1' then 'IaaS' when 'cloud-s2' then 'IaaS' end where category='cloud';
insert into public.interview_questions (id,category,level,question,topic) values
('cloud-aks','cloud','senior','How would you design and upgrade an AKS cluster for a critical application?','AKS'),
('cloud-sec','cloud','senior','How would you secure a cloud environment used by many teams?','Security'),
('cloud-m1','cloud','manager','Two of your projects need the same engineer this week. How do you decide, and who do you tell?',null),
('cloud-m2','cloud','manager','Your cloud budget is thirty percent over plan. What would you do in the first week?',null),
('any-achieve','any','shared','Tell me about one achievement you are proud of. What was your part, and what changed because of it?',null),
('any-improve','any','shared','If you were interviewing yourself for your dream job today, what one area would you want to improve first, and why?',null);
