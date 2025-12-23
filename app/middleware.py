from fastapi import Request
from starlette.middleware.base import BaseHTTPMiddleware
from utils.logger import get_logger
from utils.device_fingerprint import generate_fingerprint
from services.fraud_service import register_activity
from app.database import SessionLocal

logger = get_logger()

class LoggingMiddleware(BaseHTTPMiddleware):
    async def dispatch(self, request: Request, call_next):
        response = await call_next(request)
        return response
