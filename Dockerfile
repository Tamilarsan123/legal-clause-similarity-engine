# Deploy the bundled ClauseLens model. The local Python launcher stays unchanged.
FROM python:3.12-slim
WORKDIR /app
ENV PYTHONDONTWRITEBYTECODE=1 PYTHONUNBUFFERED=1
RUN python -m pip install --no-cache-dir "Flask>=3.1,<4" "gunicorn>=23,<30"

COPY --chmod=0444 ClauseLens.py /app/ClauseLens.py
COPY <<'PY' /app/web.py
import base64
import json
import zlib

from flask import Flask, Response, request
from werkzeug.exceptions import BadRequest, RequestEntityTooLarge
import ClauseLens as engine

app = Flask(__name__, static_folder=None)
app.config["MAX_CONTENT_LENGTH"] = 160000
index = engine.Index(base64.b64decode(engine.BUNDLE))
info = dict(index.info, preview=True, custom=False, retrained=False)
page = engine.PAGE.replace("__INFO__", json.dumps(info).replace("<", r"\u003c"))
page = page.replace("Private preview · Use sample text for testing",
                    "Public demo · Use sample text only")
page = page.replace("This preview sends text to the private preview server.",
                    "Your text is sent to a public Railway service. Do not submit confidential information.")
assets = {
    "inter.woff2": (base64.b64decode(engine.INTER), "font/woff2"),
    "serif.woff2": (base64.b64decode(engine.SERIF), "font/woff2"),
    "court.svg": (zlib.decompress(base64.b64decode(engine.COURT)), "image/svg+xml"),
    "licenses.txt": (engine.LICENSES, "text/plain"),
}

@app.after_request
def headers(response):
    response.headers["Cache-Control"] = "no-store"
    response.headers["X-Content-Type-Options"] = "nosniff"
    response.headers["Referrer-Policy"] = "no-referrer"
    response.headers["Content-Security-Policy"] = (
        "default-src 'none'; script-src 'unsafe-inline'; style-src 'unsafe-inline'; "
        "img-src 'self' data:; font-src 'self'; connect-src 'self'; "
        "base-uri 'none'; form-action 'none'; frame-ancestors 'none'"
    )
    return response

@app.get("/")
def home():
    return Response(page, mimetype="text/html")

@app.get("/health")
def health():
    return {"status": "ok", "clauses": len(index.rows), "model": index.name}

@app.get("/<filename>")
def asset(filename):
    if filename not in assets:
        return {"error": "File not found."}, 404
    data, mime = assets[filename]
    return Response(data, mimetype=mime)

@app.post("/api")
def query():
    if not request.is_json or request.headers.get("X-ClauseLens") != "1":
        return {"error": "Expected a ClauseLens JSON request."}, 400
    try:
        return index.run(request.get_json())
    except RequestEntityTooLarge:
        return {"error": "Please use a shorter clause."}, 413
    except (BadRequest, RecursionError):
        return {"error": "Invalid request."}, 400
    except ValueError as exc:
        return {"error": str(exc)}, 400
PY

RUN mkdir /home/clauselens && chown 65532:65532 /home/clauselens
ENV HOME=/home/clauselens
USER 65532:65532
EXPOSE 8080
CMD ["sh", "-c", "exec gunicorn --bind 0.0.0.0:${PORT:-8080} --workers 1 --threads 4 --timeout 90 web:app"]
