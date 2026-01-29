#!/bin/bash

echo "🚀 Recipe Manager API - Complete Setup"
echo "======================================"

# Colors for better readability
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

print_green() {
    echo -e "${GREEN}[✓] $1${NC}"
}

print_yellow() {
    echo -e "${YELLOW}[!] $1${NC}"
}

print_red() {
    echo -e "${RED}[✗] $1${NC}"
}

# Check Python
if ! command -v python3 &> /dev/null; then
    print_red "Python 3 is not installed. Please install Python 3.8+"
    exit 1
fi

PYTHON_VERSION=$(python3 --version | cut -d' ' -f2)
print_green "Found Python $PYTHON_VERSION"

# Create virtual environment
print_yellow "Creating virtual environment..."
python3 -m venv venv

if [ $? -ne 0 ]; then
    print_red "Failed to create virtual environment"
    print_yellow "Trying alternative method..."
    python3 -m venv --without-pip venv
    if [ $? -ne 0 ]; then
        print_red "Could not create virtual environment"
        print_yellow "Please install: sudo apt install python3-venv (Ubuntu) or brew install python (macOS)"
        exit 1
    fi
fi

# Activate virtual environment
print_yellow "Activating virtual environment..."
source venv/bin/activate

if [ $? -ne 0 ]; then
    print_red "Failed to activate virtual environment"
    exit 1
fi

print_green "Virtual environment activated: $(python --version)"

# Upgrade pip
print_yellow "Upgrading pip..."
pip install --upgrade pip

# ========== CREATE PROJECT STRUCTURE ==========
print_yellow "Creating project structure..."

# Create directories
mkdir -p app/{models,crud,api/v1/endpoints,core}
mkdir -p data

# Create __init__.py files
touch app/__init__.py
touch app/models/__init__.py
touch app/crud/__init__.py
touch app/api/__init__.py
touch app/api/v1/__init__.py
touch app/api/v1/endpoints/__init__.py
touch app/core/__init__.py

print_green "Directory structure created"

# ========== CREATE FILES ==========

# 1. requirements.txt
print_yellow "Creating requirements.txt..."
cat > requirements.txt << 'EOF'
fastapi==0.104.1
uvicorn[standard]==0.24.0
sqlalchemy==2.0.23
pydantic==2.5.0
pydantic-settings==2.1.0
python-multipart==0.0.6
python-dotenv==1.0.0
alembic==1.12.1
EOF

# 2. Install dependencies
print_yellow "Installing dependencies..."
pip install -r requirements.txt

# 3. .env file
print_yellow "Creating .env file..."
cat > .env << 'EOF'
# Recipe Manager API Configuration
DATABASE_URL=sqlite:///./data/recipes.db
API_V1_STR=/api/v1
PROJECT_NAME=Recipe Manager API
DEBUG=True
EOF

# 4. main.py
print_yellow "Creating app/main.py..."
cat > app/main.py << 'EOF'
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from app.api.v1.endpoints import recipes
from app.core.config import settings

app = FastAPI(
    title=settings.PROJECT_NAME,
    description="A comprehensive recipe management system",
    version="1.0.0",
    docs_url="/api/docs",
    redoc_url="/api/redoc",
    openapi_url="/api/openapi.json"
)

# CORS middleware
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Include routers
app.include_router(recipes.router, prefix="/api/v1/recipes", tags=["recipes"])

@app.get("/")
async def root():
    return {"message": "Welcome to Recipe Manager API"}

@app.get("/health")
async def health_check():
    return {"status": "healthy"}

if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8000)
EOF

# 5. config.py
print_yellow "Creating app/core/config.py..."
cat > app/core/config.py << 'EOF'
from pydantic_settings import BaseSettings
from dotenv import load_dotenv

load_dotenv()

class Settings(BaseSettings):
    API_V1_STR: str = "/api/v1"
    PROJECT_NAME: str = "Recipe Manager API"
    DEBUG: bool = False
    
    # Database settings
    DATABASE_URL: str = "sqlite:///./data/recipes.db"
    
    class Config:
        env_file = ".env"
        case_sensitive = True

settings = Settings()
EOF

# 6. database.py
print_yellow "Creating app/core/database.py..."
cat > app/core/database.py << 'EOF'
from sqlalchemy import create_engine
from sqlalchemy.ext.declarative import declarative_base
from sqlalchemy.orm import sessionmaker
from app.core.config import settings

