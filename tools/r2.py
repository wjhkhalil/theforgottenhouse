#!/usr/bin/env python3
"""Minimal Cloudflare R2 client (S3 SigV4, stdlib only).

Usage:
  python3 tools/r2.py ls [prefix]
  python3 tools/r2.py put <local-file> <key> [content-type]
  python3 tools/r2.py head <key>
  python3 tools/r2.py rm <key>

Credentials are read from .env (R2_ACCOUNT_ID, R2_ACCESS_KEY_ID,
R2_SECRET_ACCESS_KEY, R2_BUCKET, R2_ENDPOINT).
"""
import hashlib
import os
import sys
from datetime import datetime, timezone
from urllib.parse import quote, urlparse
import urllib.request
import urllib.error

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def load_env():
    env = {}
    with open(os.path.join(ROOT, ".env")) as f:
        for line in f:
            line = line.strip()
            if not line or line.startswith("#") or "=" not in line:
                continue
            k, v = line.split("=", 1)
            env[k.strip()] = v.strip().strip('"').strip("'")
    return env


ENV = load_env()
ENDPOINT = urlparse(ENV["R2_ENDPOINT"])
HOST = ENDPOINT.netloc
BUCKET = ENV["R2_BUCKET"]
ACCESS_KEY = ENV["R2_ACCESS_KEY_ID"]
SECRET_KEY = ENV["R2_SECRET_ACCESS_KEY"]
REGION = "auto"
SERVICE = "s3"


def sha256(data):
    return hashlib.sha256(data).hexdigest()


def hmac(key, msg):
    import hmac as _h
    return _h.new(key, msg.encode(), hashlib.sha256).digest()


def signing_key(date):
    k = hmac(("AWS4" + SECRET_KEY).encode(), date)
    k = hmac(k, REGION)
    k = hmac(k, SERVICE)
    return hmac(k, "aws4_request")


def canon_uri(path):
    return quote(path, safe="/-_.~")


def signed_request(method, path, query=None, body=b"", extra_headers=None,
                   content_type=None):
    query = query or {}
    now = datetime.now(timezone.utc)
    amz_date = now.strftime("%Y%m%dT%H%M%SZ")
    date_stamp = now.strftime("%Y%m%d")
    payload_hash = sha256(body)

    headers = {"host": HOST, "x-amz-content-sha256": payload_hash,
               "x-amz-date": amz_date}
    if content_type:
        headers["content-type"] = content_type
    if extra_headers:
        headers.update({k.lower(): v for k, v in extra_headers.items()})

    canon_query = "&".join(
        f"{quote(k, safe='-_.~')}={quote(v, safe='-_.~')}"
        for k, v in sorted(query.items())
    )
    signed_names = sorted(headers)
    canon_headers = "".join(f"{h}:{str(headers[h]).strip()}\n" for h in signed_names)
    signed_headers = ";".join(signed_names)

    canon_request = "\n".join([
        method, canon_uri(path), canon_query, canon_headers, signed_headers,
        payload_hash,
    ])
    scope = f"{date_stamp}/{REGION}/{SERVICE}/aws4_request"
    string_to_sign = "\n".join([
        "AWS4-HMAC-SHA256", amz_date, scope, sha256(canon_request.encode()),
    ])
    signature = hmac(signing_key(date_stamp), string_to_sign).hex()
    auth = (f"AWS4-HMAC-SHA256 Credential={ACCESS_KEY}/{scope}, "
            f"SignedHeaders={signed_headers}, Signature={signature}")

    url = f"{ENDPOINT.scheme}://{HOST}{canon_uri(path)}"
    if canon_query:
        url += "?" + canon_query
    req_headers = {k: v for k, v in headers.items() if k != "host"}
    req_headers["Authorization"] = auth
    return urllib.request.Request(url, data=body if body else None,
                                 headers=req_headers, method=method)


def do(req):
    try:
        with urllib.request.urlopen(req, timeout=300) as r:
            return r.status, r.read()
    except urllib.error.HTTPError as e:
        return e.code, e.read()


def list_objects(prefix=""):
    query = {"list-type": "2"}
    if prefix:
        query["prefix"] = prefix
    status, data = do(signed_request("GET", f"/{BUCKET}", query))
    if status != 200:
        print(f"LIST failed {status}: {data[:500].decode(errors='replace')}")
        return None
    text = data.decode()
    keys = []
    import re
    for m in re.finditer(r"<Key>(.*?)</Key>.*?<Size>(\d+)</Size>", text, re.S):
        keys.append((m.group(1), int(m.group(2))))
    truncated = "<IsTruncated>true</IsTruncated>" in text
    return keys, truncated


CONTENT_TYPES = {
    ".html": "text/html; charset=utf-8",
    ".js": "text/javascript; charset=utf-8",
    ".wasm": "application/wasm",
    ".pck": "application/octet-stream",
    ".png": "image/png",
    ".zip": "application/zip",
    ".json": "application/json",
    ".css": "text/css; charset=utf-8",
    ".svg": "image/svg+xml",
}


def main():
    if len(sys.argv) < 2:
        print(__doc__)
        return 1
    cmd = sys.argv[1]
    if cmd == "ls":
        res = list_objects(sys.argv[2] if len(sys.argv) > 2 else "")
        if res is None:
            return 1
        keys, truncated = res
        for k, s in keys:
            print(f"{s:>12}  {k}")
        print(f"({len(keys)} objects{' more' if truncated else ''})")
        return 0
    if cmd == "put":
        local, key = sys.argv[2], sys.argv[3]
        with open(local, "rb") as f:
            body = f.read()
        ctype = sys.argv[4] if len(sys.argv) > 4 else CONTENT_TYPES.get(
            os.path.splitext(local)[1].lower(), "application/octet-stream")
        status, data = do(signed_request("PUT", f"/{BUCKET}/{key}", body=body,
                                         content_type=ctype))
        print(f"PUT {key} -> {status} {data[:300].decode(errors='replace')}")
        return 0 if status == 200 else 1
    if cmd == "head":
        key = sys.argv[2]
        status, data = do(signed_request("HEAD", f"/{BUCKET}/{key}"))
        print(f"HEAD {key} -> {status}")
        return 0 if status == 200 else 1
    if cmd == "copy":
        # Server-side copy: copy <key> to itself, replacing metadata.
        key = sys.argv[2]
        extra = {}
        if len(sys.argv) > 3:
            extra["x-amz-metadata-directive"] = "REPLACE"
            extra["cache-control"] = sys.argv[3]
            if len(sys.argv) > 4:
                extra["content-type"] = sys.argv[4]
        status, data = do(signed_request(
            "PUT", f"/{BUCKET}/{key}",
            extra_headers={**extra, "x-amz-copy-source": f"/{BUCKET}/{key}"}))
        print(f"COPY {key} -> {status} {data[:300].decode(errors='replace')}")
        return 0 if status == 200 else 1
    if cmd == "rm":
        key = sys.argv[2]
        status, data = do(signed_request("DELETE", f"/{BUCKET}/{key}"))
        print(f"DELETE {key} -> {status}")
        return 0 if status in (204, 200) else 1
    print(__doc__)
    return 1


if __name__ == "__main__":
    sys.exit(main())
