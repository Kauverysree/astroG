# 02_ENVIRONMENT.md — Install, versions, machine capture, wireless ADB

> Linked by: [`00_CLAUDE.md`](../../.claude/00_CLAUDE.md), [`11_DEPLOYMENT.md`](11_DEPLOYMENT.md).
> The agent runs the **capture** block first and pins exact versions here.

## 1. Host (owner machine)
- OS: Windows 11 · Shell: PowerShell 5.1 (and Bash available).
- Project root: `d:\Workspace\astro_g`.

## 2. Required toolchain (minimum versions)
| Tool            | Version (min) | Purpose                                   |
|-----------------|---------------|-------------------------------------------|
| Flutter SDK     | 3.24+         | Android app (Dart 3.5+)                    |
| Android SDK     | API 34        | build/install APK; `adb` for wireless     |
| JDK             | 17            | Gradle / Android build                     |
| Python          | 3.12          | FastAPI backend                            |
| PostgreSQL      | 16            | primary DB (or via Docker)                 |
| Redis           | 7             | cache / rate-limit / subscription cache    |
| Docker Desktop  | 24+           | run db+redis+api locally                   |
| Git             | 2.40+         | version control                            |

## 3. Capture machine state (agent runs this, pastes output below)
```powershell
flutter --version; dart --version
adb version
python --version; pip --version
docker --version; docker compose version
psql --version 2>$null; git --version
flutter doctor -v        # must be clean for android + cmdline-tools
```
> **CAPTURED VALUES:** _(agent fills after first run — pin the exact strings here so builds are
> reproducible. If `flutter doctor` shows a red item for Android, fix before module 0.)_

## 4. Repository layout (created in foundation pass)
```
astro_g/
  .claude/00_CLAUDE.md
  docs/                         # all specs (this system)
  src/
    backend/                    # FastAPI app
      app/{api,core,db,models,schemas,services,middleware}/
      alembic/                  # migrations
      tests/
      pyproject.toml  .env.example
    frontend/                   # Flutter app
      lib/{core,features,shared,l10n}/
      assets/{images,logo,fonts}/
      test/
      pubspec.yaml
  infra/
    docker-compose.yml  Dockerfile.api  nginx.conf
  .env.example
```

## 5. Environment variables (never commit real values)
Backend `.env` (see `.env.example`):
```
DATABASE_URL=postgresql+asyncpg://astro:astro@localhost:5432/astrog
REDIS_URL=redis://localhost:6379/0
JWT_PRIVATE_KEY_PATH=./keys/jwt_rs256_private.pem
JWT_PUBLIC_KEY_PATH=./keys/jwt_rs256_public.pem
ACCESS_TOKEN_MIN=15
REFRESH_TOKEN_DAYS=7
DEFAULT_TZ=Asia/Kolkata
RAZORPAY_KEY_ID=   RAZORPAY_KEY_SECRET=       # subscription (test keys)
```
Frontend (compile-time): `--dart-define=API_BASE_URL=http://<LAN_IP>:8000`.

## 6. Local bring-up (one command)
```bash
docker compose -f infra/docker-compose.yml up -d db redis
cd src/backend && alembic upgrade head && uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
cd src/frontend && flutter pub get && flutter run    # on connected device/emulator
```
`--host 0.0.0.0` is required so the phone on Wi-Fi can reach the API at the LAN IP.

## 7. Wireless ADB (owner connects phone over Wi-Fi — the delivery path)
Android 11+ Wireless debugging (Settings → Developer options → Wireless debugging):
```bash
# 1) one-time pairing (phone shows IP:port + 6-digit code)
adb pair <PHONE_IP>:<PAIR_PORT>
# 2) connect (default debug port 5555, or the port phone shows)
adb connect <PHONE_IP>:5555
adb devices                     # confirm "device" online
# 3) install debug APK
adb install -r build/app/outputs/flutter-apk/app-dev-debug.apk
```
Find the host LAN IP for `API_BASE_URL`: `ipconfig` (Windows) → IPv4 of the Wi-Fi adapter.

## 8. Definition of "environment ready"
`flutter doctor` clean for Android · `adb devices` lists the phone · `docker compose up` brings
db+redis+api healthy · `alembic upgrade head` succeeds · backend `/health` returns 200.
