from sqlalchemy import Column, Integer, String, Float, Text, ForeignKey, Table
from sqlalchemy.orm import relationship
from sqlalchemy.sql.sqltypes import DateTime
from datetime import datetime
from app.core.database import Base

# Association table for recipe ingredients
recipe_ingredient = Table(
    'recipe_ingredient',
    Base.metadata,
    Column('recipe_id', Integer, ForeignKey('recipes.id')),
    Column('ingredient_id', Integer, ForeignKey('ingredients.id'))
)

class Recipe(Base):
    __tablename__ = "recipes"
    
    id = Column(Integer, primary_key=True, index=True)
    title = Column(String, nullable=False, index=True)
    description = Column(Text)
    cuisine_type = Column(String, index=True)
    prep_time = Column(Integer)  # in minutes
    cook_time = Column(Integer)  # in minutes
    servings = Column(Integer)
    difficulty = Column(String)  # Easy, Medium, Hard
    created_at = Column(DateTime, default=datetime.utcnow)
    updated_at = Column(DateTime, default=datetime.utcnow, onupdate=datetime.utcnow)
    
    # Relationships
    ingredients = relationship("Ingredient", secondary=recipe_ingredient, back_populates="recipes")
    steps = relationship("CookingStep", back_populates="recipe", cascade="all, delete-orphan")
    
    @property
    def total_time(self):
        return (self.prep_time or 0) + (self.cook_time or 0)

class Ingredient(Base):
    __tablename__ = "ingredients"
    
    id = Column(Integer, primary_key=True, index=True)
    name = Column(String, nullable=False, index=True)
    quantity = Column(Float)
    unit = Column(String)  # g, kg, ml, l, tsp, tbsp, cup, etc.
    notes = Column(String)  # Optional notes like "finely chopped"
    
    # Relationships
    recipes = relationship("Recipe", secondary=recipe_ingredient, back_populates="ingredients")

class CookingStep(Base):
    __tablename__ = "cooking_steps"
    
    id = Column(Integer, primary_key=True, index=True)
    recipe_id = Column(Integer, ForeignKey("recipes.id"), nullable=False)
    step_number = Column(Integer, nullable=False)
    instruction = Column(Text, nullable=False)
    duration = Column(Integer)  # Optional: time for this step in minutes
    
    # Relationships
    recipe = relationship("Recipe", back_populates="steps")
