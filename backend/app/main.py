from fastapi import FastAPI, Request
from fastapi.middleware.cors import CORSMiddleware
from slowapi import Limiter, _rate_limit_exceeded_handler
from slowapi.util import get_remote_address
from slowapi.errors import RateLimitExceeded
from loguru import logger
import time
from .core.config import settings

# Rate limiter
limiter = Limiter(key_func=get_remote_address)

app = FastAPI(
    title="Dukan Nepal API",
    description="Secure, Nepal-compliant delivery platform",
    version="0.1.0"
)

# CORS
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Rate limiting
app.state.limiter = limiter
app.add_exception_handler(RateLimitExceeded, _rate_limit_exceeded_handler)

# Logging middleware
@app.middleware("http")
async def log_requests(request: Request, call_next):
    start = time.time()
    response = await call_next(request)
    process_time = time.time() - start
    logger.info(f"{request.client.host} - {request.method} {request.url.path} - {response.status_code} - {process_time:.2f}s")
    return response

# Routes
@app.get("/")
@limiter.limit(f"{settings.RATE_LIMIT}/minute")
async def root(request: Request):
    return {"message": "Namaste from Dukan Nepal API"}

@app.get("/health")
async def health():
    return {
        "status": "healthy",
        "environment": settings.ENVIRONMENT,
        "timestamp": time.time()
    }