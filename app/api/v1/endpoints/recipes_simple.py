from fastapi import APIRouter, HTTPException, Depends
from typing import List, Optional
from datetime import datetime
from pydantic import BaseModel
from sqlalchemy.orm import Session
from sqlalchemy import or_
from app.core.database import SessionLocal, engine
from app.models.recipe import Recipe, Ingredient, CookingStep, Base

router = APIRouter()

# Create tables if they don't exist
Base.metadata.create_all(bind=engine)

# Dependency to get DB session
def get_db():
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()

# Simple schemas for frontend
class SimpleRecipeCreate(BaseModel):
    title: str
    description: str
    cuisine_type: str
    prep_time: int
    cook_time: int
    servings: int
    difficulty: str
    ingredients: List[str]  # Simple list of ingredient names
    instructions: List[str] # Simple list of instructions

class IngredientResponse(BaseModel):
    id: int
    name: str
    quantity: Optional[float] = None
    unit: Optional[str] = None
    notes: Optional[str] = None

class StepResponse(BaseModel):
    id: int
    recipe_id: int
    step_number: int
    instruction: str
    duration: Optional[int] = None

class SimpleRecipe(BaseModel):
    id: int
    title: str
    description: Optional[str] = None
    cuisine_type: Optional[str] = None
    prep_time: Optional[int] = None
    cook_time: Optional[int] = None
    total_time: int
    servings: Optional[int] = None
    difficulty: Optional[str] = None
    created_at: datetime
    updated_at: datetime
    ingredients: List[IngredientResponse]
    steps: List[StepResponse]

@router.get("/", response_model=List[SimpleRecipe])
def read_recipes(db: Session = Depends(get_db)):
    recipes = db.query(Recipe).all()
    result = []
    
    for recipe in recipes:
        # Get ingredients
        ingredients = []
        if recipe.ingredients:
            for ing in recipe.ingredients:
                ingredients.append(IngredientResponse(
                    id=ing.id,
                    name=ing.name,
                    quantity=ing.quantity,
                    unit=ing.unit,
                    notes=ing.notes
                ))
        
        # Get steps (instructions)
        steps = []
        if recipe.steps:
            for step in sorted(recipe.steps, key=lambda x: x.step_number):
                steps.append(StepResponse(
                    id=step.id,
                    recipe_id=step.recipe_id,
                    step_number=step.step_number,
                    instruction=step.instruction,
                    duration=step.duration
                ))
        
        result.append(SimpleRecipe(
            id=recipe.id,
            title=recipe.title,
            description=recipe.description,
            cuisine_type=recipe.cuisine_type,
            prep_time=recipe.prep_time,
            cook_time=recipe.cook_time,
            total_time=recipe.total_time,
            servings=recipe.servings,
            difficulty=recipe.difficulty,
            created_at=recipe.created_at,
            updated_at=recipe.updated_at,
            ingredients=ingredients,
            steps=steps
        ))
    
    return result

@router.post("/", response_model=SimpleRecipe)
def create_recipe(recipe: SimpleRecipeCreate, db: Session = Depends(get_db)):
    # Create recipe
    db_recipe = Recipe(
        title=recipe.title,
        description=recipe.description,
        cuisine_type=recipe.cuisine_type,
        prep_time=recipe.prep_time,
        cook_time=recipe.cook_time,
        servings=recipe.servings,
        difficulty=recipe.difficulty
    )
    
    db.add(db_recipe)
    db.commit()
    db.refresh(db_recipe)
    
    # Add ingredients
    for ingredient_name in recipe.ingredients:
        db_ingredient = Ingredient(name=ingredient_name)
        db.add(db_ingredient)
        db.commit()
        db.refresh(db_ingredient)
        db_recipe.ingredients.append(db_ingredient)
    
    # Add cooking steps
    for i, instruction in enumerate(recipe.instructions, 1):
        db_step = CookingStep(
            recipe_id=db_recipe.id,
            step_number=i,
            instruction=instruction
        )
        db.add(db_step)
    
    db.commit()
    db.refresh(db_recipe)
    
    # Prepare response
    ingredients = []
    for ing in db_recipe.ingredients:
        ingredients.append(IngredientResponse(
            id=ing.id,
            name=ing.name,
            quantity=ing.quantity,
            unit=ing.unit,
            notes=ing.notes
        ))
    
    steps = []
    for step in sorted(db_recipe.steps, key=lambda x: x.step_number):
        steps.append(StepResponse(
            id=step.id,
            recipe_id=step.recipe_id,
            step_number=step.step_number,
            instruction=step.instruction,
            duration=step.duration
        ))
    
    return SimpleRecipe(
        id=db_recipe.id,
        title=db_recipe.title,
        description=db_recipe.description,
        cuisine_type=db_recipe.cuisine_type,
        prep_time=db_recipe.prep_time,
        cook_time=db_recipe.cook_time,
        total_time=db_recipe.total_time,
        servings=db_recipe.servings,
        difficulty=db_recipe.difficulty,
        created_at=db_recipe.created_at,
        updated_at=db_recipe.updated_at,
        ingredients=ingredients,
        steps=steps
    )

