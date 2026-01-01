from fastapi import FastAPI, Request
from fastapi.middleware.cors import CORSMiddleware
from slowapi import Limiter, _rate_limit_exceeded_handler
from slowapi.util import get_remote_address
from slowapi.errors import RateLimitExceeded
from loguru import logger
import time
import sys
from sqlmodel import SQLModel
from .core.config import settings
from .core.database import engine

# Import models
from .models.user import User
from .models.product import Product
from .models.order import Order, OrderItem

# Import routers
from .api.auth import router as auth_router
from .api.products import router as products_router
from .api.orders import router as orders_router
from .api.users import router as users_router

# Define app
app = FastAPI(
    title="Dukan Nepal API",
    description="Secure, Nepal-compliant delivery platform",
    version="0.1.0"
)

# Startup: create tables
@app.on_event("startup")
def on_startup():
    SQLModel.metadata.create_all(engine)

# Rate limiter
limiter = Limiter(key_func=get_remote_address)
app.state.limiter = limiter
app.add_exception_handler(RateLimitExceeded, _rate_limit_exceeded_handler)

# CORS
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Logging setup
logger.remove()
logger.add("logs/app.log", rotation="10 MB", retention="30 days", level="INFO")
logger.add(sys.stderr, level="INFO")

# Logging middleware
@app.middleware("http")
async def log_requests(request: Request, call_next):
    start = time.time()
    response = await call_next(request)
    process_time = time.time() - start
    logger.info(f"{request.client.host} - {request.method} {request.url.path} - {response.status_code} - {process_time:.2f}s")
    return response

# Include routers (IMPORTANT: must be before individual routes if they overlap)
app.include_router(auth_router)
app.include_router(products_router)
app.include_router(orders_router)
app.include_router(users_router)

# Root routes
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

# Test DB routes (temporary)
@app.get("/test-db")
def test_db():
    from sqlmodel import Session, select
    with Session(engine) as session:
        existing = session.exec(select(User).where(User.phone == "9800000000")).first()
        if existing:
            return {"msg": "User already exists!", "id": existing.id}
        user = User(phone="9800000000", name="Test Get", is_merchant=False)
        session.add(user)
        session.commit()
        session.refresh(user)
    return {"msg": "User added via GET!", "id": user.id}

@app.post("/create-user")
def create_user():
    from sqlmodel import Session
    with Session(engine) as session:
        new_user = User(
            phone="9801234567",
            name="Test User",
            is_merchant=False,
            address="Pokhara",
            latitude=28.2096,
            longitude=83.9856,
            is_active=True,
            is_verified=True
        )
        session.add(new_user)
        session.commit()
        session.refresh(new_user)
    return {"status": "User created!", "id": new_user.id}

@app.get("/users/")
def get_all_users():
    from sqlmodel import Session, select
    with Session(engine) as session:
        users = session.exec(select(User)).all()
        return [
            {
                "id": user.id,
                "phone": user.phone,
                "name": user.name,
                "is_merchant": user.is_merchant,
                "address": user.address,
                "is_active": user.is_active,
                "is_verified": user.is_verified
            }
            for user in users
        ]