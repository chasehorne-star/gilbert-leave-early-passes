create extension if not exists pgcrypto;
create table if not exists public.leave_pass_requests (
 id uuid primary key default gen_random_uuid(),
 teacher_email text not null,
 teacher_name text not null,
 leave_date date not null,
 note text,
 status text not null default 'pending' check(status in ('pending','approved','denied')),
 created_at timestamptz not null default now(),
 reviewed_at timestamptz,
 reviewed_by text
);
create unique index if not exists one_active_leave_pass_per_day on public.leave_pass_requests(leave_date) where status in ('pending','approved');
alter table public.leave_pass_requests enable row level security;
drop policy if exists "Teachers can view their own requests" on public.leave_pass_requests;
create policy "Teachers can view their own requests" on public.leave_pass_requests for select to authenticated using(lower(teacher_email)=lower(auth.jwt()->>'email'));
drop policy if exists "Administrators can view all requests" on public.leave_pass_requests;
create policy "Administrators can view all requests" on public.leave_pass_requests for select to authenticated using(lower(auth.jwt()->>'email') in ('bethanynichols@walkerschools.org','chasehorne@walkerschools.org'));
-- Inserts and decisions run only through the authenticated Edge Function using the service-role key.
-- Do not add public insert/update policies.