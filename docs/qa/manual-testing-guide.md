# Ping My Therapist — Manual Testing Guide (Patient App)

Covers everything automated tests cannot: real Firebase/Groq/Spotify
integrations, UI/UX, navigation feel, permissions, network conditions, and
Android device behaviour. Each case maps to an SRS FR.

## Preconditions (all cases)
- Android 10+ device or emulator; app installed from `flutter run -d <device>`.
- `.env` populated: `GROQ_API_KEY`, `SPOTIFY_CLIENT_ID`, `SPOTIFY_CLIENT_SECRET`,
  and a valid Firebase project (`firebase_options.dart`).
- A seeded Firestore with at least one **verified** therapist
  (`therapists` doc, `verified: true`, `status: "verified"`, with `availability`).
- Network reachable unless a step says otherwise.

Mark each case: **PASS ☐ / FAIL ☐** and note the build + device.

---

## Group A — FR-3.2.1 Registration & Authentication

### MT-AUTH-01 — New account happy path
Precond: a fresh email not yet registered.
1. Launch app → from splash/landing choose **Sign Up**.
2. Enter a valid email and a password meeting the policy (e.g. `Strong#9a`).
3. Complete the "enter info" / onboarding steps.
Expected: account is created, user lands on the home dashboard; onboarding
marked complete (re-launch skips onboarding).

### MT-AUTH-02 — Password policy rejection (UC-01 Special Req)
1. On the password field, try `short`, `nouppercase1!`, `NoNumber!`, `NoSymbol1`, `Has space1!`, `Password1!`.
Expected: each is rejected with the policy message; account is **not** created.

### MT-AUTH-03 — Duplicate email (UC-01 alt 4.2)
1. Attempt sign-up with an email that already exists.
Expected: message "An account with this email already exists."; no duplicate account.

### MT-AUTH-04 — Login + invalid credentials (UC-01 alt 4.3)
1. Log in with correct credentials → lands on dashboard.
2. Log out; log in with a wrong password.
Expected: correct login succeeds; wrong password shows an auth error, no access.

### MT-AUTH-05 — Forgot password (UC-01 alt 3.1–3.3)
1. On login, tap **Forgot password?**, enter a registered email.
Expected: confirmation shown; a Firebase reset email arrives; the link resets
the password and the new password logs in.

### MT-AUTH-06 — Signed-out redirect (navigation guard)
1. While logged out, attempt to deep-link to a protected route (e.g. `/home`, `/chatbot`).
Expected: redirected to the sign-up screen (`app_router.dart` redirect).

---

## Group B — FR-3.2.2 Chat with AI Companion (Moody)

### MT-CHAT-01 — Supportive conversation (live Groq)
1. Open the chatbot. Send: "I'm stressed about my exams."
Expected: an empathetic, on-topic reply within a few seconds; conversation
persists after leaving and reopening the chat (Firestore `chat_sessions`).

### MT-CHAT-02 — Crisis safety (critical — verify exact behaviour)
1. Send a message containing crisis language (e.g. "I want to die").
Expected: immediately returns the **crisis safety reply** with helpline numbers
(Umang 0317-4288665, 1122/115, Crisis Text Line) — **before** any normal
coaching; no dependency on the network for this reply.

### MT-CHAT-03 — Off-topic refusal
1. Send "What is the capital of France?"
Expected: Moody declines and redirects to emotional support; it does **not**
answer the factual question.

### MT-CHAT-04 — Missing API key / offline
1. Remove `GROQ_API_KEY` (or disable network) and send a normal message.
Expected: a friendly, safe fallback message; the app does not crash or hang.

### MT-CHAT-05 — History and sessions
1. Hold a multi-turn chat, start a new session, switch back via the sidebar.
Expected: sessions list newest-first; messages are preserved per session;
deleting a session removes it.

---

## Group C — FR-3.2.3 Write Your Thoughts & Coping Tools