engine = create_engine(
    settings.DATABASE_URL, 
    connect_args={"check_same_thread": False} if "sqlite" in settings.DATABASE_URL else {}
)
SessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=engine)

Base = declarative_base()

def get_db():
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()
EOF

# 7. recipe.py (models)
print_yellow "Creating app/models/recipe.py..."
cat > app/models/recipe.py << 'EOF'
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
EOF

# 8. schemas.py
print_yellow "Creating app/models/schemas.py..."
cat > app/models/schemas.py << 'EOF'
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
EOF

# 9. recipe_crud.py
print_yellow "Creating app/crud/recipe_crud.py..."
cat > app/crud/recipe_crud.py << 'EOF'
from sqlalchemy.orm import Session, joinedload
from typing import List, Optional, Dict, Any
from app.models.recipe import Recipe, Ingredient, CookingStep
from app.models.schemas import RecipeCreate, RecipeUpdate

class RecipeCRUD:
    def __init__(self, db: Session):
        self.db = db
    
    def create_recipe(self, recipe_data: RecipeCreate) -> Recipe:
        db_recipe = Recipe(
            title=recipe_data.title,
            description=recipe_data.description,
            cuisine_type=recipe_data.cuisine_type,
            prep_time=recipe_data.prep_time,
            cook_time=recipe_data.cook_time,
            servings=recipe_data.servings,
            difficulty=recipe_data.difficulty
        )
        
        self.db.add(db_recipe)
        self.db.flush()
        
        for ing_data in recipe_data.ingredients:
            ingredient = Ingredient(**ing_data.model_dump())
            db_recipe.ingredients.append(ingredient)
        
        for step_data in recipe_data.steps:
            step = CookingStep(
                **step_data.model_dump(),
                recipe_id=db_recipe.id
            )
            self.db.add(step)
        
        self.db.commit()
        self.db.refresh(db_recipe)
        return db_recipe
    
    def get_recipe(self, recipe_id: int) -> Optional[Recipe]:
        return self.db.query(Recipe).options(
            joinedload(Recipe.ingredients),
            joinedload(Recipe.steps)
        ).filter(Recipe.id == recipe_id).first()
    
    def get_recipes(
        self,
        skip: int = 0,
        limit: int = 100,
        filters: Optional[Dict[str, Any]] = None
    ) -> List[Recipe]:
        query = self.db.query(Recipe)
        
        if filters:
            if filters.get('cuisine_type'):
                query = query.filter(Recipe.cuisine_type.ilike(f"%{filters['cuisine_type']}%"))
            
            if filters.get('ingredient'):
                query = query.join(Recipe.ingredients).filter(
                    Ingredient.name.ilike(f"%{filters['ingredient']}%")
                )
            
            if filters.get('max_time'):
                query = query.filter(
                    (Recipe.prep_time + Recipe.cook_time) <= filters['max_time']
                )
            
            if filters.get('difficulty'):
                query = query.filter(Recipe.difficulty == filters['difficulty'])
            
            if filters.get('min_servings'):
                query = query.filter(Recipe.servings >= filters['min_servings'])
            
            if filters.get('max_servings'):
                query = query.filter(Recipe.servings <= filters['max_servings'])
        
        return query.offset(skip).limit(limit).all()
    
    def update_recipe(self, recipe_id: int, recipe_data: RecipeUpdate) -> Optional[Recipe]:
        db_recipe = self.get_recipe(recipe_id)
        if not db_recipe:
            return None
        
        update_data = recipe_data.model_dump(exclude_unset=True)
        
        for field, value in update_data.items():
            if field not in ['ingredients', 'steps']:
                setattr(db_recipe, field, value)
        
        if 'ingredients' in update_data:
            db_recipe.ingredients = []
            for ing_data in recipe_data.ingredients:
                ingredient = Ingredient(**ing_data.model_dump())
                db_recipe.ingredients.append(ingredient)
        
        if 'steps' in update_data:
            self.db.query(CookingStep).filter(CookingStep.recipe_id == recipe_id).delete()
            for step_data in recipe_data.steps:
                step = CookingStep(
                    **step_data.model_dump(),
                    recipe_id=recipe_id
                )
                self.db.add(step)
        
        self.db.commit()
        self.db.refresh(db_recipe)
        return db_recipe
    
    def delete_recipe(self, recipe_id: int) -> bool:
        db_recipe = self.get_recipe(recipe_id)
        if not db_recipe:
            return False
        
        self.db.delete(db_recipe)
        self.db.commit()
        return True
    
    def search_by_ingredient(self, ingredient_name: str) -> List[Recipe]:
        return self.db.query(Recipe).join(Recipe.ingredients).filter(
            Ingredient.name.ilike(f"%{ingredient_name}%")
        ).all()
    
    def get_by_cuisine(self, cuisine_type: str) -> List[Recipe]:
        return self.db.query(Recipe).filter(
            Recipe.cuisine_type.ilike(f"%{cuisine_type}%")
        ).all()
