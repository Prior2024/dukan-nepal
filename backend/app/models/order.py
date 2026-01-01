from typing import Optional, List
from datetime import datetime
from sqlmodel import SQLModel, Field, Relationship

class OrderItem(SQLModel, table=True):
    id: Optional[int] = Field(default=None, primary_key=True)
    order_id: int = Field(foreign_key="order.id")
    product_id: int = Field(foreign_key="product.id")
    product_name: str
    quantity: int
    price: float

class OrderBase(SQLModel):
    customer_id: int = Field(foreign_key="user.id")
    merchant_id: int = Field(foreign_key="user.id")
    total: float
    status: str = "pending"  # pending, accepted, rejected, completed, cancelled
    delivery_address: str
    latitude: Optional[float] = None
    longitude: Optional[float] = None
    created_at: datetime = Field(default_factory=datetime.utcnow)

class Order(OrderBase, table=True):
    id: Optional[int] = Field(default=None, primary_key=True)