@router.get("/{recipe_id}", response_model=SimpleRecipe)
def read_recipe(recipe_id: int, db: Session = Depends(get_db)):
    recipe = db.query(Recipe).filter(Recipe.id == recipe_id).first()
    if not recipe:
        raise HTTPException(status_code=404, detail="Recipe not found")
    
    # Get ingredients
    ingredients = []
    if recipe.ingredients:
        for ing in recipe.ingredients:
            ingredients.append(IngredientResponse(
                id=ing.id,
                name=ing.name,
                quantity=ing.quantity,
                unit=ing.unit,
                notes=ing.notes
            ))
    
    # Get steps
    steps = []
    if recipe.steps:
        for step in sorted(recipe.steps, key=lambda x: x.step_number):
            steps.append(StepResponse(
                id=step.id,
                recipe_id=step.recipe_id,
                step_number=step.step_number,
                instruction=step.instruction,
                duration=step.duration
            ))
    
    return SimpleRecipe(
        id=recipe.id,
        title=recipe.title,
        description=recipe.description,
        cuisine_type=recipe.cuisine_type,
        prep_time=recipe.prep_time,
        cook_time=recipe.cook_time,
        total_time=recipe.total_time,
        servings=recipe.servings,
        difficulty=recipe.difficulty,
        created_at=recipe.created_at,
        updated_at=recipe.updated_at,
        ingredients=ingredients,
        steps=steps
    )

@router.delete("/{recipe_id}")
def delete_recipe(recipe_id: int, db: Session = Depends(get_db)):
    recipe = db.query(Recipe).filter(Recipe.id == recipe_id).first()
    if not recipe:
        raise HTTPException(status_code=404, detail="Recipe not found")
    
    db.delete(recipe)
    db.commit()
    return {"message": f"Recipe {recipe_id} deleted successfully"}

@router.get("/search/", response_model=List[SimpleRecipe])
def search_recipes(q: str = "", db: Session = Depends(get_db)):
    if not q:
        return read_recipes(db)
    
    recipes = db.query(Recipe).filter(
        or_(
            Recipe.title.ilike(f"%{q}%"),
            Recipe.description.ilike(f"%{q}%"),
            Recipe.cuisine_type.ilike(f"%{q}%")
        )
    ).all()
    
    result = []
    for recipe in recipes:
        # Get ingredients
        ingredients = []
        if recipe.ingredients:
            for ing in recipe.ingredients:
                ingredients.append(IngredientResponse(
                    id=ing.id,
                    name=ing.name,
                    quantity=ing.quantity,
                    unit=ing.unit,
                    notes=ing.notes
                ))
        
        # Get steps
        steps = []
        if recipe.steps:
            for step in sorted(recipe.steps, key=lambda x: x.step_number):
                steps.append(StepResponse(
                    id=step.id,
                    recipe_id=step.recipe_id,
                    step_number=step.step_number,
                    instruction=step.instruction,
                    duration=step.duration
                ))
        
        result.append(SimpleRecipe(
            id=recipe.id,
            title=recipe.title,
            description=recipe.description,
            cuisine_type=recipe.cuisine_type,
            prep_time=recipe.prep_time,
            cook_time=recipe.cook_time,
            total_time=recipe.total_time,
            servings=recipe.servings,
            difficulty=recipe.difficulty,
            created_at=recipe.created_at,
            updated_at=recipe.updated_at,
            ingredients=ingredients,
            steps=steps
        ))
    
    return result
