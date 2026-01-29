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
