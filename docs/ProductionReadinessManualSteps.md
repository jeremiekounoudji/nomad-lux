# Production Readiness: Manual Steps

Things that need you (accounts, secrets, dashboards). Do them in order. Project ref: `hdeklulcgzuhbdusasky`.
Payments go through **Tindorah Gloswitch** (mobile money and card). FedaPay has been removed from the app.

## 0. What was already changed on the live Supabase project
Applied through MCP (visible under Database, Migrations; there are no SQL files in the repo):
- RLS enabled on all 14 public tables with least-privilege policies.
- Guard triggers: users cannot change their own role/status/ratings; booking status moves are restricted by role; property status is admin-controlled.
- `anon` can no longer run any function or read any table, except reviews and translations.
- `update_admin_setting` and `admin_process_refund` require an admin.
- Profiles are created by the `on_auth_user_created` trigger on `auth.users`.
- **Gloswitch payments:** `payment_method_enum` gained `gloswitch_card` and `gloswitch_mobile_money`. Clients can no longer insert or update `payment_records` at all (read only); the edge functions write them with the service role.
- Edge functions deployed: `gloswitch-payments` (JWT on: methods, initiate, verify, refund), `gloswitch-webhook` (no JWT, signature-verified), `approvePayout` (rewritten).
- The function sources are **not** in the repo (the `supabase/` folder was removed on purpose). Download copies with `supabase functions download <name> --project-ref hdeklulcgzuhbdusasky` if you want them in git.

**Rollback** (SQL editor), if the app breaks and you need time to debug:
```sql
ALTER TABLE public.<table> DISABLE ROW LEVEL SECURITY;      -- re-open one table
DROP TRIGGER trg_guard_bookings_write ON public.bookings;    -- remove one guard trigger
```

## 1. Rotate and remove leaked secrets (do this first)
The old setup shipped secrets in `VITE_*` variables (FedaPay secret keys, an admin test login). Anything `VITE_*` is public in the built JS.
1. FedaPay dashboard: revoke/regenerate the API keys (sandbox and live) since they were exposed. After this, FedaPay is no longer needed.
2. Change the password of the admin account whose credentials were in `VITE_ADMIN_TEST_*`.
3. In your local `.env` and in your hosting environment variables, delete every `VITE_FEDAPAY_*`, `VITE_ADMIN_TEST_EMAIL` and `VITE_ADMIN_TEST_PASSWORD`. Keep only the variables in `.env.example` (`VITE_SUPABASE_URL`, `VITE_SUPABASE_ANON_KEY`, `VITE_PROJECT_ID`).
4. If an old build was published, redeploy so the old bundle is gone.

## 2. Get Gloswitch credentials
From the Gloswitch dashboard (live) and the Gloswitch test dashboard (sandbox), API Settings:
- an **API key** for each environment,
- the **webhook signing secret** (created in step 4).

