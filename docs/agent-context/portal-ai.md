# Portal clinical AI

Use this brief for therapist-facing AI. Patient Moody uses the [Flutter features brief](mobile-features.md).

1. Start in `web/app/ai-assistant/page.tsx` for session notes, action items and progress report UI. `web/app/reports/page.tsx` also presents progress reports. `web/lib/hooks.ts` and `web/lib/api.ts` submit requests and poll task status. `web/lib/task-status.ts` has display/status helpers.
2. `web/backend/app/api/ai.py` owns document text extraction, request validation, therapist/resource checks, task submission and status responses. Queued paths are `/api/ai/summarize`, `/api/ai/extract-items` and `/api/ai/progress-report`. Poll `/api/ai/task-status/{task_id}`.
3. `web/backend/app/tasks.py` runs Celery jobs using Redis for the broker and result backend. `web/backend/app/ai.py` sends the provider requests using OpenRouter and reads `OPENROUTER_API_KEY`. Use code and config for the active provider setup.
4. `get_progress_report_sources` in `web/backend/app/db.py` combines linked mobile moods and journals with clinical notes, appointments and summaries. Preserve the historical collection spelling `clincal_summaries` and both summary identity fields `patientID` and `firebasePatientId` when touching those reads or writes.

Run the FastAPI app and `celery -A app.tasks:celery_app worker --loglevel=INFO --pool=solo` from `web/backend/` with Redis configured for local end-to-end work. Focus tests in `web/backend/app/test_ai_documents.py`, `test_progress_report_sources.py`, and `test_security_and_integrations.py`, plus the page tests in `web/app/ai-assistant/` and `web/app/reports/`. Use the checked-in synthetic inputs under `web/test-data/ai/` for development.
