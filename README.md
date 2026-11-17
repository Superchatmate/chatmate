# Chatmate

A TypeScript monorepo starter for a free-to-use social discovery and chat platform.

## Stack
- Next.js App Router + TypeScript
- Tailwind CSS
- Supabase Auth, PostgreSQL, Storage and Realtime
- pnpm workspaces

## Apps
- `apps/web`: public Chatmate experience
- `apps/admin`: separately deployed admin console
- `supabase/migrations`: database schema and security policies

## Prerequisites
- Node.js 20.9+
- pnpm 9+
- A Supabase project
- GitHub account

## Run locally
```bash
pnpm install
cp apps/web/.env.example apps/web/.env.local
cp apps/admin/.env.example apps/admin/.env.local
pnpm dev:web
```
The public app runs at http://localhost:3000. The admin app runs at http://localhost:3001 with `pnpm dev:admin`.

## Supabase setup
1. Create a Supabase project.
2. Open SQL Editor and run `supabase/migrations/0001_initial_schema.sql`.
3. Copy the Project URL and anon/publishable key into both app env files.
4. In Authentication settings, enable Email OTP or email/password. Username is collected during signup as verified-email account metadata; a database trigger creates the profile and default user role.
5. Configure email confirmation and redirect URLs for localhost and your production domains.

## First admin
Do not make a public sign-up path for admin roles. Register your own user through the public app, then use the Supabase SQL Editor as project owner to grant the first admin role:
```sql
insert into public.user_roles (user_id, role)
select id, 'super_admin'
from auth.users
where email = 'YOUR-VERIFIED-EMAIL'
on conflict (user_id) do update set role = 'super_admin';
```
Replace the email with your verified account email. Never expose the Supabase service-role key in either browser app.

## GitHub repository
Create a **private** repository named `chatmate`, then from this folder:
```bash
git init
git add .
git commit -m "chore: initialize Chatmate monorepo"
git branch -M main
git remote add origin https://github.com/YOUR-USERNAME/chatmate.git
git push -u origin main
```

## Current implementation scope
This is the first foundation release: branded public landing page, admin overview shell, shared Supabase browser client, schema for profiles/social graph/chat/groups/moderation, and initial RLS protections. It is not yet a production-ready messaging or matching service. Those workflows will be implemented incrementally with server-side authorization, transactional operations, moderation queues and tests.

## Security notes
- RLS is enabled on application tables.
- Admin/moderator access is checked through `user_roles`.
- Ordinary users cannot assign themselves roles.
- Private conversation messages are visible only to participants. Moderators should access content through reported-content workflows and audited privileged actions, not unrestricted browsing.
- The SQL schema is a starting point; review policies and add automated security tests before production.
