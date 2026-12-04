# Production Readiness Tasks

Note: Supabase changes were applied directly through MCP (no SQL/function files are kept in the repo); see docs/ProductionReadinessManualSteps.md section 0.
Source: project + Supabase audit (project `NomadLux`, ref `hdeklulcgzuhbdusasky`).
Legend: `[x]` done in repo, `[ ]` open, **(MANUAL)** needs a human step, see `docs/ProductionReadinessManualSteps.md`.
Items marked "(applied live)" / "(deployed)" were applied to the live Supabase project through MCP.

## 1. Security: client-side secrets
- [x] 1.1 Remove payment-provider secret keys and admin test credentials from `src/lib/config.ts` (anything `VITE_*` ships to the browser)
- [x] 1.2 Add `.env.example` listing only public variables
- [ ] 1.3 **(MANUAL)** Revoke the exposed FedaPay keys and rotate any admin password that was ever in a `VITE_*` variable; set server secrets in Supabase
- [x] 1.4 Remove published test admin credentials from README

## 2. Security: database access (RLS)
- [x] 2.1 (applied live) RLS enabled on all 14 public tables with least-privilege policies
- [x] 2.2 Fix `refund_requests` policies (compared `guest_id` to `auth.uid()` instead of `users.id`)
- [x] 2.3 Trigger blocking self-escalation of `user_role` and other protected `users` columns
- [x] 2.4 Trigger restricting booking status transitions by role
- [x] 2.5 Trigger blocking client writes to payment status/amount columns
- [x] 2.6 Dropped `get_anon_key` / `get_edge_function_url` public exposure
- [x] 2.7 Revoke `EXECUTE` from `anon`/`PUBLIC` on money/admin SECURITY DEFINER functions; pin `search_path`
- [x] 2.8 Make `admin_booking_search_view` `security_invoker`
- [x] 2.9 Applied to the live project after a rolled-back dry run and a rolled-back policy smoke test; **(MANUAL)** run the smoke-test list in the guide
- [ ] 2.10 **(MANUAL)** Create admin accounts by hand (self-registration removed)

- [x] 2.11 (applied live) Profile creation moved to `on_auth_user_created` trigger; client insert policy dropped; client signup updated

## 3. Security: admin access
- [x] 3.1 Remove public admin self-registration (page + route)
- [x] 3.2 Fix `approvePayout` auth (`getUser(jwt)`), restrict CORS, role from DB not client metadata
- [ ] 3.3 **(MANUAL)** Download and review `requestPayout`, `request-payout` (source not readable via API)

## 4. Payments (switched from FedaPay to Tindorah Gloswitch)
- [x] 4.1 (deployed) `gloswitch-payments` edge function: methods, initiate, verify, refund (ported from the Gloswitch WordPress plugin; amounts come from the booking, never the browser)
- [x] 4.2 (deployed) `gloswitch-webhook` edge function (HMAC-signed, timestamp window, payment re-fetched from the API)
- [x] 4.3 Client: method picker + phone modal, polling, `/payment/return` page for cards, admin refunds via the server; FedaPay widget and dependency removed
- [x] 4.3b (applied live) `payment_records` is server-write only; enum values `gloswitch_card` / `gloswitch_mobile_money`
- [ ] 4.4 **(MANUAL)** Set `GLOSWITCH_*` / `APP_URL` secrets, register the webhook URL in Gloswitch, make the Gloswitch sandbox reachable from the internet (it was behind your VPN)
- [ ] 4.5 End-to-end test (mobile money, card, failure + retry, refund) and confirm the payment-methods and refund-event shapes with a real response
- [ ] 4.6 **(MANUAL)** Delete the old FedaPay edge functions in the Supabase dashboard

## 5. Code quality / build
- [x] 5.1 Strip `console.*` in production builds (esbuild `drop`), remove config/key logging
- [x] 5.2 `tsc` and `npm run build` pass (README claim was stale). Lint still has ~750 existing errors (jsx-no-literals, no-explicit-any); CI lint is non-blocking
- [x] 5.3 Forgot-password + reset-password pages (`/forgot-password`, `/reset-password`); **(MANUAL)** add `<your-domain>/reset-password` to Supabase Auth redirect URLs
- [x] 5.4 TODO stubs done: liked-properties unlike/share/book, search save/unsave + suggestions, property location map picker, review actions menu, view-count tracking, typed property settings
- [ ] 5.4b Deferred (needs product/back-end decisions): admin dispute messaging (no disputes table exists), post-stay review reminders (needs a scheduled job)
- [ ] 5.6 Lint debt: ~690 errors remain in untouched files (≈455 hard-coded JSX strings mostly in admin pages, ≈235 `any`). Files touched in this work are clean
- [x] 5.5 Delete stray `tatus` file

## 6. Tests, CI, deploy
- [x] 6.1 Jest discovery fixed (was finding 0 tests), 2 broken tutorial tests fixed, price + password validation tests added (50 tests passing)
- [ ] 6.1b Tests for the Deno edge functions (payment verification mapping) need a Deno test setup
- [x] 6.2 GitHub Actions: install, type-check, lint, test, build
- [x] 6.3 `vercel.json` with SPA rewrite and security headers
- [ ] 6.4 **(MANUAL)** Create staging Supabase project/branch; configure deploy env vars

## 7. Supabase project hygiene
- [ ] 7.1 **(MANUAL)** Enable leaked-password protection, shorten OTP expiry
- [ ] 7.2 **(MANUAL)** Upgrade Postgres (security patches available)
- [ ] 7.3 **(MANUAL)** `supabase db pull` to capture the live schema; redeploy edge functions from git
- [ ] 7.4 **(MANUAL)** Remove duplicate `request-payout` function; enable backups/PITR

## 8. Documentation
- [x] 8.1 Correct README (Gloswitch, Leaflet, no PWA/messaging/Stripe claims)
- [x] 8.2 Manual steps guide (`docs/ProductionReadinessManualSteps.md`)
