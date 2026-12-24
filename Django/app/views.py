from django.db import connection
from django.http import JsonResponse


def health(request):
    """Health endpoint used by Kubernetes probes; verifies database connectivity."""
    try:
        with connection.cursor() as cursor:
            cursor.execute("SELECT 1")
            cursor.fetchone()
        return JsonResponse({"status": "ok", "database": "connected"})
    except Exception:
        return JsonResponse({"status": "degraded", "database": "unavailable"}, status=503)


def home(request):
    return JsonResponse({"service": "django-app", "status": "running", "health": "/health/"})
