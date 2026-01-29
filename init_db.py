#!/usr/bin/env python3
from app.core.database import Base, engine
from app.models.recipe import Recipe, Ingredient, CookingStep

print("Creating database tables...")
Base.metadata.create_all(bind=engine)
print("✅ Database tables created successfully!")
print("Database file: data/recipes.db")
