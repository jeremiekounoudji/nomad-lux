# Nomad Lux — mobile (Flutter)

Instagram-style mobile app for the Nomad Lux platform. Same Supabase backend as the web app; payments go through the `gloswitch-payments` edge function.

## Run

```bash
cp .env.example .env   # fill SUPABASE_URL and SUPABASE_ANON_KEY (public values)
flutter pub get
flutter run
```

`.env` is git-ignored. Optional `PASSWORD_RESET_URL` = the web app's `/reset-password` page (must be in Supabase Auth redirect URLs).

## Structure (same as alumoo)

```
lib/
  main.dart                     Supabase init, GetMaterialApp, text-scale clamp
  utils/                        tokens + helpers: app_colors, app_dimens, app_text_styles,
                                app_transitions, formatters, app_feedback (snackbars/confirm), app_nav
  app/
    bindings/initial_binding.dart   binds every repository + SessionService once
    data/models/                    plain models (fromJson tolerant of numeric strings)
    data/repositories/              abstract contracts used by controllers
    data/providers/                 Supabase / gloswitch-payments implementations
    data/services/session_service   signed-in user + liked ids
    modules/<feature>/{bindings,controllers,views,widgets}
    routes/                         app_routes, app_pages
    theme/app_theme.dart            Instagram light theme
    widgets/                        shared UI (avatar w/ story ring, net image, shimmer, post parts, grids)
```

Modules: auth (splash, login, signup, forgot password), shell (Instagram tab bar), home (stories + feed),
explore (search + explore grid), place, property (detail + booking sheet), create (new listing),
trips (trips, host requests, Gloswitch payment sheet), profile (+ edit), activity, saved, wallet.

## UI conventions

- Instagram look: white surfaces, black text, `#0095F6` accent, hairline `#DBDBDB` dividers, outlined FontAwesome icons,
  story gradient rings, 4:5 media carousels with dots and double-tap heart.
- Fonts: system font for UI (exactly what the Instagram app does); wordmark in Google Fonts "Grand Hotel"
  (Instagram's own Billabong / Instagram Sans are proprietary and cannot be bundled).
- Messages: `AppFeedback` (GetX snackbar). Dialogs/sheets: `Get.dialog` / `Get.bottomSheet`. Popovers: `flutter_popup`.
  Loading: `shimmer` everywhere. `confetti` only for: booking request sent, payment completed, listing submitted.

## GetX rules followed here

- Controllers are created only by bindings (or by a parent controller right before opening a sheet, and deleted in `finally`).
- Screens that can stack (property, place) use a tag captured when the route is built, never `Get.arguments` at rebuild time.
- **Use `AppNav.back()`, not `Get.back()`**: in GetX 4.x `Get.back()` only closes the snackbar when one is visible and does not pop the route.
- Every `ever`/`debounce` worker, `TextEditingController`, `ScrollController` and `Timer` is disposed in `onClose`.
- Tab controllers belong to the shell route, so they are discarded on logout.

## Checks

```bash
flutter analyze   # no issues
flutter test      # unit tests + overflow tests (320px wide, text scale 1.3)
```
