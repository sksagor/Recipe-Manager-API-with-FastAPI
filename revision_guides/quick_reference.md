# Quick Revision Table

| Layer | Key Files | Purpose | Dependencies |
|-------|-----------|---------|--------------|
| **Database** | models/recipe.py | Define tables | Used by all layers |
| **Backend Core** | core/database.py | DB connection | Required by endpoints |
| **Validation** | schemas/recipe.py | Data validation | Linked to frontend types |
| **API** | recipes_simple.py | Handle requests | Needs DB & schemas |
| **App Entry** | main.py | Start server | Mounts all routers |
| **Types** | types/recipe.ts | Type safety | Must match schemas.py |
| **Services** | recipeService.ts | API calls | Depends on endpoints |
| **State** | RecipeContext.tsx | Global data | Used by all components |
| **UI** | Home.tsx | Main page | Consumes context data |
