from sqlmodel import Session, select
from app.core.database import engine, init_db
from app.models.user import User
from app.models.product import Product

def seed():
    init_db()
    with Session(engine) as session:
        # Clear existing products
        existing_products = session.exec(select(Product)).all()
        for p in existing_products:
            session.delete(p)
        session.commit()
        
        # Create/Get Merchants
        m1 = session.exec(select(User).where(User.phone == "9800000001")).first()
        if not m1:
            m1 = User(
                name="Himalayan Java Thamel",
                phone="9800000001",
                is_merchant=True,
                is_verified=True,
                address="Thamel, Kathmandu",
                store_category="Bakery"
            )
            session.add(m1)
            session.commit()
            session.refresh(m1)
        else:
            m1.is_merchant = True
            m1.is_verified = True
            m1.name = "Himalayan Java Thamel"
            session.add(m1)
            session.commit()
        
        m2 = session.exec(select(User).where(User.phone == "9800000002")).first()
        if not m2:
            m2 = User(
                name="Bhojan Griha",
                phone="9800000002",
                is_merchant=True,
                is_verified=True,
                address="Dillibazar, Kathmandu",
                store_category="Food"
            )
            session.add(m2)
            session.commit()
            session.refresh(m2)
        else:
            m2.is_merchant = True
            m2.is_verified = True
            m2.name = "Bhojan Griha"
            session.add(m2)
            session.commit()

        m3 = session.exec(select(User).where(User.phone == "9811111111")).first()
        if not m3:
            m3 = User(
                name="Valley Grocery",
                phone="9811111111",
                is_merchant=True,
                is_verified=True,
                address="Patan, Lalitpur",
                store_category="Grocery"
            )
            session.add(m3)
            session.commit()
            session.refresh(m3)
        else:
            m3.is_merchant = True
            m3.is_verified = True
            m3.name = "Valley Grocery"
            session.add(m3)
            session.commit()

        # Realistic Products with HIGH-QUALITY images
        products = [
            # Himalayan Java (Bakery)
            Product(
                name="Cappuccino",
                description="Classic Italian coffee with steamed milk",
                price=250.0,
                category="Bakery",
                stock=50,
                delivery_charge=20.0,
                merchant_id=m1.id,
                image_url="https://images.unsplash.com/photo-1572442388796-11668a67e53d?w=400&h=400&fit=crop"
            ),
            Product(
                name="Blueberry Muffin",
                description="Freshly baked with real blueberries",
                price=180.0,
                category="Bakery",
                stock=20,
                delivery_charge=20.0,
                merchant_id=m1.id,
                image_url="https://images.unsplash.com/photo-1607958996333-41aef7caefaa?w=400&h=400&fit=crop"
            ),
            Product(
                name="Croissant",
                description="Buttery French pastry",
                price=150.0,
                category="Bakery",
                stock=30,
                delivery_charge=20.0,
                merchant_id=m1.id,
                image_url="https://images.unsplash.com/photo-1555507036-ab1f4038808a?w=400&h=400&fit=crop"
            ),
            
            # Bhojan Griha (Food)
            Product(
                name="Chicken Momo",
                description="10 pieces with spicy chutney",
                price=220.0,
                category="Food",
                stock=100,
                delivery_charge=40.0,
                merchant_id=m2.id,
                image_url="https://images.unsplash.com/photo-1534422298391-e4f8c172dddb?w=400&h=400&fit=crop"
            ),
            Product(
                name="Dal Bhat Set",
                description="Traditional Nepali meal",
                price=350.0,
                category="Food",
                stock=50,
                delivery_charge=50.0,
                merchant_id=m2.id,
                image_url="https://images.unsplash.com/photo-1585937421612-70a008356fbe?w=400&h=400&fit=crop"
            ),
            Product(
                name="Buff Chhoila",
                description="Spicy grilled buffalo meat",
                price=280.0,
                category="Food",
                stock=40,
                delivery_charge=40.0,
                merchant_id=m2.id,
                image_url="https://images.unsplash.com/photo-1544025162-d76694265947?w=400&h=400&fit=crop"
            ),
            
            # Valley Grocery
            Product(
                name="Fresh Apples",
                description="1kg Mustang Apples",
                price=320.0,
                category="Grocery",
                stock=15,
                delivery_charge=30.0,
                merchant_id=m3.id,
                image_url="https://images.unsplash.com/photo-1560806887-1e4cd0b6cbd6?w=400&h=400&fit=crop"
            ),
            Product(
                name="Wai Wai Noodles",
                description="Pack of 10",
                price=250.0,
                category="Grocery",
                stock=50,
                delivery_charge=30.0,
                merchant_id=m3.id,
                image_url="https://images.unsplash.com/photo-1569718212165-3a8278d5f624?w=400&h=400&fit=crop"
            ),
            Product(
                name="Fresh Milk",
                description="1 liter DDC milk",
                price=120.0,
                category="Grocery",
                stock=30,
                delivery_charge=20.0,
                merchant_id=m3.id,
                image_url="https://images.unsplash.com/photo-1563636619-e9143da7973b?w=400&h=400&fit=crop"
            ),
        ]
        
        for p in products:
            session.add(p)
        
        session.commit()
        print(f"DATABASE SEEDED SUCCESSFULLY with {len(products)} products!")

if __name__ == "__main__":
    seed()
