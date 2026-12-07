# Sensitive Patient Data: Encryption & Access Control

**Requirement:** SRS NFR 3.3.2 (Data Security) — "All sensitive information must be
encrypted using AES-256 encryption for data at rest and TLS 1.3 for data in transit" —
and NFR 3.3.4 (Privacy) — "strict Role-Based Access Control (RBAC), ensuring patients
can only access their own profiles and therapists can only view explicitly assigned
patient records."

**Status:** Satisfied by the Cloud Firestore platform plus deployed Security Rules.
No change to application behaviour.

---

## 1. What counts as sensitive patient data

| Data | Firestore collection | Written by | Read by |
|------|----------------------|------------|---------|
| Journal entries ("Write Your Thoughts") | `journal_entries` | Patient (mobile app) | Patient, assigned therapist, admin |
| Mood check-ins | `mood_checkins` | Patient (mobile app) | Patient, assigned therapist, admin |
| Chat with AI companion | `chat_sessions` | Patient (mobile app) | Patient, admin |
| Onboarding responses | `onboarding_responses` | Patient (mobile app) | Patient, assigned therapist, admin |
| Profile / PII | `users` | Patient | Patient, assigned therapist, admin |

The journal and mood records are **clinical data that the assigned therapist is meant to
read** through the web portal (`web/backend/app/api/patients.py`). That read access is a
functional requirement, not a leak, and it shapes the encryption design below.

## 2. How the requirement is met

### 2.1 Encryption at rest — AES-256

Cloud Firestore encrypts **all** stored data on disk by default, using AES-256 with
Google-managed keys. This applies to every collection above with no application code
required. Reference: Google Cloud "Encryption at rest" documentation — Firestore data is
encrypted before it is written to disk.

### 2.2 Encryption in transit — TLS

All traffic between the mobile app (Firestore SDK) and Firestore travels over TLS; Google
front-end endpoints negotiate up to TLS 1.3. No data is sent over an unencrypted channel.

### 2.3 Access control — RBAC via Security Rules

`firestore.rules` enforces least-privilege reads and writes per collection. For journal
entries (`firestore.rules`, `match /journal_entries/{entryId}`):

- **Read:** the owning patient (`resource.data.userId == request.auth.uid`), **or** an
  admin, **or** a therapist **only** when that therapist is the patient's linked therapist
  (`users/{userId}.therapistUid == request.auth.uid`).
- **Create:** the owning patient only.
- **Update / delete:** admin only — entries are immutable after creation.

`chat_sessions`, `onboarding_responses`, and `users` carry equivalent owner + linked-therapist
+ admin rules. This directly implements NFR 3.3.4: a patient reaches only their own records,
and a therapist reaches only patients explicitly linked to them.

## 3. Why not application-level field encryption

An alternative is to encrypt each field (e.g. `journal_entries.entry`) inside the app with a
key held on the device. This was **considered and rejected** because:

- The assigned therapist must read journal and mood data through the web portal for clinical
  review. A device-held key would leave the portal with ciphertext it cannot decrypt,
  breaking the therapist dashboard and the therapist-review requirement.
- Making both the mobile app and the portal share one symmetric key means that key must be
  embedded in the mobile build, where it is extractable from the APK. That weakens the scheme
  to little more than obfuscation while adding key-management and key-rotation risk.

For data that is deliberately shared between patient and therapist, **platform encryption at
rest + TLS in transit + strict RBAC** is the appropriate and defensible control. It encrypts
the data at rest and in transit exactly as NFR 3.3.2 requires, without disabling the clinical
access the product depends on.

## 4. Verification

- Rules are wired to the project: `firebase.json` → `"firestore": { "rules": "firestore.rules" }`,
  project `pingmytherapist` (`.firebaserc`).
- To confirm the live rules match this file, deploy them (idempotent if already current):

  ```sh
  firebase deploy --only firestore:rules
  ```

- Or inspect them in the Firebase console: **Firestore Database → Rules** for project
  `pingmytherapist`. The published ruleset should match `firestore.rules` in this repo.

## 5. Optional future hardening (not required by the SRS)

- **Customer-Managed Encryption Keys (CMEK)** on Firestore, so encryption keys are controlled
  by the project owner rather than Google-managed.
- **Summary-only therapist view:** store the raw journal encrypted/patient-only and surface the
  therapist only a derived emotional-pattern summary. Stronger privacy, but a larger change
  (on-device analysis + a new insights collection + a portal dashboard rewrite).
