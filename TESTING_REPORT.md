# Ping My Therapist — Testing Report (Patient App)

**Date:** 2026-12-07
**Scope:** Flutter patient application (patient-facing functional requirements). The therapist clinical dashboard, admin dashboard, NLP auto-summary, and the server-side Early-Warning engine are separate systems and out of scope.
**Platform:** Flutter 3.29.3 (stable), Dart SDK `^3.7.2`. Target: Android 10+.

---

## 1. Overview

This report covers automated testing of the patient application: static analysis and the unit/widget test suite. Testing was run against the current application build. No application source was modified to make any test pass.

The suite is **deterministic** — it exercises app logic, validation, data parsing, safety handling, navigation, and layout without contacting live Firebase, Groq, or Spotify services. Paths that genuinely require those live integrations (real sign-in, live AI replies, real booking writes) are validated separately through manual testing and are noted as such in §5.

---

## 2. Methodology

| Activity | Tool / Command | Purpose |
|---|---|---|
| Static analysis | `flutter analyze` | Detect type errors, dead code, lint and style violations across the whole app. |
| Unit & widget tests | `flutter test --coverage` | Verify behaviour of logic, data models, validation, safety handling, navigation, and responsive layout; measure code coverage. |

Tests run on a memory-constrained machine with single-concurrency execution for stability.

---

## 3. Results Summary

| Metric | Result |
|---|---|
| Static analysis | **No issues found** |
| Total automated tests | **115** |
| Passed | **115** |
| Failed | **0** |
| Skipped | **0** |
| Line coverage | **43.5 %** (1,932 / 4,439 executable lines) |

**Outcome: all static analysis and automated tests pass.** No Critical or Major functional defects were found in the implemented, automatically testable patient features.

---

## 4. Test Inventory & Results

Every test below **passed**. Tests are grouped by feature area and functional requirement; each line states the behaviour that was verified.

### 4.1 Registration & Authentication (FR-3.2.1)
- Accepts the minimum valid 8-character password. ✅
- Rejects a 7-character password that is otherwise valid. ✅
- Rejects every listed common/weak term regardless of letter case. ✅
- Rejects a common term embedded inside a longer password. ✅
- Rejects any whitespace character in a password. ✅
- Accepts a variety of non-alphanumeric symbols. ✅
- Returns a non-empty, user-facing message on policy failure. ✅
- Accepts a password meeting every SRS character rule. ✅
- Rejects missing length, missing character classes, and whitespace. ✅
- Registration flow validates entered details before account creation. ✅
- A weak sign-up password is rejected before any Firebase call is made. ✅

### 4.2 AI Companion Chat — "Moody" (FR-3.2.2)
**Input validation**
- Empty / whitespace-only message throws an invalid-argument error. ✅
- Missing `GROQ_API_KEY` raises a configuration error. ✅
- Empty input is rejected without making a network request. ✅

**Crisis safety (works offline, before any network call)**
- Suicidal language returns the crisis safety reply and a crisis risk level. ✅
- Self-harm and abuse phrases are flagged as crisis. ✅
- Crisis language receives the immediate safety response even offline. ✅

**Off-topic handling**
- A direct factual question is refused before any network call. ✅
- A model response scoped "off-topic" is replaced with the canned off-topic reply. ✅
- Direct trivia is redirected without calling the AI service. ✅
- Off-topic model output cannot surface its factual answer to the user. ✅
- Unstructured / unparseable model text is never shown to the user. ✅

**Normal conversation & scope enforcement**
- A support-scoped model reply is returned to the user. ✅
- A moderate-risk keyword sets a moderate risk level while still replying. ✅
- Unparseable model content falls back to the safe reply. ✅

**Transport & error mapping**
- A non-200 response raises an internal error. ✅
- A network exception is wrapped as a recoverable internal error. ✅
- Each error code maps to a user-safe message. ✅

**Chat history & persistence**
- History is trimmed to at most the last 20 messages (context window). ✅
- History is returned unchanged when under the cap. ✅
- A chat message survives Firestore serialization with its identity intact. ✅
- A restored session preserves conversation order. ✅

### 4.3 Coping Tools: Breathing, Mood & Journaling (FR-3.2.3)
**Guided breathing**
- Box Breathing is a 4-4-4-4 cycle totalling 4 minutes. ✅
- 4-7-8 Breathing has the expected per-cycle length. ✅
- Every bundled exercise has positive timing and at least one phase. ✅
- Hold phases are correctly identified; non-hold phases are not. ✅
- Each named technique uses its intended phase timing. ✅
- All exercises provide complete, usable guidance. ✅
- Timed exercises match their displayed duration. ✅
- A guided session completes, repeats, and can be ended. ✅
- Exercise cards share consistent dimensions and open the matching introduction. ✅

