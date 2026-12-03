# Execution ledger — plan: docs/superpowers/plans/2026-11-16-auth-community.md

- Ruling: user-selected copy workspace replaces Git worktree; no commits or original writes.
- Ruling: execute inline without further questions, as explicitly requested while user travels.
- Pre-flight Tasks 1→2: AuthRepository/AppUser contracts match; signup returns confirmation state rather than pretending login.
- Pre-flight Tasks 1→3→4: auth owner ID comes from active session; post repository interface shared by UI and test fakes.
- Remote blocker: all project get/list/url/key calls return no permission. Read-only Chrome fallback failed because window remains minimized; no security settings changed.
- Tooling: Flutter 3.41.9 and Dart 3.11.5 verified; SDK needs escalated cache access. Stable pub.dev lists supabase_flutter 2.18.3, despite v3 release schedule in changelog.
- Baseline: original counter widget test passed before changes.
- Ruling: use Supabase's default confirmation-link flow plus resend, rather than OTP entry requiring a custom email template; Android/iOS callback scheme is io.mope.cooking. Email confirmation stays enabled.
- Repository test corrections: the real SDK requires PKCE async storage, versioned auth error headers, UTF-8 JSON responses, and response.request for PostgREST parsing. Test fixtures now match these real boundaries; no SDK behavior was bypassed.
- DB: in-memory Postgres via PGlite 0.5.16 passed 18 access/constraint checks against the production schema.sql. No hosted schema has been changed.
- Initial feature verification: 25 Flutter tests passed; web and Android debug APK built successfully before final review fixes.
- Independent final review: three Important issues (nested Android back, auth stream error draft loss, create timeout duplicate risk); one refresh retry-mode finding regraded Important because a successful retry must show current first-page data after a failed refresh.
- Fix pass: add explicit regressions for all four; stable client_request_id per editor and UNIQUE(user_id,client_request_id) provide idempotent create reconciliation. This is an added DB column before initial deployment, with no existing hosted migration changed.
- Reviewer declined live integration/iOS/device visuals/final package: live integration remains access-blocked; iOS needs macOS; visual preview and package verification are parent tasks. No findings silently discarded.
- Final fixes verified: Android detail/editor/dialog system back, transient auth error draft preservation, and page-zero refresh retry passed widget regressions. Committed-but-lost and actually delayed (>20s virtual time) HTTP create responses both reconcile using one request ID.
- Whole suite after first fix pass: 30 tests passed; added late-response regression subsequently passed both create retry tests. Current DB script passes 21 checks, including request-ID uniqueness and immutability.
- Browser fallback ended: native Computer Use could not determine the current browser URL with enough confidence to enforce policy. Stopped all live UI actions. Static previews are produced only by Flutter's test renderer.
- Rechecked hosted project after user's authorization: same permission error, so no hosted changes or actual test accounts were created.

- Tasks 1–4: local implementation complete. Independent review findings fixed with regressions; no deferred code findings. Hosted activation remains explicitly blocked, with concrete setup in HANDOFF.md.
- Visual QA: Flutter test renderer produced five images; login/signup/community/desktop layouts inspected. Button typography now inherits common Material theme. No live browser or physical-device visual claim.
