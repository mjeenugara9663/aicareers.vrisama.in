-- Quick questions come in sets of ten ("form"). A person who takes the test again gets a set they have not seen.
-- Keep the same mix of topics in each set, and keep near-copies of a question in different sets.
alter table public.interview_options add column form smallint not null default 1 check (form > 0);
