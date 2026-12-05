# Nomad Lux Mobile (Flutter) — Tasks

App lives in `mobile/`. Structure mirrors `alumoo/app`: `lib/app/{bindings,data/{models,repositories,providers,services},modules/<feature>/{bindings,controllers,views,widgets},routes,widgets}` + `lib/utils/{app_colors,app_dimens,app_text_styles,app_transitions,formatters}`.
Repositories are abstract; `providers/` hold the Supabase implementations; everything is wired once in `InitialBinding`.

Look: Instagram (light theme, white surfaces, #000 text, #8E8E8E secondary, #0095F6 accent, #ED4956 like-red, 0.5px #DBDBDB dividers, story gradient rings, square-ish feed media, outlined FontAwesome-style icons).
Fonts: Instagram's own fonts (Instagram Sans, Billabong logo) are proprietary and cannot be shipped. Body uses the platform system font exactly like the Instagram app (Roboto on Android, SF Pro on iOS); the wordmark uses Google Fonts "Grand Hotel", the closest free look-alike of Billabong.

UI rules: Get.snackbar for messages (one helper), flutter_popup for popovers, Get.dialog / Get.bottomSheet for dialogs and sheets, shimmer for every loading state, confetti only on key wins (payment completed, property published, booking sent). No view over ~200 lines, no raw Image.network, no hardcoded colors/styles outside utils. GetX: controllers only via bindings + Get.find, no Obx without an Rx read inside, no Get.put inside build, workers/streams disposed in onClose, tagged controllers where a screen can stack.

## 0. Foundation
- [x] 0.1 `flutter create` (android, ios), packages, `.env` (SUPABASE_URL, SUPABASE_ANON_KEY), analysis_options
- [x] 0.2 utils: colors, dimens, text styles, transitions, formatters (money/XOF, dates, compact counts)
- [x] 0.3 Theme (Instagram light), shared widgets: Ig app bar, story ring avatar, net image + shimmer, ig buttons/inputs, snackbar/confetti helpers, empty/error states
- [x] 0.4 Supabase init, SessionService (auth state + profile), routes, InitialBinding

## 1. Auth
- [x] 1.1 Login (Instagram login screen look)
- [x] 1.2 Sign up (profile created by DB trigger)
- [x] 1.3 Forgot password (reset email)
- [x] 1.4 Auth gate / splash

## 2. Shell
- [x] 2.1 Instagram bottom bar: Home, Search, Create (+), Trips, Profile avatar

## 3. Home feed
- [x] 3.1 Top bar (wordmark, heart → activity, saved)
- [x] 3.2 Stories row = popular places (`get_popular_places`), tap → place results
- [x] 3.3 Post cards (`get_feed_and_filter_properties`): header, swipe media + dots, like/review/share/save, likes, caption, price; double-tap like heart
- [x] 3.4 Pull to refresh + infinite scroll, shimmer skeletons

## 4. Search / Explore
- [x] 4.1 Search bar + Instagram explore grid, city search, filters bottom sheet

## 5. Property detail + booking
- [x] 5.1 Post-style detail: media, host, stats, amenities, reviews
- [x] 5.2 Booking bottom sheet: dates, guests, availability (`check_property_availability_new`), price breakdown, create booking (confetti)

## 6. Create listing
- [x] 6.1 Instagram "New post" flow: pick photos (≥4), details, location, pricing → upload to `properties` bucket under `<auth uid>/…` → insert (pending) → confetti

## 7. Trips & requests
- [x] 7.1 My trips (guest) with status chips, cancel, pay
- [x] 7.2 Pay with Gloswitch (`gloswitch-payments`: methods → initiate → verify polling; card via browser) → confetti on success
- [x] 7.3 Host requests: accept / reject (reason dialog)

## 8. Profile
- [x] 8.1 Instagram profile header (avatar, counts, name, bio, Edit profile), tabs: listings grid / saved
- [x] 8.2 Edit profile + avatar upload (`profile-images/<auth uid>/…`)
- [x] 8.3 Menu popover/sheet: wallet, settings, log out

## 9. Activity
- [x] 9.1 Notifications list (mark read)

## 10. Wallet
- [x] 10.1 Balances (`user_wallets`), payout request (`requestPayout`)

## 11. Quality
- [x] 11.1 `flutter analyze` clean; check small-screen overflows (long titles, text scaling 1.3)
- [x] 11.2 Widget tests for formatters/models

## Follow-ups
- [ ] Property location picker on a map (needs `geolocator` + a map package; listings are saved with 0,0 coordinates for now)
- [ ] Push notifications (FCM) for booking updates
- [ ] In-app password reset deep link (today the e-mail opens the web app's /reset-password page via PASSWORD_RESET_URL)
- [ ] App icon and native splash in the Instagram style

## Backend notes found while building
- Fixed live: hosts using "pay after check-in" could not approve bookings to `confirmed` (security guard trigger). Now allowed for that payment timing only.
- `get_feed_and_filter_properties` returns host email and phone to every signed-in user: should be trimmed server-side.
- Booking `total_amount` is computed by the client at insert; a trigger should recompute it from the property price.
- `get_public_property_reviews_v2` is broken (GROUP BY error); the app reads `reviews` directly.
