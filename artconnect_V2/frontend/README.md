# artconnect

Art Connect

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
- Tokens are stored locally (`shared_preferences`).
- On phones the shell uses bottom navigation; on wide screens (≥1024px) — side rail.
- Home event feed uses a responsive grid on tablet/desktop.

## Local development

```bash
# Backend (from repo root)
docker compose up -d db backend

# Frontend — быстрый просмотр (release, ~10–20 запросов, не тысячи)
cd frontend
flutter pub get
flutter build web --release --dart-define=ARTCONNECT_API_BASE_URL=http://localhost:8000
cd build/web && python3 -m http.server 3000 --bind 0.0.0.0
# Открыть http://localhost:3000

# Frontend — только для разработки с hot reload (медленный первый запуск!)
# flutter run -d web-server --web-port=3000 \
#   --dart-define=ARTCONNECT_API_BASE_URL=http://localhost:8000
```

**Почему `flutter run` (web) тормозит:** в debug-режиме Dart Dev Compiler (DDC) отдаёт
сотни/тысячи файлов `*.dart.lib.js` по одному — это нормально для hot reload, но каждая
перезагрузка страницы снова тянет весь граф модулей. Для проверки UI используйте
`flutter build web --release` и статический сервер.

## Docker

From the repository root:

```bash
docker compose up -d --build
```

The frontend is served at `http://localhost:8080` by default.
