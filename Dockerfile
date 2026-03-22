# ============================================================
# Multi-stage Dockerfile
# ============================================================
# Stage 1: Install dependencies (cached layer)
# Stage 2: Copy app and run with minimal image
# ============================================================

# ----- Stage 1: Dependencies -----
FROM python:3.12-slim AS builder

WORKDIR /build
COPY app/requirements.txt .
RUN pip install --no-cache-dir --prefix=/install -r requirements.txt

# ----- Stage 2: Runtime -----
FROM python:3.12-slim

# Security: run as non-root user
RUN groupadd -r appuser && useradd -r -g appuser appuser

WORKDIR /app

# Copy installed dependencies from builder stage
COPY --from=builder /install /usr/local

# Copy application code
COPY app/ .

# Environment variables (can be overridden at runtime)
ENV PORT=8080
ENV ENVIRONMENT=production
ENV APP_VERSION=1.0.0

# Expose the port
EXPOSE 8080

# Switch to non-root user
USER appuser

# Health check - ACI and Docker both use this
HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
    CMD python -c "import urllib.request; urllib.request.urlopen('http://localhost:8080/health')" || exit 1

# Run with gunicorn (production WSGI server)
CMD ["gunicorn", "--bind", "0.0.0.0:8080", "--workers", "2", "--timeout", "120", "app:app"]