EOF

# 10. recipes.py (endpoints)
print_yellow "Creating app/api/v1/endpoints/recipes.py..."
cat > app/api/v1/endpoints/recipes.py << 'EOF'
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
EOF

# 11. init_db.py
print_yellow "Creating init_db.py..."
cat > init_db.py << 'EOF'
#!/usr/bin/env python3
from app.core.database import Base, engine
from app.models.recipe import Recipe, Ingredient, CookingStep

print("Creating database tables...")
Base.metadata.create_all(bind=engine)
print("✅ Database tables created successfully!")
print("Database file: data/recipes.db")
EOF

# 12. run.sh
print_yellow "Creating run.sh..."
cat > run.sh << 'EOF'
#!/bin/bash

# Recipe Manager API - Run Script

# Activate virtual environment
if [ -d "venv" ]; then
    echo "Activating virtual environment..."
    source venv/bin/activate
else
    echo "Virtual environment not found. Creating one..."
    python3 -m venv venv
    source venv/bin/activate
    pip install -r requirements.txt
fi

# Initialize database if not exists
if [ ! -f "data/recipes.db" ]; then
    echo "Initializing database..."
    python init_db.py
fi

echo "Starting Recipe Manager API..."
echo "API Documentation: http://localhost:8000/api/docs"
echo "Press Ctrl+C to stop the server"
echo ""

python -m uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
EOF

chmod +x run.sh

# 13. test_api.sh
print_yellow "Creating test_api.sh..."
cat > test_api.sh << 'EOF'
#!/bin/bash

# Test Recipe Manager API

API_URL="http://localhost:8000"

echo "Testing Recipe Manager API..."
echo "API URL: $API_URL"
echo ""

# Wait for API to be ready
echo "Waiting for API to be ready..."
for i in {1..10}; do
    if curl -s "$API_URL/health" > /dev/null; then
        echo "API is ready!"
        break
    fi
    echo "Attempt $i/10 - API not ready yet..."
    sleep 2
done

# Test endpoints
echo ""
echo "1. Testing health endpoint:"
curl -s "$API_URL/health" | python -m json.tool

echo ""
echo "2. Creating a test recipe:"
RECIPE_DATA='{
  "title": "Test Spaghetti",
  "description": "Test recipe",
  "cuisine_type": "Italian",
  "prep_time": 10,
  "cook_time": 15,
  "servings": 2,
  "difficulty": "Easy",
  "ingredients": [
    {"name": "pasta", "quantity": 200, "unit": "g"},
    {"name": "tomato", "quantity": 100, "unit": "g"}
  ],
  "steps": [
    {"step_number": 1, "instruction": "Boil pasta", "duration": 10},
    {"step_number": 2, "instruction": "Add tomatoes", "duration": 5}
  ]
}'

curl -s -X POST "$API_URL/api/v1/recipes/" \
  -H "Content-Type: application/json" \
  -d "$RECIPE_DATA" | python -m json.tool

echo ""
echo "3. Getting all recipes:"
curl -s "$API_URL/api/v1/recipes/" | python -m json.tool

echo ""
echo "✅ Test completed!"
echo "Visit $API_URL/api/docs for interactive API documentation"
EOF

chmod +x test_api.sh

# 14. README.md
print_yellow "Creating README.md..."
cat > README.md << 'EOF'
# Recipe Manager API

A FastAPI-based Recipe Manager with CRUD operations, ingredient tracking, and nutrition calculation.

## Quick Start

```bash
# 1. Run the setup (creates venv and installs dependencies)
./setup.sh

# 2. Initialize database
python init_db.py

# 3. Run the API
./run.sh

# 4. Test the API (in another terminal)
./test_api.sh