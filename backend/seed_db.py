#!/usr/bin/env python3

import sys
import os
sys.path.append(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from app.database import SessionLocal
from app import crud, schemas

def seed_database():
    db = SessionLocal()
    
    try:
        # Create categories
        categories = [
            {"name": "Electronics", "description": "Electronic devices and gadgets"},
            {"name": "Clothing", "description": "Fashion and apparel"},
            {"name": "Books", "description": "Books and educational materials"},
            {"name": "Home & Garden", "description": "Home improvement and gardening"},
        ]
        
        for cat_data in categories:
            category = schemas.CategoryCreate(**cat_data)
            crud.create_category(db, category)
        
        # Create products
        products = [
            {
                "name": "Smartphone",
                "description": "Latest smartphone with advanced features",
                "price": 699.99,
                "stock_quantity": 50,
                "category": "Electronics"
            },
            {
                "name": "Laptop",
                "description": "High-performance laptop for work and gaming",
                "price": 1299.99,
                "stock_quantity": 25,
                "category": "Electronics"
            },
            {
                "name": "T-Shirt",
                "description": "Comfortable cotton t-shirt",
                "price": 19.99,
                "stock_quantity": 100,
                "category": "Clothing"
            },
            {
                "name": "Programming Book",
                "description": "Learn programming with this comprehensive guide",
                "price": 39.99,
                "stock_quantity": 30,
                "category": "Books"
            },
        ]
        
        for prod_data in products:
            product = schemas.ProductCreate(**prod_data)
            crud.create_product(db, product)
        
        # Create a test user
        user_data = {
            "email": "test@example.com",
            "username": "testuser",
            "password": "testpassword",
            "full_name": "Test User"
        }
        user = schemas.UserCreate(**user_data)
        crud.create_user(db, user)
        
        print("Database seeded successfully!")
        
    except Exception as e:
        print(f"Error seeding database: {e}")
    finally:
        db.close()

if __name__ == "__main__":
    seed_database()