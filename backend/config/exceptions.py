from rest_framework.views import exception_handler
from rest_framework.response import Response
from rest_framework import status
import logging

logger = logging.getLogger(__name__)


def skilltok_exception_handler(exc, context):
    response = exception_handler(exc, context)

    if response is not None:
        errors = _flatten_errors(response.data)
        return Response(
            {"error": errors[0] if errors else "Unknown error", "detail": response.data},
            status=response.status_code,
        )

    logger.exception("Unhandled exception: %s", exc)
    return Response(
        {"error": "Internal server error", "detail": str(exc)},
        status=status.HTTP_500_INTERNAL_SERVER_ERROR,
    )


def _flatten_errors(data):
    if isinstance(data, str):
        return [data]
    if isinstance(data, dict):
        result = []
        for key, value in data.items():
            if key == "detail":
                result.append(str(value))
            else:
                result.extend(_flatten_errors(value))
        return result
    if isinstance(data, list):
        result = []
        for item in data:
            result.extend(_flatten_errors(item))
        return result
    return [str(data)]
