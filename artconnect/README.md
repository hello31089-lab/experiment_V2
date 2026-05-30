# Art Connect

This directory is the unified frontend app. It now contains the combined code
from `artconnect` and `artconnect_V2/frontend`.

## Toolchain

The app is pinned to Flutter `3.44.0` in CI and Docker builds. Use that SDK
locally when reproducing build issues.

## Web API URL

The app uses the backend API prefix `/api/v1` via `HttpApiClient`.

The API base URL is read from `ARTCONNECT_API_BASE_URL` at build time:

```bash
flutter build web --release --dart-define=ARTCONNECT_API_BASE_URL=http://localhost:8000
```

When the app is served by the included Docker nginx container, this value should
stay empty. Nginx proxies `/api/*` to the backend service.

## Auth and layout

- On first launch the app shows login/registration, then interest onboarding.
- Tokens are stored locally with `shared_preferences`.
- On phones the shell uses bottom navigation; on wide screens it switches to a
  side rail.
- Home, catalog, together, and profile now live under one app shell.

## Local development

```bash
cd artconnect
flutter pub get

# Fast preview as a release build
flutter build web --release --dart-define=ARTCONNECT_API_BASE_URL=http://localhost:8000
cd build/web
python3 -m http.server 3000 --bind 0.0.0.0

# Hot reload during development
# flutter run -d web-server --web-port=3000 \
#   --dart-define=ARTCONNECT_API_BASE_URL=http://localhost:8000
```

If you use Docker, build from `artconnect` with the included `Dockerfile` and
`nginx.conf`.
