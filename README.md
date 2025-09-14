# Daily Work Report — Google Sign-In + Polished UI

## Supabase
- Enable **Google** provider (Auth → Providers) and add your Vercel URL to **Redirect URLs**.
- Run `supabase.sql` in SQL Editor.
- Sign in via `/login` (Google). Promote to admin:
```sql
update users_profile set role='admin' where id='AUTH_USER_UUID';
```

## Env (Vercel)
- `NEXT_PUBLIC_SUPABASE_URL`
- `NEXT_PUBLIC_SUPABASE_ANON_KEY`
- `SUPABASE_URL`
- `SUPABASE_ANON_KEY`

## Use
- `/login` → Continue with Google
- `/profile` → set Staff Name, Department (dropdown), Designation
- `/staff/submit` → form with validation (end > start)
- `/admin` → pick date → Export Excel

Departments & Status options are in `lib/constants.ts`.
