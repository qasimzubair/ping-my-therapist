# Flutter patient features

Paths below are relative to `lib/features/` unless indicated. App-level navigation starts in [Flutter app and account](mobile-app.md). Storage changes also need [Firebase contracts](firebase-contracts.md).

| Feature | Read first | Key behavior and test in `test/` |
| --- | --- | --- |
| Mood | `mood/mood_tracker_screen.dart`, `mood_checkin_screen.dart`, `name_what_you_feel_screen.dart` in the mood folder | Tracker streams patient records, accepts both formats and converts the detailed stored scale to a wellbeing score. Quick and detailed flows await the save. Check back behavior and retry in `mood_checkin_navigation_test.dart` and normalization in `mood_tracker_test.dart`. |
| Journal | `journal/journaling_screen.dart`, `journal_entry_screen.dart`, `journal_scratch_entry_screen.dart`, `saved_prompts_screen.dart` in the journal folder | Editors share `JournalEditorLayout`, block repeat saves and retain text on a failed write. Saved entries filter by patient UID and sort locally, including pending or missing timestamps. Use `journal_entries_test.dart` and `journal_save_persistence_test.dart`. |
| Breathing | `breathing/breathing_exercises_screen.dart`, `guided_breathing_screen.dart` in the breathing folder | Catalog, phase definitions, intro and timed session live together in guided breathing. Follow the selection → intro → session path and cover pause, completion and repetition with `breathing_exercises_test.dart`. |
| Moody chat | `chat/chatbot_screen.dart`, `chat_session_service.dart`, `moody_chatbot_service.dart` in the chat folder | First send creates a session. Failed user-message writes restore the draft. Failed reply writes offer a save retry. The active Groq service does local crisis and scope handling, bounds history and validates the structured model reply. Use `chat_persistence_test.dart` and `moody_chatbot_service_test.dart`. |
| Music | `music/music_recommendation_screen.dart`, `spotify_service.dart` in the music folder | The screen derives suggestions from saved moods. The service uses Spotify when configured and curated playlists as fallback. Links open through `url_launcher`. See `functional_requirements_test.dart`. |
| Bookings | `appointments/appointment_screen.dart`, `appointment_service.dart` in the appointments folder | The screen contains Find Therapist, My Bookings, therapist detail and the booking sheet. The service reads verified therapists, normalizes availability and dates, checks same-therapist pending slots within five minutes, and awaits booking creation. See `functional_requirements_test.dart`. |

`chat/chatbot.dart` still supplies the message model, history trimming and profile greeting with `user_data_service.dart`. Its legacy RunPod request path has no active screen caller. `functions/index.js` exposes the separately deployed Firebase callable `chatWithMoody`. The active Flutter reply path uses `MoodyChatbotService` directly.

Shared UI behavior is covered by `test/wellness_ui_test.dart`. Drafts held in widget state are lost when the process ends. The [persistence audit](../persistence-audit.md) lists live save/reopen and portal checks.
