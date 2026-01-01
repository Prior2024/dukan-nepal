from sqlmodel import SQLModel, Field
from typing import Optional
from datetime import datetime

class User(SQLModel, table=True):
    id: Optional[int] = Field(default=None, primary_key=True)
    phone: str = Field(index=True, unique=True)
    email: Optional[str] = Field(default=None, unique=True)
    name: str
    is_merchant: bool = False
    
    # Merchant specific professional fields
    address: Optional[str] = None
    latitude: Optional[float] = None
    longitude: Optional[float] = None
    delivery_charge: float = 0.0
    store_category: Optional[str] = "General"  # e.g. Food, Grocery, Pharmacy
    rating: float = 5.0
    
    created_at: datetime = Field(default_factory=datetime.utcnow)
    is_active: bool = True
    is_verified: bool = False