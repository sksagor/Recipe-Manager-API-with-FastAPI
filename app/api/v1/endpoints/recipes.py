from fastapi import APIRouter, Depends, HTTPException, Query
from sqlalchemy.orm import Session
from typing import List, Optional
from app.core.database import get_db
from app.crud.recipe_crud import RecipeCRUD
from app.models.schemas import (
    RecipeCreate, RecipeResponse, RecipeUpdate,
    RecipeListResponse, NutritionFacts
)

router = APIRouter()

NUTRITION_DB = {
    "tomato": {"calories": 18, "protein": 0.9, "carbs": 3.9, "fat": 0.2, "fiber": 1.2},
    "chicken": {"calories": 165, "protein": 31, "carbs": 0, "fat": 3.6, "fiber": 0},
    "rice": {"calories": 130, "protein": 2.7, "carbs": 28, "fat": 0.3, "fiber": 0.4},
    "onion": {"calories": 40, "protein": 1.1, "carbs": 9.3, "fat": 0.1, "fiber": 1.7},
    "garlic": {"calories": 149, "protein": 6.4, "carbs": 33, "fat": 0.5, "fiber": 2.1},
    "olive oil": {"calories": 884, "protein": 0, "carbs": 0, "fat": 100, "fiber": 0},
}

@router.post("/", response_model=RecipeResponse, status_code=201)
def create_recipe(
    recipe: RecipeCreate,
    db: Session = Depends(get_db)
):
    """Create a new recipe"""
    crud = RecipeCRUD(db)
    return crud.create_recipe(recipe)

@router.get("/", response_model=List[RecipeListResponse])
def get_recipes(
    skip: int = Query(0, ge=0),
    limit: int = Query(100, ge=1, le=1000),
    cuisine_type: Optional[str] = None,
    ingredient: Optional[str] = None,
    max_time: Optional[int] = Query(None, ge=0),
    difficulty: Optional[str] = None,
    min_servings: Optional[int] = Query(None, ge=1),
    max_servings: Optional[int] = Query(None, ge=1),
    db: Session = Depends(get_db)
):
    """Get recipes with optional filtering"""
    filters = {
        'cuisine_type': cuisine_type,
        'ingredient': ingredient,
        'max_time': max_time,
        'difficulty': difficulty,
        'min_servings': min_servings,
        'max_servings': max_servings,
    }
    filters = {k: v for k, v in filters.items() if v is not None}
    
    crud = RecipeCRUD(db)
    recipes = crud.get_recipes(skip=skip, limit=limit, filters=filters)
    return recipes

@router.get("/{recipe_id}", response_model=RecipeResponse)
def get_recipe(
    recipe_id: int,
    db: Session = Depends(get_db)
):
    """Get a specific recipe by ID"""
    crud = RecipeCRUD(db)
    recipe = crud.get_recipe(recipe_id)
    if not recipe:
        raise HTTPException(status_code=404, detail="Recipe not found")
    return recipe

@router.put("/{recipe_id}", response_model=RecipeResponse)
def update_recipe(
    recipe_id: int,
    recipe_data: RecipeUpdate,
    db: Session = Depends(get_db)
):
    """Update a recipe"""
    crud = RecipeCRUD(db)
    recipe = crud.update_recipe(recipe_id, recipe_data)
    if not recipe:
        raise HTTPException(status_code=404, detail="Recipe not found")
    return recipe

@router.delete("/{recipe_id}")
def delete_recipe(
    recipe_id: int,
    db: Session = Depends(get_db)
):
    """Delete a recipe"""
    crud = RecipeCRUD(db)
    success = crud.delete_recipe(recipe_id)
    if not success:
        raise HTTPException(status_code=404, detail="Recipe not found")
    return {"message": "Recipe deleted successfully"}

@router.get("/{recipe_id}/nutrition", response_model=NutritionFacts)
def get_nutrition(
    recipe_id: int,
    db: Session = Depends(get_db)
):
    """Calculate nutrition facts for a recipe"""
    crud = RecipeCRUD(db)
    recipe = crud.get_recipe(recipe_id)
    if not recipe:
        raise HTTPException(status_code=404, detail="Recipe not found")
    
    total = {
        'calories': 0,
        'protein': 0,
        'carbs': 0,
        'fat': 0,
        'fiber': 0
    }
    
    for ingredient in recipe.ingredients:
        ing_name = ingredient.name.lower()
        for nutrient, value in NUTRITION_DB.get(ing_name, {}).items():
            if nutrient in total and ingredient.quantity:
                total[nutrient] += value * (ingredient.quantity / 100)
    
    if recipe.servings:
        for key in total:
            total[key] = round(total[key] / recipe.servings, 2)
    
    return NutritionFacts(**total)

@router.get("/search/ingredient/{ingredient_name}", response_model=List[RecipeListResponse])
def search_by_ingredient(
    ingredient_name: str,
    db: Session = Depends(get_db)
):
    """Search recipes by ingredient"""
    crud = RecipeCRUD(db)
    recipes = crud.search_by_ingredient(ingredient_name)
    return recipes

@router.get("/cuisine/{cuisine_type}", response_model=List[RecipeListResponse])
def get_by_cuisine(
    cuisine_type: str,
    db: Session = Depends(get_db)
):
    """Get recipes by cuisine type"""
    crud = RecipeCRUD(db)
    recipes = crud.get_by_cuisine(cuisine_type)
    return recipes
