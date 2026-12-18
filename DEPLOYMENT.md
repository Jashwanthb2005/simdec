# SimDec deployment

The public Node service serves the compiled React SPA and API together. A private Python model service serves inference on port 8000 and a fresh MongoDB instance stores accounts and shipments. Do not reuse any formerly committed credentials.

- App: repository root Dockerfile; `NODE_ENV=production`, secure `JWT_SECRET`, `MONGO_URI`, and private `MODEL_SERVICE_URL`.
- Model: root directory `/model_service`, Dockerfile, port 8000, health check `/health`. Optional new Mapbox and EIA API keys are injected as variables.
- Public accounts start as operators. Administrator, manager and analyst roles must be assigned by a trusted administrator. The demo is not a multi-tenant production system.
- Inference may use cached or synthetic estimates when live data isn't available. The retraining endpoint is a placeholder, and email requires credentials.
- Rotate any previously committed credentials; deleting files from a new commit does not remove old Git history.
