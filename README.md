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


# Recipe Manager Frontend - COMPLETE VERSION

A fully functional, modern frontend for the Recipe Manager API with all features working.

## ✅ **FIXED ISSUES**

1. **✅ Search Functionality** - Now works with live API search
2. **✅ Add New Recipe** - Complete form with validation
3. **✅ Browse Recipes** - Shows all recipes with filtering
4. **✅ Recipe Details** - Complete view with all information
5. **✅ Edit Recipe** - Full edit functionality
6. **✅ Delete Recipe** - With confirmation dialog
7. **✅ View All Button** - Works properly
8. **✅ Cuisine Filtering** - Filter by cuisine type

## 🚀 **Features**

### **Core Features**
- 🔍 **Live Search** - Search recipes by title or ingredients
- ➕ **Add Recipe** - Full form with ingredient/instruction management
- 📝 **Edit Recipe** - Edit any recipe
- 🗑️ **Delete Recipe** - With confirmation
- 👁️ **View Details** - Complete recipe details page
- 🏷️ **Filter by Cuisine** - Browse by cuisine type
- 📱 **Responsive Design** - Mobile-friendly

### **Technical Features**
- 🎯 **TypeScript** - Full type safety
- 🔄 **React Context** - State management
- 📡 **Axios** - API integration
- 🎨 **Tailwind CSS** - Modern styling
- ✅ **Form Validation** - React Hook Form + Zod
- ⚡ **Vite** - Fast build tool

# Recipe Manager Frontend - COMPLETE VERSION

A fully functional, modern frontend for the Recipe Manager API with all features working.

## ✅ **FIXED ISSUES**

1. **✅ Search Functionality** - Now works with live API search
2. **✅ Add New Recipe** - Complete form with validation
3. **✅ Browse Recipes** - Shows all recipes with filtering
4. **✅ Recipe Details** - Complete view with all information
5. **✅ Edit Recipe** - Full edit functionality
6. **✅ Delete Recipe** - With confirmation dialog
7. **✅ View All Button** - Works properly
8. **✅ Cuisine Filtering** - Filter by cuisine type

## 🚀 **Features**

### **Core Features**
- 🔍 **Live Search** - Search recipes by title or ingredients
- ➕ **Add Recipe** - Full form with ingredient/instruction management
- 📝 **Edit Recipe** - Edit any recipe
- 🗑️ **Delete Recipe** - With confirmation
- 👁️ **View Details** - Complete recipe details page
- 🏷️ **Filter by Cuisine** - Browse by cuisine type
- 📱 **Responsive Design** - Mobile-friendly

### **Technical Features**
- 🎯 **TypeScript** - Full type safety
- 🔄 **React Context** - State management
- 📡 **Axios** - API integration
- 🎨 **Tailwind CSS** - Modern styling
- ✅ **Form Validation** - React Hook Form + Zod
- ⚡ **Vite** - Fast build tool

# #To start FAST api Backend -
uvicorn app.main:app --reload

# To start Frontend
cd frontend
Vite (Modern/Fast)	npm run dev


## 🏗️ **Project Structure**

recipe_manager/
app/
├── main.py              # FastAPI entry point
├── models/              # Database models (SQLAlchemy)
│   ├── recipe.py        # Recipe table definition
│   └── schemas.py       # Pydantic validation schemas
├── api/v1/endpoints/    # REST API endpoints
│   ├── recipes.py       # Advanced endpoints
│   └── recipes_simple.py # Basic endpoints
├── crud/                # Database operations
│   └── recipe_crud.py   # CRUD functions
└── core/                # Configuration
    ├── config.py        # Settings
    └── database.py      # DB connection
frontend/src/
├── App.tsx              # Root component
├── main.tsx             # Entry point
├── types/               # TypeScript interfaces
│   └── recipe.ts        # Recipe data types
├── services/            # API services
│   ├── api.ts           # Axios config
│   └── recipeService.ts # Recipe API calls
├── context/             # State management
│   └── RecipeContext.tsx # Global state
├── pages/               # Page components
│   ├── Home.tsx         # Main page
│   ├── AddRecipe.tsx    # Create recipe
│   ├── EditRecipe.tsx   # Update recipe
│   └── RecipeDetails.tsx # View recipe
├── components/          # UI components
│   ├── Recipe/          # Recipe-specific
│   ├── Common/          # Reusable
│   └── Layout/          # Page layout
└── utils/               # Helper functions
    └── helpers.ts       # Utilities