from fastapi import APIRouter, Depends, HTTPException
from sqlmodel import Session, select
from typing import List, Optional, Any
from pydantic import BaseModel
from ..core.database import get_session
from ..models.order import Order, OrderItem, OrderBase
from ..models.product import Product
from ..models.user import User
from .deps import get_current_active_user

router = APIRouter(prefix="/orders", tags=["Orders"])

class OrderItemCreate(BaseModel):
    product_id: int
    quantity: int

class OrderCreate(BaseModel):
    merchant_id: int
    items: List[OrderItemCreate]
    delivery_address: str
    latitude: Optional[float] = None
    longitude: Optional[float] = None

class OrderRead(OrderBase):
    id: int
    items: List[OrderItem]

@router.post("/", response_model=Order)
async def create_order(
    order_in: OrderCreate,
    current_user: User = Depends(get_current_active_user),
    session: Session = Depends(get_session)
):
    # Calculate total and prepare items
    total = 0.0
    db_items = []
    
    # Verify merchant exists (optional but good practice)
    merchant = session.get(User, order_in.merchant_id)
    if not merchant or not merchant.is_merchant:
        raise HTTPException(status_code=400, detail="Invalid merchant")

    # Create Order object tentatively to get ID (or flush first)
    # Actually, we need to save order first to get ID for items
    db_order = Order(
        customer_id=current_user.id,
        merchant_id=order_in.merchant_id,
        total=0, # Will update
        delivery_address=order_in.delivery_address,
        latitude=order_in.latitude,
        longitude=order_in.longitude
    )
    session.add(db_order)
    session.commit()
    session.refresh(db_order)

    for item in order_in.items:
        product = session.get(Product, item.product_id)
        if not product:
            raise HTTPException(status_code=404, detail=f"Product {item.product_id} not found")
        if product.merchant_id != order_in.merchant_id:
             raise HTTPException(status_code=400, detail=f"Product {product.name} does not belong to the selected merchant")
        
        item_total = product.price * item.quantity
        total += item_total
        
        db_item = OrderItem(
            order_id=db_order.id,
            product_id=product.id,
            product_name=product.name,
            quantity=item.quantity,
            price=product.price
        )
        session.add(db_item)
        db_items.append(db_item)

    db_order.total = total
    session.add(db_order)
    session.commit()
    session.refresh(db_order)
    return db_order

@router.get("/", response_model=List[Order]) # Should ideally return OrderRead with items but keeping simple for list
async def list_orders(
    role: str = "customer", # customer or merchant
    current_user: User = Depends(get_current_active_user),
    session: Session = Depends(get_session)
):
    query = select(Order)
    if role == "merchant":
        if not current_user.is_merchant:
             raise HTTPException(status_code=403, detail="Not authorized as merchant")
        query = query.where(Order.merchant_id == current_user.id)
    else:
        query = query.where(Order.customer_id == current_user.id)
        
    return session.exec(query.order_by(Order.created_at.desc())).all()

@router.get("/{order_id}", response_model=OrderRead) # Returns items too
async def get_order(
    order_id: int,
    current_user: User = Depends(get_current_active_user),
    session: Session = Depends(get_session)
):
    order = session.get(Order, order_id)
    if not order:
        raise HTTPException(status_code=404, detail="Order not found")
    
    # Access control
    if order.customer_id != current_user.id and order.merchant_id != current_user.id:
        raise HTTPException(status_code=403, detail="Not authorized")
        
    # Manual fetch of items since we didn't set up Relationship attributes in models yet
    # or rely on SQLModel to do it if configured. 
    # Since I didn't add relationships in models/order.py to avoid circular deps for now, I fetch manually.
    items = session.exec(select(OrderItem).where(OrderItem.order_id == order_id)).all()
    
    # Create response object (combining order and items)
    # OrderRead inherits from Order so we can construct it
    return OrderRead(**order.dict(), items=items)

@router.put("/{order_id}/status")
async def update_status(
    order_id: int,
    status: str,
    current_user: User = Depends(get_current_active_user),
    session: Session = Depends(get_session)
):
    order = session.get(Order, order_id)
    if not order:
        raise HTTPException(status_code=404, detail="Order not found")
    
    if order.merchant_id != current_user.id:
         raise HTTPException(status_code=403, detail="Only merchant can update status")
         
    order.status = status
    session.add(order)
    session.commit()
    session.refresh(order)
    return order
