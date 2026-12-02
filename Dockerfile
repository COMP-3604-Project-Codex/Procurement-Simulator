# 1. BASE IMAGE: start from a ready-made Linux with Python installed.
#    "slim" = small version without extras. Match this to your .python-version file.
FROM python:3.11-slim

# 2. SETTINGS: no .pyc clutter, and print logs immediately so `docker logs` works.
ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

# 3. WORKING FOLDER: every command after this runs inside /app in the image.
WORKDIR /app

# 4. DEPENDENCIES FIRST: copy only requirements.txt and install.
#    Docker caches each step. If requirements.txt hasn't changed, this slow step
#    is skipped on later builds even when your code changed.
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

RUN python -c "from gevent import monkey; monkey.patch_all()"

# 5. YOUR CODE: copied after the install so code edits don't redo step 4.
COPY . .

# 6. SAFER USER: don't run the app as root inside the container.
RUN useradd --create-home appuser && chown -R appuser /app
USER appuser

# 7. PORT NOTE: documentation only. Must match `bind` in gunicorn_config.py.
EXPOSE 8080

# 8. START COMMAND: what runs when the container starts.
CMD ["gunicorn", "-c", "gunicorn_config.py", "wsgi:app"]