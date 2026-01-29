from pydantic import BaseModel
from typing import List, Optional
from datetime import datetime

class IngredientBase(BaseModel):
    name: str
    quantity: Optional[float] = None
    unit: Optional[str] = None
    notes: Optional[str] = None

class CookingStepBase(BaseModel):
    step_number: int
    instruction: str
    duration: Optional[int] = None

class IngredientCreate(IngredientBase):
    pass

class CookingStepCreate(CookingStepBase):
    pass

class RecipeBase(BaseModel):
    title: str
    description: Optional[str] = None
    cuisine_type: Optional[str] = None
    prep_time: Optional[int] = None
    cook_time: Optional[int] = None
    servings: Optional[int] = None
    difficulty: Optional[str] = None

class RecipeCreate(RecipeBase):
    ingredients: List[IngredientCreate] = []
    steps: List[CookingStepCreate] = []

class RecipeUpdate(BaseModel):
    title: Optional[str] = None
    description: Optional[str] = None
    cuisine_type: Optional[str] = None
    prep_time: Optional[int] = None
    cook_time: Optional[int] = None
    servings: Optional[int] = None
    difficulty: Optional[str] = None
    ingredients: Optional[List[IngredientCreate]] = None
    steps: Optional[List[CookingStepCreate]] = None

class IngredientResponse(IngredientBase):
    id: int
    
    class Config:
        from_attributes = True

class CookingStepResponse(CookingStepBase):
    id: int
    recipe_id: int
    
    class Config:
        from_attributes = True

class RecipeResponse(RecipeBase):
    id: int
    total_time: int
    created_at: datetime
    updated_at: datetime
    ingredients: List[IngredientResponse] = []
    steps: List[CookingStepResponse] = []
    
    class Config:
        from_attributes = True

class RecipeListResponse(BaseModel):
    id: int
    title: str
    cuisine_type: Optional[str] = None
    total_time: int
    servings: Optional[int] = None
    difficulty: Optional[str] = None

class NutritionFacts(BaseModel):
    calories: Optional[float] = None
    protein: Optional[float] = None
    carbs: Optional[float] = None
    fat: Optional[float] = None
    fiber: Optional[float] = None
