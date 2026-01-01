from fastapi import APIRouter, HTTPException, Depends
from pydantic import BaseModel
from sqlmodel import Session, select
from typing import Optional
from datetime import datetime, timedelta
from ..core.database import get_session
from ..models.user import User
from ..core.security import create_access_token
from ..core.config import settings
from loguru import logger

router = APIRouter(prefix="/auth", tags=["Auth"])

class SendOTPRequest(BaseModel):
    phone: str
    email: Optional[str] = None

class VerifyOTPRequest(BaseModel):
    phone: str
    otp: str

# In-memory OTP store
otp_store: dict = {}

@router.post("/send-otp")
async def send_otp(request: SendOTPRequest, session: Session = Depends(get_session)):
    phone = request.phone
    email = request.email

    if not phone.isdigit() or len(phone) != 10:
        raise HTTPException(status_code=400, detail="Invalid phone number. Must be 10 digits.")

    if email and "@" not in email:
        raise HTTPException(status_code=400, detail="Invalid email address.")

    user = session.exec(select(User).where(User.phone == phone)).first()
    if not user:
        user = User(
            phone=phone,
            name="New User",
            email=email,
            is_merchant=False,
            is_verified=False
        )
        session.add(user)
        session.commit()
        session.refresh(user)
    else:
        if email and user.email != email:
            user.email = email
            session.add(user)
            session.commit()

    test_otp = "123456"
    
    # Real Email Sending Logic
    if email:
        from ..core.mail import send_otp_email
        # For production, generate a real random OTP here
        # import random
        # test_otp = str(random.randint(100000, 999999))
        
        # We still use 123456 as backup/test if email fails or for demo
        await send_otp_email(email, test_otp)

    method = "email" if email else "sms"
    otp_store[phone] = {
        "otp": test_otp,
        "user_id": user.id,
        "method": method,
        "created_at": datetime.utcnow()
    }

    logger.info(f"Test OTP sent via {method} to {phone} {f'({email})' if email else ''}: {test_otp}")

    return {
        "msg": f"OTP sent successfully via {method}",
        "test_otp": test_otp  # Remove in production
    }

@router.post("/verify-otp")
async def verify_otp(request: VerifyOTPRequest, session: Session = Depends(get_session)):
    phone = request.phone
    otp = request.otp

    if phone not in otp_store:
        raise HTTPException(status_code=400, detail="No OTP requested or expired")

    stored = otp_store[phone]
    if stored["otp"] != otp:
        raise HTTPException(status_code=400, detail="Invalid OTP")

    user = session.get(User, stored["user_id"])
    if not user:
        raise HTTPException(status_code=404, detail="User not found")

    user.is_verified = True
    session.add(user)
    session.commit()

    access_token_expires = timedelta(minutes=settings.ACCESS_TOKEN_EXPIRE_MINUTES)
    access_token = create_access_token(
        data={"sub": str(user.id), "is_merchant": user.is_merchant},
        expires_delta=access_token_expires
    )

    del otp_store[phone]

    return {
        "access_token": access_token,
        "token_type": "bearer",
        "user": {
            "id": user.id,
            "phone": user.phone,
            "name": user.name,
            "email": user.email,
            "is_merchant": user.is_merchant,
            "is_verified": True
        }
    }