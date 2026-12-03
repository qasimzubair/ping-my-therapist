# Portal frontend

Paths are relative to `web/`, which has its own Git checkout. Use [Portal backend](portal-backend.md) when changing endpoint behavior and [Firebase contracts](firebase-contracts.md) when changing mobile-facing records.

- Next.js App Router with React, TypeScript and Tailwind. `app/layout.tsx` mounts `AuthProvider` from `app/providers.tsx`. Routes wrap protected content in `app/protected-route.tsx` and typically use `components/portal-shell.tsx` with the role-aware sidebar and topbar.
- `app/(auth)/` owns login, registration and password reset. Firebase initializes in `lib/firebase.ts`. Login and the provider resolve backend access status with Firebase ID tokens. The provider falls back to token claims when access lookup fails. `ProtectedRoute` enforces allowed roles and therapist verification and uses `lib/auth-session.ts` for sign-out on login redirects.
- Most data flows from page → `lib/hooks.ts` → `lib/api.ts` → FastAPI. The hooks share query results, polling and invalidation. Keep identity and query parameters in cache scope and invalidate the affected queries after writes. The API client adds bearer tokens and maps FastAPI error detail. Auth and settings also make direct requests, so trace the page when changing those contracts.

| Task | Open |
| --- | --- |
| Dashboard or risk queue | `app/dashboard/page.tsx`, `components/dashboard/`, `lib/dashboard-stats.ts`, `lib/risk-sort.ts`. Dashboard stats preserve unavailable source counts as null. |
| Patient list, detail, linking or mood | `app/patients/page.tsx`, `app/patients/[id]/page.tsx`, `lib/patient-mapping.ts`, `components/patient/mood-analytics.tsx`. |
| Appointments, services and settings | `app/appointments/`, `app/services/`, `app/settings/`, `lib/availability.ts`, `lib/profile-update.ts`. Profile saves send changed fields. |
| Admin and notifications | `app/admin/{dashboard,therapists,settings}/`, `app/notifications/`, `components/status-badges.tsx`. |
| Clinical AI and reports | `app/ai-assistant/`, `app/reports/`, `lib/task-status.ts` and the [Portal AI brief](portal-ai.md). |

Use the Node 22 environment pinned by CI. From `web/`, CI runs `npm ci`, `npm run lint`, `npx tsc --noEmit` and `npm run test:coverage`. For targeted tests use `npm run test -- <path>`. Tests live alongside routes, components and helpers. Check `vitest.config.ts`, `vitest.setup.ts` and `test-utils/msw.ts` for the jsdom and mocked-network seams. See `docs/TEST_REPORT.md` and `docs/manual-tests.csv` for existing coverage and manual cases.
