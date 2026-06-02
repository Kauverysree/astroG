# 12_CHANGELOG.md — Build journal (agent appends after every module & every build)

> The agent writes here after each module completes and after each APK build. Newest on top.
> Record: what was built, key decisions, gate results, any blockers, build/install outcome.
> Format: `## YYYY-MM-DD — <module/build> — <status>`.

---

## 2026-06-02 — Debug APK build + install — SUCCESS
- Gates: `flutter analyze` 0 issues ✓ · `flutter test` all green ✓
- Fixes applied pre-build: `dashboard_screen.dart` undefined `showServicesModal` (replaced with
  `context.go(AppRoutes.services)`); `app_router.dart` unnecessary double-underscores (`__`→`_`);
  `app_storage.dart` deprecated `encryptedSharedPreferences` param removed; `admin_users_screen.dart`
  `value`→`initialValue` and `activeColor`→`activeThumbColor`; `splash_screen.dart` `scale`→
  `scaleByDouble`; `muhurtham_banner.dart` missing curly braces; widget test fixed for pending
  timer cleanup (pump past 2.5 s splash delay instead of `pumpAndSettle`).
- Build: `flutter build apk --debug --dart-define=API_BASE_URL=http://192.168.137.1:8000`
- Output: `build/app/outputs/flutter-apk/app-debug.apk`
- Install: `adb -s 192.168.137.217:5555 install -r app-debug.apk` → **Success**
- Device: Oppo CPH2401, Android 14 (192.168.137.217:5555)

## 2026-06-01 — Documentation system scaffolded — DONE
- Reviewed `Astro_G_SRS.pdf`, `AstroG_Dev_Tracker.pdf`, `full_project_architecture.svg`.
- Generated orchestrator `.claude/00_CLAUDE.md` + 12 core files in `docs/project/` + 18 module
  SPECs in `docs/modules/`. All files cross-link by relative path.
- Decisions pinned: Flutter+Riverpod+GoRouter+Dio; FastAPI async + SQLAlchemy 2.0 + asyncpg;
  PostgreSQL 16 (pg_trgm search now, Elasticsearch later); Redis cache; JWT RS256; row-level
  tenant isolation; debug-APK delivery over wireless ADB.
- Next: foundation pass (repo scaffold, env capture, base migrations, backend+frontend shells),
  then module 0 (Welcome & Onboarding).

<!-- TEMPLATE for future entries:
## YYYY-MM-DD — <NN_MODULE> — DONE | BLOCKED
- Built: <screens/endpoints/tables>
- Gates: tenant-leak ✓ · authz ✓ · responsive(320–1024) ✓ · audit ✓ · tests ✓ · analyze 0
- Decisions: <...>
- Build: app-dev-debug.apk built (API http://<LAN_IP>:8000); installed via wireless ADB ✓
- Blockers: <none | description + 09_ERROR_DEBUG ref>
-->
