from fastapi import APIRouter, Depends, HTTPException
from sqlmodel import Session, select
from typing import List
from ..core.database import get_session
from ..models.user import User
from .deps import get_current_active_user

router = APIRouter(prefix="/users", tags=["Users"])

@router.get("/merchants", response_model=List[User])
async def read_merchants(
    session: Session = Depends(get_session),
    skip: int = 0, 
    limit: int = 100
):
    return session.exec(select(User).where(User.is_merchant == True).offset(skip).limit(limit)).all()

@router.get("/me", response_model=User)
async def read_user_me(current_user: User = Depends(get_current_active_user)):
    return current_user

@router.put("/me", response_model=User)
async def update_user_me(
    user_update: dict,
    current_user: User = Depends(get_current_active_user),
    session: Session = Depends(get_session)
):
    for key, value in user_update.items():
        if hasattr(current_user, key):
            setattr(current_user, key, value)
    
    session.add(current_user)
    session.commit()
    session.refresh(current_user)
    return current_user