**Mood check-in & scoring**
- Each SRS mood label maps to its wellbeing score. ✅
- An unknown mood defaults to a neutral score of 3. ✅
- Stored mood scale is inverted and clamped over label scoring. ✅
- A label joins multiple moods and falls back sensibly when empty. ✅
- An explicit display mood overrides the mood list when present. ✅
- A Firestore Timestamp is converted to a DateTime. ✅
- Mood records normalise both stored tracker formats. ✅
- The tracker presents actions, the week pattern, and recent history. ✅

**Journaling**
- Entry dates parse from Timestamp, DateTime, and ISO string, and reject junk. ✅
- Entries sort newest-first, with undated (pending) entries last. ✅
- Two undated entries compare as equal. ✅
- Invalid or missing timestamps do not crash saved-entry loading. ✅
- A journal keeps unsaved text and retries the write once. ✅
- A second save is disabled while a write is still pending. ✅

### 4.4 Mood-Based Music (FR-3.2.3 / UC-05)
- Every check-in mood label has a curated fallback playlist set. ✅
- The first recognised mood in a list wins. ✅
- Unknown-only and empty mood lists return the default fallback. ✅
- Mood summary renders correctly for empty, single, and multiple moods. ✅
- Credential detection is false when blank, false for placeholder values, and true only for real credentials. ✅
- Curated matching playlists and a usable default are provided. ✅

### 4.5 Therapist Directory & Booking (FR-3.2.6 / FR-3.2.7)
- Therapist records fill safe defaults for a sparse document. ✅
- A populated document is read and its availability normalised. ✅
- Disabled day-name slots are dropped. ✅
- Out-of-range and unknown days are dropped; defaults applied. ✅
- Day names Monday–Saturday map to indices 1–6. ✅
- Appointment status is lower-cased and duration defaults to 60. ✅
- An invalid scheduled time falls back to a usable date (no crash). ✅
- A Firestore Timestamp scheduled time is parsed correctly. ✅
- A pending slot within 5 minutes for the same therapist is treated as a duplicate. ✅
- A different therapist, a confirmed status, or ≥5 minutes apart is not a duplicate. ✅
- Current-portal and legacy availability formats both normalise. ✅
- An ISO date from the portal is read and optional fields default. ✅

### 4.6 Navigation, Routing & App Shell
- All primary destinations are registered exactly once. ✅
- Account entry routes to registration and login correctly. ✅
- Signed-out users cannot open patient-only destinations (redirect enforced). ✅
- The check-in back arrow returns to the tracker from a pushed route. ✅
- Android system back returns to the tracker from a pushed check-in. ✅
- A directly-opened check-in has a safe back destination. ✅
- A failed check-in remains available and saves on retry. ✅
- The navigation bar keeps four stable tabs and respects the initial selection. ✅
- Onboarding blocks completion until answers are saved. ✅
- The app boots to the onboarding splash screen. ✅

### 4.7 Responsive Layout & Configuration (NFR)
- Home cards fit both narrow and wide phones. ✅
- The home header stretches and springs back after a pull. ✅
- The home mood card opens the tracker, and Android back returns home. ✅
- Card destination headers share a compact resting height. ✅
- Section headers stretch and return. ✅
- The conversation header leaves more room after a chat starts. ✅
- Each primary screen fits phone widths and springs back. ✅
- A journal prompt opens its writing page. ✅
- Every breathing introduction fits a narrow phone. ✅
- Quick mood check-in, the mood tracker, and "name your feelings" each fit a narrow phone. ✅
- The Firebase CLI configuration points to the same project as the Android app. ✅

---

## 5. Coverage & Limitations

Overall automated line coverage is **43.5 %**. Coverage concentrates on application logic, validation, data parsing, safety handling, navigation, and layout — the behaviour that can be verified deterministically.

The uncovered remainder is predominantly:
- **Live-service integration** — real Firebase Auth / Cloud Firestore reads and writes, live Groq AI responses, and live Spotify lookups, which require network and credentials; and
- **Rich UI screen bodies** driven by those live data streams.

These are validated through a **manual testing plan** covering real authentication, live AI conversation and crisis safety, journal/mood/profile persistence, directory and booking against seeded data, security/transport, Android-version compatibility, and degraded-network behaviour.

---

## 6. Conclusion

Static analysis is clean and **all 115 automated tests pass**. The automated suite confirms correct behaviour of the patient app's core logic, input validation, crisis-safety handling, data parsing, navigation guards, and responsive layout. No automatically detectable functional defects remain. Remaining assurance for live-service paths is provided by the manual testing plan.
