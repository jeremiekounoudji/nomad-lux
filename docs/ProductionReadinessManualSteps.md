# Production Readiness: Manual Steps

Things that need you (accounts, secrets, dashboards). Do them in order. Project ref: `hdeklulcgzuhbdusasky`.

## 0. What was already changed on the live Supabase project
Applied through MCP (migrations `security_01` to `security_04`, visible under Database, Migrations):
- RLS enabled on all 14 public tables with least-privilege policies.
- Guard triggers: users cannot change their own role/status/ratings; booking status moves are restricted by role; property status is admin-controlled; payment records can only be created as `pending` with the exact booking amount.
- `anon` can no longer run any function or read any table, except reviews and translations.
- `update_admin_setting` and `admin_process_refund` now require an admin.
- Dropped `get_anon_key`, `get_edge_function_url`, `notify_edge_function` (nothing used them).
- Edge functions deployed: `approvePayout` (rewritten), `verify-fedapay-payment` (new), `fedapay-webhook` (new, no JWT, signature-verified).

**Rollback** (SQL editor), if the app breaks and you need time to debug:
```sql
-- Re-open a single table
ALTER TABLE public.<table> DISABLE ROW LEVEL SECURITY;
-- Remove a guard trigger
DROP TRIGGER trg_guard_bookings_write ON public.bookings;
```

## 1. Rotate and remove leaked secrets (do this first)
The old setup required `VITE_FEDAPAY_SANDBOX_SECRET_KEY` and `VITE_ADMIN_TEST_PASSWORD`. Anything `VITE_*` is public in the built JS.
1. FedaPay dashboard, API keys: regenerate the sandbox secret key (and the live one if it was ever used).
2. Change the password of the admin account whose credentials were in `VITE_ADMIN_TEST_*`.
3. In your local `.env`, Vercel/host env vars: delete `VITE_FEDAPAY_SANDBOX_SECRET_KEY`, `VITE_FEDAPAY_PRODUCTION_SECRET_KEY`, `VITE_*_WEBHOOK_SECRET`, `VITE_ADMIN_TEST_EMAIL`, `VITE_ADMIN_TEST_PASSWORD`.
4. Keep only the variables in `.env.example`. Set `VITE_FEDAPAY_ENV=sandbox` for now.
5. If an old build was published, redeploy so the old bundle is gone, and assume the old keys leaked (hence step 1).

## 2. Edge function secrets
Supabase dashboard, Edge Functions, Secrets, add:
| Name | Value |
|---|---|
| `FEDAPAY_SECRET_KEY` | the NEW secret key from step 1 (`sk_sandbox_...`) |
| `FEDAPAY_ENV` | `sandbox` (switch to `live` at launch) |
| `FEDAPAY_WEBHOOK_SECRET` | from step 3 |
| `ALLOWED_ORIGINS` | your app origins, comma separated, e.g. `https://app.yourdomain.com,http://localhost:5173` |

Until `FEDAPAY_SECRET_KEY` is set, `verify-fedapay-payment` returns 502 and **no payment can be confirmed**. That is the safe failure mode.

## 3. Register the FedaPay webhook
1. FedaPay dashboard, Webhooks, add endpoint:
   `https://hdeklulcgzuhbdusasky.supabase.co/functions/v1/fedapay-webhook`
2. Events: `transaction.approved`, `transaction.declined`, `transaction.canceled`.
3. Copy the endpoint secret (`wh_sandbox_...`) into `FEDAPAY_WEBHOOK_SECRET` (step 2).
4. The signature format (`X-FEDAPAY-SIGNATURE: t=...,s=...`, HMAC-SHA256 of `t.payload`) follows FedaPay's docs, but confirm it in the sandbox (step 4). A wrong format shows up as HTTP 400 "Invalid signature" in the FedaPay delivery log.

## 4. End-to-end test in sandbox
1. Sign up two users (a host and a guest), create a listing, approve it as admin.
2. Guest books, host accepts, guest pays with a FedaPay sandbox number.
3. Expect: `payment_records.payment_status = completed`, booking `completed`, host wallet updated.
4. Check Edge Functions, Logs for `verify-fedapay-payment` and `fedapay-webhook` (no errors).
5. Try paying then closing the browser tab early: the webhook alone should settle it.
6. Failure case: cancel at the FedaPay dialog, booking should become `payment-failed`.
7. `custom_metadata` on the widget transaction is how a payment is matched to our record. If the webhook logs "no payment_intent_id metadata", FedaPay dropped it: tell me and I will switch to creating the transaction server side.

## 5. Auth settings (Supabase dashboard)
- **Confirm email:** profile creation now happens in a database trigger (`on_auth_user_created`), so signup works with confirmation on or off. Recommended for production: turn confirmation ON.
- Authentication, Providers, Email: set OTP expiry to 3600 seconds or less.
- Authentication, Password security: enable **Leaked password protection** (needs the Pro plan) and raise the minimum password length.
- Authentication, URL configuration: set Site URL and allowed redirect URLs to your production domain only. **Add `https://<your-domain>/reset-password`** (and `http://localhost:5173/reset-password` for dev) or password-reset emails will not redirect back to the app.
- Authentication, Email templates: check the "Reset password" template is enabled and branded.
- Authentication, Rate limits: keep defaults or tighten.

## 6. Create admin accounts by hand
Self-registration is removed and blocked in the database. To make an admin:
1. Have the person sign up normally in the app.
2. SQL editor:
```sql
update public.users set user_role = 'admin' where email = 'person@example.com';
```
3. Use `'super_admin'` only for owners. Run the statement as the dashboard SQL editor (it bypasses the guard because it is not a client session).

## 7. Review the payout functions
`requestPayout` and `request-payout` are deployed but their source is not readable through the API and not in git. They run with the service role.
1. Install the CLI and log in: `npm i -g supabase`, then `supabase login`.
2. `supabase functions download requestPayout --project-ref hdeklulcgzuhbdusasky` (same for `request-payout`, `create-fedapay-payment-intent`).
3. Check each one: verifies the JWT, derives the user from it (never from the request body), checks the wallet balance server side.
4. Delete whichever of `requestPayout` / `request-payout` the app does not call (the app calls `requestPayout`).
5. Put the downloaded sources in git under `supabase/functions/` (the folder was deleted at your request; recreate it when you do this).

## 8. Database operations
- Dashboard, Settings, Infrastructure: **upgrade Postgres** (security patches pending).
- Dashboard, Database, Backups: enable daily backups; enable Point-in-Time Recovery before taking real money.
- Create a second Supabase project (or use Branching) as **staging**, and use sandbox FedaPay keys there. Only production gets live keys.
- Optional hardening: move `pg_net` out of `public` (Database, Extensions).

## 9. Hosting
- Deploy the frontend (Vercel config is in `vercel.json`). Set the variables from `.env.example` in the host's environment settings.
- Add your production domain to `ALLOWED_ORIGINS` (step 2).
- Run the CI workflow once on GitHub and make the `build` job a required check.

## 10. Smoke-test list after all steps
Sign up, log in, edit profile, upload avatar, create listing, admin approves, search, like, book, host accepts, pay, cancel + refund, review, wallet, payout request, admin approves payout, notifications, switch language.
If something fails with "permission denied" or "new row violates row-level security", send me the screen/URL and I will adjust the policy.