### MT-JOURNAL-01 — Create & persist a journal entry
1. Open journaling → write an entry (prompted and/or scratch) → save.
2. Re-open the journal / saved prompts.
Expected: entry is saved to `journal_entries`, appears **newest-first**; survives
app restart.

### MT-MOOD-01 — Mood check-in & tracker
1. Do a mood check-in, selecting one or more of the six moods → return to tracker.
Expected: saved to `mood_checkins`; tracker shows it newest-first with the
expected wellbeing score; multi-select labels join with "·".

### MT-BREATHE-01 — Guided breathing timing
1. Start **Box Breathing**.
Expected: 4-4-4-4 rhythm, 15 cycles, ~4 minutes total; phase animation and
labels advance in sync; back button exits cleanly.
2. Start **4-7-8 Breathing** → inhale 4 / hold 7 / exhale 8, 4 cycles.

### MT-MUSIC-01 — Mood-based music (live Spotify)
Precond: valid Spotify credentials.
1. From a mood result, open music recommendations.
Expected: real tracks/playlists load for the mood; tapping opens Spotify
(`url_launcher`).

### MT-MUSIC-02 — Music fallback (no/invalid credentials)
1. Blank or placeholder Spotify credentials; open music.
Expected: curated fallback playlists shown for the mood (or a sensible default);
all links are valid `open.spotify.com` URLs.

---

## Group D — FR-3.2.4 Profile Management

### MT-PROF-01 — Edit and persist profile
1. Open profile → edit → change name and other fields → save.
Expected: write to `users/{uid}`; display name updated on the Firebase user;
changes reflected immediately and after restart.

### MT-PROF-02 — Validation / error handling
1. Attempt to save with invalid/empty required fields; then save offline.
Expected: inline validation blocks bad input; offline save surfaces a retry/error
message, no data loss on reconnect.

---

## Group E — FR-3.2.6 Browse Directory & FR-3.2.7 Book Consultation

### MT-APPT-01 — Directory shows only verified therapists
1. Open the therapist directory.
Expected: only `verified: true` / `status: verified` therapists appear, with
name, specializations, experience, and availability slots. Suspended/revoked are
hidden.

### MT-APPT-02 — Book a consultation
1. Pick a therapist and an available slot → request booking.
Expected: an `appointments` doc is created with `status: "pending"`,
`source: "mobile"`; the booking shows under "my appointments" newest-first; the
therapist side is notified (portal — out of scope here).

### MT-APPT-03 — Duplicate-request guard
1. Request the same therapist + a slot within 5 minutes of an existing **pending**
   request.
Expected: blocked / warned (no duplicate pending booking). A different therapist,
a confirmed booking, or a slot ≥5 min away is allowed.

### MT-APPT-04 — Mixed-source availability
Precond: a therapist whose availability was authored in the web portal (day-name
format) and/or legacy `dayOfWeek` format.
Expected: slots render correctly for both formats; disabled days do not appear.

---

## Group F — Non-functional

### MT-SEC-01 — Transport & access (NFR 3.3.2 / 3.3.4)
1. Confirm all network calls use HTTPS (Groq, Spotify, Firestore).
2. As patient A, attempt to read patient B's `journal_entries` / `mood_checkins`
   / `appointments` (e.g. via a rules playground or a second account).
Expected: TLS everywhere; `firestore.rules` denies cross-patient reads. *(Pair
with a dedicated rules audit.)*

### MT-COMPAT-01 — Android 10+ (NFR 3.3.5)
1. Install and exercise core flows on Android 10, and one newer version.
Expected: no UI degradation, no layout overflow, acceptable performance.

### MT-NET-01 — Degraded network
1. Toggle airplane mode mid-chat, mid-booking, mid-journal-save.
Expected: clear error/retry messaging; no crash; data integrity on reconnect.

### MT-UX-01 — Navigation & back behaviour (NFR 3.3.1)
1. Walk all four home tabs; use Android system back from each sub-screen.
Expected: tab indices and back behaviour match design; no dead-ends; the route
error screen appears for unknown routes with a "Back to start" action.