**Sandbox network note:** the Gloswitch test API (`gsp-api.test.tindorah.com`) was behind your WireGuard VPN when the WordPress plugin was built. Supabase edge functions run on the public internet, so they cannot reach it unless Gloswitch opens it. Before testing, ask the Gloswitch team to make the test API reachable from the internet (or allow-list Supabase's egress), otherwise test with the live API and a very small amount.

## 3. Edge function secrets
Supabase dashboard, Edge Functions, Secrets, add:
| Name | Value |
|---|---|
| `GLOSWITCH_API_KEY` | the key for the environment you are using |
| `GLOSWITCH_ENV` | `sandbox` (test API) or `live` |
| `GLOSWITCH_WEBHOOK_SECRET` | the signing secret from step 4 |
| `APP_URL` | public URL of the frontend, e.g. `https://app.yourdomain.com` (used for the card return URL `/payment/return`) |
| `ALLOWED_ORIGINS` | allowed browser origins, comma separated, e.g. `https://app.yourdomain.com,http://localhost:5173` |

Optional: `GLOSWITCH_API_BASE_URL` overrides the API host (for a proxy or a different test host).
Until `GLOSWITCH_API_KEY` and `APP_URL` are set, paying fails with a clear error and nothing is marked paid. That is the safe failure mode.

## 4. Register the webhook in Gloswitch
1. Gloswitch dashboard, Webhooks, add this URL:
   `https://hdeklulcgzuhbdusasky.supabase.co/functions/v1/gloswitch-webhook`
2. Select the payment and refund events.
3. Copy the signing secret into `GLOSWITCH_WEBHOOK_SECRET` (step 3).
4. How it is verified: header `X-Webhook-Signature` = `sha256=` + hex HMAC-SHA256 of `{X-Webhook-Timestamp}.{event_type}.{X-Webhook-Id}` with your secret; timestamps more than 5 minutes off are rejected; then the payment is re-fetched from the Gloswitch API, so the webhook body is never trusted. This is the scheme the WordPress plugin settled on. Still to confirm with Gloswitch (same open items as the plugin): that `event_type` is a top-level body field, and the exact refund event names.

## 5. How a payment works now (for testing and debugging)
1. Guest taps **Pay now** on an accepted booking, the app calls `gloswitch-payments` (`methods`) and shows the methods your Gloswitch account allows.
2. `initiate`: the server reads the amount from the booking (never from the browser), saves a pending `payment_records` row, then calls `POST /payments/initiate` with order id `nl-<booking id>-<attempt>`.
3. Mobile money: the buyer approves on their phone while the app polls `verify` every 4 seconds. Card: the buyer is redirected to the Gloswitch page, then returns to `/payment/return`.
4. `verify` and the webhook both call `GET /payments/verify/{reference}`. Only `status = success` with an amount and currency that cover the booking completes it (booking becomes `completed`, as before). A wrong amount puts the record in `processing` for manual review.
5. Refunds: the admin refund screen calls `refund`, which sends `POST /payments/refunds`. Gloswitch settles refunds asynchronously; the webhook then marks the request `processed`.

## 6. End-to-end test
1. Sign up a host and a guest, create a listing, approve it as admin.
2. Guest books, host accepts, guest pays with a mobile money number of the sandbox (or a tiny live amount).
3. Expect: `payment_records.payment_status = completed`, `payment_provider = gloswitch`, booking `completed`, host wallet updated.
4. Edge Functions, Logs: check `gloswitch-payments` and `gloswitch-webhook` for errors. A 401 on the webhook means a wrong secret or a different signed string; a 500 "misconfigured" means the secret is missing.
5. Pay, then close the browser tab early: the webhook alone should settle it (or the next `verify`).
6. Failure case: refuse the prompt on the phone; the booking should become `payment-failed` and **Retry payment** should work (each attempt gets a new order id).
7. Card payment: pay with a test card and check you land on `/payment/return` and then on My Bookings.
8. Refund: cancel a paid booking, approve the refund in the admin refund screen, confirm the request goes to `approved` and later `processed`.
9. If the payment method list is empty, the response shape of `GET /payment-methods` differs from what the parser expects (same open item as the plugin): send me one real response and I will adjust it.

## 7. Clean up FedaPay leftovers
- Supabase dashboard, Edge Functions: delete `verify-fedapay-payment`, `fedapay-webhook` and `create-fedapay-payment-intent` (they cannot be deleted through the tools I have).
- Old `payment_records` made with FedaPay stay in the database for history; the app only refunds Gloswitch payments, so refund old FedaPay ones in FedaPay by hand.

## 8. Auth settings (Supabase dashboard)
- **Confirm email:** profile creation now happens in a database trigger (`on_auth_user_created`), so signup works with confirmation on or off. Recommended for production: turn confirmation ON.
- Authentication, Providers, Email: set OTP expiry to 3600 seconds or less.
- Authentication, Password security: enable **Leaked password protection** (needs the Pro plan) and raise the minimum password length.
- Authentication, URL configuration: set Site URL and allowed redirect URLs to your production domain only. **Add `https://<your-domain>/reset-password`** (and `http://localhost:5173/reset-password` for dev) or password-reset emails will not redirect back to the app.
- Authentication, Email templates: check the "Reset password" template is enabled and branded.
- Authentication, Rate limits: keep defaults or tighten.

## 9. Create admin accounts by hand
Self-registration is removed and blocked in the database. To make an admin:
1. Have the person sign up normally in the app.
2. SQL editor:
```sql
update public.users set user_role = 'admin' where email = 'person@example.com';
```
3. Use `'super_admin'` only for owners. Run the statement as the dashboard SQL editor (it bypasses the guard because it is not a client session).

## 10. Review the payout functions
`requestPayout` and `request-payout` are deployed but their source is not readable through the API and not in git. They run with the service role.
1. Install the CLI and log in: `npm i -g supabase`, then `supabase login`.
2. `supabase functions download requestPayout --project-ref hdeklulcgzuhbdusasky` (same for `request-payout`).
3. Check each one: verifies the JWT, derives the user from it (never from the request body), checks the wallet balance server side.
4. Delete whichever of `requestPayout` / `request-payout` the app does not call (the app calls `requestPayout`).
5. Put the downloaded sources in git under `supabase/functions/` (the folder was deleted at your request; recreate it when you do this).

## 11. Database operations
- Dashboard, Settings, Infrastructure: **upgrade Postgres** (security patches pending).
- Dashboard, Database, Backups: enable daily backups; enable Point-in-Time Recovery before taking real money.
- Create a second Supabase project (or use Branching) as **staging**, and use the Gloswitch sandbox key there. Only production gets live keys.
- Optional hardening: move `pg_net` out of `public` (Database, Extensions).

## 12. Hosting
- Deploy the frontend (Vercel config is in `vercel.json`). Set the variables from `.env.example` in the host's environment settings.
- Add your production domain to `ALLOWED_ORIGINS` (step 3).
- Run the CI workflow once on GitHub and make the `build` job a required check.

## 13. Smoke-test list after all steps
Sign up, log in, edit profile, upload avatar, create listing, admin approves, search, like, book, host accepts, pay, cancel + refund, review, wallet, payout request, admin approves payout, notifications, switch language.
If something fails with "permission denied" or "new row violates row-level security", send me the screen/URL and I will adjust the policy.
