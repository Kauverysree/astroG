# 11_DEPLOYMENT.md — Run loop, debug APK, wireless ADB (the finish line)

> Every UI milestone ends here: a **debug APK** the owner installs on a phone over **wireless
> ADB**. Linked by [`00_CLAUDE.md §5`](../../.claude/00_CLAUDE.md), [`02_ENVIRONMENT.md`](02_ENVIRONMENT.md).

## 1. Local stack (Docker)
`infra/docker-compose.yml` services: **db** (postgres:16), **redis** (redis:7), **api**
(Dockerfile.api), **nginx** (prod profile). Healthchecks on each.
```bash
docker compose -f infra/docker-compose.yml up -d db redis api
docker compose ps                      # all healthy
curl http://localhost:8000/health      # 200
```
Migrations run on api start (`alembic upgrade head`) or manually.

## 2. Backend reachable from phone
Run API on `0.0.0.0:8000`. Get host LAN IP (`ipconfig` → Wi-Fi IPv4, e.g. `192.168.1.50`).
The APK is built with `API_BASE_URL=http://<LAN_IP>:8000`.

## 3. Build the debug APK
```bash
cd src/frontend
flutter pub get
dart run build_runner build --delete-conflicting-outputs   # freezed/json/launcher icons
flutter analyze                        # 0 issues  (gate)
flutter test                           # green     (gate)
flutter build apk --debug --flavor dev \
  --dart-define=API_BASE_URL=http://<LAN_IP>:8000
# → build/app/outputs/flutter-apk/app-dev-debug.apk
```
Flavors: `dev` (LAN API, cleartext to dev host), `prod` (HTTPS). Launcher icon + adaptive icon
generated from `assets/logo/` ([`06_FRONTEND.md §5`](06_FRONTEND.md)).

## 4. Wireless ADB install (owner's phone, same Wi-Fi)
Phone: Settings → Developer options → **Wireless debugging** → on.
```bash
adb pair <PHONE_IP>:<PAIR_PORT>        # one-time, 6-digit code from phone
adb connect <PHONE_IP>:5555
adb devices                            # phone shows "device"
adb install -r build/app/outputs/flutter-apk/app-dev-debug.apk
# update incompatible? adb uninstall com.astrog.app  then install again
```
For live hot-reload during dev: `flutter run -d <wireless-device> --dart-define=API_BASE_URL=...`.

## 5. Agent build script (printed at end of each UI milestone)
The agent detects `<LAN_IP>`, runs gates, builds, and prints the exact `adb pair/connect/install`
block with the real IP, then appends a build row to [`12_CHANGELOG.md`](12_CHANGELOG.md). A
helper lives at `infra/build_debug_apk.ps1` (Windows) wrapping the above.

## 6. Production (future)
Docker images → host (AWS/Azure/GCP/DigitalOcean — not finalised, SRS §16). Nginx TLS, gunicorn
+ uvicorn workers, managed Postgres + Redis, env via secrets manager. Out of Phase-1 build scope
but the compose/Dockerfile are structured for it.

## 7. Deploy/build definition of done
Gates green · APK built with correct LAN API · installs over wireless ADB · app launches to
splash → login on the phone · changelog updated.
