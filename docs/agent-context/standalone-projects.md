# Standalone projects

## Hugging Face inference wrapper

`wrapper/` is a separate Git repository. `wrapper/app.py` is the FastAPI entry and `wrapper/main.py` re-exports `app` for Render compatibility.

- `GET /` identifies the service. `GET /health` checks the wrapper process.
- `POST /predict` accepts nonempty `inputs` and optional `parameters`. It forwards JSON to `HF_API_URL` using `HF_TOKEN` and `HF_REQUEST_TIMEOUT`. The wrapper returns the upstream JSON response or maps missing config and upstream failures to HTTP errors.
- See `wrapper/requirements.txt`, `wrapper/render.yaml` and `wrapper/README.md` for setup. The Flutter Moody and portal clinical AI paths run through their own services.

## Figma reference prototype

`Redesign Existing Screens/` is a standalone Vite/React prototype tracked by the parent repository. `src/main.tsx` mounts `src/app/App.tsx`, which switches a local screen state through splash, signup, details and three onboarding questions. The active reference components are `src/app/components/*Polished.tsx`. `src/imports/` stores Figma exports and alternates. `src/styles/`, `ATTRIBUTIONS.md` and `guidelines/` supply design context.

The directory’s README documents its local preview. Use the prototype as a design reference for a Flutter task and keep patient-app changes in the active Flutter feature. The ignored `all-screens/` directory is a historical Flutter snapshot.
