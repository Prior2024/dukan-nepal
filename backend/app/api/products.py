from fastapi import APIRouter, Depends, HTTPException, Query
from sqlmodel import Session, select
from typing import List, Optional
from ..core.database import get_session
from ..models.product import Product
from ..models.user import User
from .deps import get_current_merchant, get_current_active_user

router = APIRouter(prefix="/products", tags=["Products"])

@router.post("/", response_model=Product)
async def create_product(
    product: Product,
    current_user: User = Depends(get_current_merchant),
    session: Session = Depends(get_session)
):
    product.merchant_id = current_user.id
    session.add(product)
    session.commit()
    session.refresh(product)
    return product

@router.get("/", response_model=List[Product])
async def read_products(
    merchant_id: Optional[int] = None,
    category: Optional[str] = None,
    search: Optional[str] = None,
    offset: int = 0,
    limit: int = 20,
    session: Session = Depends(get_session)
):
    query = select(Product)
    if merchant_id:
        query = query.where(Product.merchant_id == merchant_id)
    if category:
        query = query.where(Product.category == category)
    if search:
        query = query.where(Product.name.contains(search))
    
    return session.exec(query.offset(offset).limit(limit)).all()

@router.get("/{product_id}", response_model=Product)
async def read_product(product_id: int, session: Session = Depends(get_session)):
    product = session.get(Product, product_id)
    if not product:
        raise HTTPException(status_code=404, detail="Product not found")
    return product

@router.put("/{product_id}", response_model=Product)
async def update_product(
    product_id: int,
    product_update: dict,
    current_user: User = Depends(get_current_merchant),
    session: Session = Depends(get_session)
):
    db_product = session.get(Product, product_id)
    if not db_product:
        raise HTTPException(status_code=404, detail="Product not found")
    if db_product.merchant_id != current_user.id:
        raise HTTPException(status_code=403, detail="Not authorized to update this product")
    
    for key, value in product_update.items():
        if hasattr(db_product, key):
            setattr(db_product, key, value)
    
    session.add(db_product)
    session.commit()
    session.refresh(db_product)
    return db_product

@router.delete("/{product_id}")
async def delete_product(
    product_id: int,
    current_user: User = Depends(get_current_merchant),
    session: Session = Depends(get_session)
):
    product = session.get(Product, product_id)
    if not product:
        raise HTTPException(status_code=404, detail="Product not found")
    if product.merchant_id != current_user.id:
        raise HTTPException(status_code=403, detail="Not authorized to delete this product")
    
    session.delete(product)
    session.commit()
    return {"message": "Product deleted successfully"}
