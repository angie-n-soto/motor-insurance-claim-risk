# Same Python as local training, so the pickled model loads identically.
FROM python:3.14-slim

# Run as a normal user instead of root, which is safer.
RUN useradd -m -u 1000 user
USER user
ENV PATH="/home/user/.local/bin:$PATH" \
    PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    MPLCONFIGDIR=/tmp/matplotlib
WORKDIR /home/user/app

# Copy requirements first: Docker caches each step, so code edits don't
# trigger a slow reinstall of every library.
COPY --chown=user requirements-api.txt .
RUN pip install --no-cache-dir --user -r requirements-api.txt

COPY --chown=user src/ src/
COPY --chown=user dashboards/screenshots/ dashboards/screenshots/
COPY --chown=user models/claim_model.joblib models/score_percentiles.json models/

# Hosts tell the app which port to listen on through $PORT (Render sets it);
# fall back to 7860 when it isn't set. The shell form of CMD
# is needed so ${PORT} gets expanded.
EXPOSE 7860
CMD uvicorn src.api:app --host 0.0.0.0 --port ${PORT:-7860}
