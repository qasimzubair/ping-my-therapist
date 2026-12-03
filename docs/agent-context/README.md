# Agent context index

Read [workspace instructions](../../AGENTS.md), then open the brief that matches the task and the source files it points to. For an API or Firestore contract change, add the brief for the other side of the contract. Keep repo-specific Git commands rooted in the repo being changed.

| Task | Brief | Start in |
| --- | --- | --- |
| Flutter startup, sign-in, registration, onboarding, profile, navigation, or native setup | [Flutter app and account](mobile-app.md) | `lib/core/router/` or `lib/features/account/` |
| Flutter mood, journaling, breathing, Moody chat, music, or bookings | [Flutter features](mobile-features.md) | `lib/features/<feature>/` |
| Therapist or admin UI, hooks, auth state, or web tests | [Portal frontend](portal-frontend.md) | `web/app/<route>/` or `web/lib/` |
| FastAPI endpoints, permissions, Firestore DAO, or uploads | [Portal backend](portal-backend.md) | `web/backend/app/api/` |
| Portal clinical summaries, action items, progress reports, or task polling | [Portal AI](portal-ai.md) | `web/backend/app/api/ai.py` |
| Patient linking, shared records, appointment compatibility, or Firestore rules | [Shared Firebase contracts](firebase-contracts.md) | `firestore.rules` and the affected writer and reader |
| Hugging Face wrapper or Figma reference prototype | [Standalone projects](standalone-projects.md) | `wrapper/app.py` or `Redesign Existing Screens/src/app/App.tsx` |

Example prompt: “Fix portal appointment status display. Read `docs/agent-context/portal-frontend.md` and the Appointments section of `docs/agent-context/firebase-contracts.md`, then trace the existing tests.”

Reviewed at Flutter `8296ac2`, web `90b9364`, and wrapper `3b79d83`. Source, tests, and repo configuration take precedence as those projects evolve. The context lives in the parent repository. Keep paths and contracts current when changing the corresponding code.
