"""Dev-only media proxy.

The physical test device (Redmi Note 7 on the "CCR" Wi-Fi) cannot reach the
public internet — the office firewall resets all outbound HTTPS, so the device
can only talk to Django over the `adb reverse tcp:8000` USB tunnel
(localhost:8000). Cloudinary video URLs therefore fail in ExoPlayer with
`SSLHandshakeException: Connection closed by peer`.

This view streams a Cloudinary (or any http/https) asset through Django so the
device fetches it via localhost. It forwards the `Range` header so ExoPlayer's
seek-based lesson clipping (`seekTo`) keeps working with `206 Partial Content`.
Enabled only when DEBUG is True.
"""

import urllib.request
import urllib.error
from urllib.parse import unquote

from django.conf import settings
from django.http import StreamingHttpResponse, HttpResponse, HttpResponseForbidden

# Only assets from these hosts may be proxied (avoids an open relay).
_ALLOWED_HOSTS = ("res.cloudinary.com",)
_CHUNK = 64 * 1024
# Headers worth passing straight through from the upstream response.
_PASS_THROUGH = ("Content-Type", "Content-Length", "Content-Range", "Accept-Ranges", "ETag")


def media_proxy(request):
    if not settings.DEBUG:
        return HttpResponseForbidden("media proxy is dev-only")

    raw = request.GET.get("url", "")
    target = unquote(raw)
    if not target.startswith(("http://", "https://")):
        return HttpResponse("missing or invalid url", status=400)
    if not any(host in target for host in _ALLOWED_HOSTS):
        return HttpResponseForbidden("host not allowed")

    upstream_req = urllib.request.Request(target)
    # Forward range so the player can seek without downloading the whole file.
    range_header = request.headers.get("Range")
    if range_header:
        upstream_req.add_header("Range", range_header)

    try:
        upstream = urllib.request.urlopen(upstream_req, timeout=30)
    except urllib.error.HTTPError as e:
        # Cloudinary returns the body/headers on the error object too.
        upstream = e
    except urllib.error.URLError as e:
        return HttpResponse(f"upstream error: {e}", status=502)

    status = getattr(upstream, "status", None) or upstream.getcode()

    def stream():
        try:
            while True:
                chunk = upstream.read(_CHUNK)
                if not chunk:
                    break
                yield chunk
        finally:
            upstream.close()

    resp = StreamingHttpResponse(stream(), status=status)
    for header in _PASS_THROUGH:
        value = upstream.headers.get(header)
        if value is not None:
            resp[header] = value
    if "Accept-Ranges" not in resp:
        resp["Accept-Ranges"] = "bytes"
    return resp
