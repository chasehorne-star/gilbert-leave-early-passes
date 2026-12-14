# Gilbert Elementary Leave Early Passes

A staff sign-in app for leave early pass requests, one pending/approved request per date, a three-calendar-day advance rule, admin review, and email notifications.

## Included
- School-email magic-link sign-in through Supabase Auth.
- Teacher request form and personal request history.
- Admin approval queue for Bethany Nichols and Chase Horne.
- Database-enforced one-active-request-per-day rule. Pending holds a date; denial releases it.
- Three-day advance validation in the server function.
- Email notices to both administrators on submission and to the teacher after a decision.

## Setup required before staff can use it
This repository contains the app and backend source. It is not live until services are configured.

### 1. Create a Supabase project
Create a project at https://supabase.com. In Project Settings → API, copy the Project URL and anon/public key into `config.js`.
In Authentication → URL Configuration, add the final website URL to allowed redirect URLs. Enable email sign-in. The app restricts sign-in to @walkerschools.org addresses.

### 2. Create the database
Run the complete contents of `supabase/schema.sql` in the Supabase SQL Editor.

### 3. Deploy the Edge Function
Install the Supabase CLI, log in, link the project, then run:
```sh
supabase link --project-ref YOUR_PROJECT_ID
supabase functions deploy pass-notifications
```
Supabase provides SUPABASE_URL, SUPABASE_ANON_KEY, and SUPABASE_SERVICE_ROLE_KEY to Edge Functions.

### 4. Configure email delivery
Create a Resend account at https://resend.com and verify a sender domain/address. Set these Edge Function secrets in Supabase:
```sh
supabase secrets set RESEND_API_KEY=re_your_key
supabase secrets set EMAIL_FROM="Gilbert Elementary <passes@your-verified-domain.org>"
```
The sender must be verified. New requests email bethanynichols@walkerschools.org and chasehorne@walkerschools.org. Decisions email the teacher.

### 5. Publish
Enable GitHub Pages: Settings → Pages → Deploy from a branch → main → / (root). Add the GitHub Pages URL to Supabase Auth's allowed redirect URLs.

## Operating notes
- The three-day rule uses the America/New_York school date and calendar days.
- Pending or approved requests block a date for everyone. Denial frees it.
- Only the two configured administrators can approve or deny.
- The app does not know holidays, staff workdays, or early-release schedules; admins should check the school calendar.
- Keep service-role and Resend keys out of browser files and GitHub. Only the public anon key belongs in config.js.
- Test with a staff account and both admin accounts before sharing schoolwide.