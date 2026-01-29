#!/bin/bash

# ====================================================
# VISUAL PROJECT REVISION GUIDE GENERATOR
# Creates visually rich, easy-to-scan project analysis
# ====================================================

set -e

# Configuration
PROJECT_ROOT=$(pwd)
OUTPUT_FILE="VISUAL_REVISION_GUIDE.md"
TIMESTAMP=$(date +"%Y-%m-%d %H:%M")
PROJECT_NAME=$(basename "$PROJECT_ROOT")

# Visual elements
CHECKMARK="✅"
WARNING="⚠️ "
CRITICAL="🔥"
IMPORTANT="⭐"
DATABASE="🗄️ "
BACKEND="🐍"
FRONTEND="⚛️ "
CONFIG="⚙️ "
TEST="🧪"
DOCS="📚"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
NC='\033[0m'

# Progress tracking
TOTAL_FILES=0
PROCESSED=0

# ====================================================
# HELPER FUNCTIONS
# ====================================================

categorize_file() {
    local file="$1"
    local ext="${file##*.}"
    
    case "$ext" in
        py)
            if [[ "$file" == *"__init__.py" ]]; then
                echo "Python Module"
            elif [[ "$file" == *"test_"* ]] || [[ "$file" == *"_test.py" ]]; then
                echo "Python Test"
            elif [[ "$file" == *"model"* ]] || [[ "$file" == *"Model"* ]]; then
                echo "Database Model"
            elif [[ "$file" == *"schema"* ]] || [[ "$file" == *"Schema"* ]]; then
                echo "Pydantic Schema"
            elif [[ "$file" == *"api"* ]] || [[ "$file" == *"endpoint"* ]] || [[ "$file" == *"route"* ]]; then
                echo "API Endpoint"
            elif [[ "$file" == *"crud"* ]] || [[ "$file" == *"Crud"* ]]; then
                echo "CRUD Operations"
            elif [[ "$file" == *"core"* ]] || [[ "$file" == *"config"* ]] || [[ "$file" == *"settings"* ]]; then
                echo "Core Configuration"
            elif [[ "$file" == *"main.py" ]] || [[ "$file" == *"app.py" ]]; then
                echo "Application Entry"
            elif [[ "$file" == *"util"* ]] || [[ "$file" == *"helper"* ]]; then
                echo "Utility Functions"
            else
                echo "Python Script"
            fi
            ;;
        ts|tsx)
            if [[ "$file" == *"type"* ]] || [[ "$file" == *"Type"* ]] || [[ "$file" == *"interface"* ]]; then
                echo "TypeScript Types"
            elif [[ "$file" == *"service"* ]] || [[ "$file" == *"Service"* ]] || [[ "$file" == *"api"* ]]; then
                echo "API Service"
            elif [[ "$file" == *"context"* ]] || [[ "$file" == *"Context"* ]] || [[ "$file" == *"store"* ]]; then
                echo "State Management"
            elif [[ "$file" == *"page"* ]] || [[ "$file" == *"Page"* ]] || [[ "$file" == *"view"* ]]; then
                echo "Page Component"
            elif [[ "$file" == *"component"* ]] || [[ "$file" == *"Component"* ]]; then
                echo "UI Component"
            elif [[ "$file" == *"hook"* ]] || [[ "$file" == *"Hook"* ]]; then
                echo "Custom Hook"
            elif [[ "$file" == *"layout"* ]] || [[ "$file" == *"Layout"* ]]; then
                echo "Layout Component"
            elif [[ "$file" == *"App.tsx" ]] || [[ "$file" == *"main.tsx" ]]; then
                echo "React Entry"
            else
                echo "TypeScript File"
            fi
            ;;
        js|jsx)
            echo "JavaScript File"
            ;;
        json)
            if [[ "$file" == *"package.json" ]]; then
                echo "Package Manifest"
            elif [[ "$file" == *"tsconfig.json" ]]; then
                echo "TypeScript Config"
            else
                echo "JSON Data"
            fi
            ;;
        sql)
            echo "SQL Script"
            ;;
        sh)
            echo "Shell Script"
            ;;
        md)
            echo "Documentation"
            ;;
        yml|yaml)
            echo "Configuration"
            ;;
        env)
            echo "Environment Variables"
            ;;
        *)
            echo "Other File"
            ;;
    esac
}

get_layer() {
    local file="$1"
    
    if [[ "$file" == *"/app/"* ]] || [[ "$file" == *"/backend/"* ]] || [[ "$file" == *"api/"* ]]; then
        echo "Backend"
    elif [[ "$file" == *"/frontend/"* ]] || [[ "$file" == *"/src/"* ]] || [[ "$file" == *"components/"* ]]; then
        echo "Frontend"
    elif [[ "$file" == *"/core/"* ]] || [[ "$file" == *"/config/"* ]] || [[ "$file" == *"/utils/"* ]]; then
        echo "Core"
    elif [[ "$file" == *"/database/"* ]] || [[ "$file" == *"/db/"* ]] || [[ "$file" == *"/data/"* ]]; then
        echo "Database"
    elif [[ "$file" == *"/tests/"* ]] || [[ "$file" == *"/test/"* ]]; then
        echo "Testing"
    elif [[ "$file" == *"/docs/"* ]] || [[ "$file" == *"/documentation/"* ]]; then
        echo "Documentation"
    elif [[ "$file" == *"/scripts/"* ]] || [[ "$file" == *"/bin/"* ]]; then
        echo "Scripts"
    else
        echo "Infrastructure"
    fi
}

get_file_icon() {
    local file="$1"
    local category="$2"
    
    case "$category" in
        "Database Model"|"SQL Script")
            echo "$DATABASE"
            ;;
        "Application Entry"|"API Endpoint"|"CRUD Operations"|"Python Script")
            echo "$BACKEND"
            ;;
        "TypeScript Types"|"API Service"|"State Management"|"Page Component"|"UI Component"|"Custom Hook"|"Layout Component"|"React Entry"|"TypeScript File")
            echo "$FRONTEND"
            ;;
        "Core Configuration"|"Package Manifest"|"Configuration"|"Environment Variables")
            echo "$CONFIG"
            ;;
        "Python Test")
            echo "$TEST"
            ;;
        "Documentation")
            echo "$DOCS"
            ;;
        *)
            if [[ "$file" == *.py ]]; then
                echo "$BACKEND"
            elif [[ "$file" == *.ts ]] || [[ "$file" == *.tsx ]]; then
                echo "$FRONTEND"
            else
                echo "📄"
            fi
            ;;
    esac
}

get_layer_with_color() {
    local layer="$1"
    
    case "$layer" in
        "Backend")
            echo "${BACKEND} Backend"
            ;;
        "Frontend")
            echo "${FRONTEND} Frontend"
            ;;
        "Database")
            echo "${DATABASE} Database"
            ;;
        "Core")
            echo "${CONFIG} Core"
            ;;
        "Testing")
            echo "${TEST} Testing"
            ;;
        "Documentation")
            echo "${DOCS} Docs"
            ;;
        *)
            echo "📦 $layer"
            ;;
    esac
}

get_visual_dependencies() {
    local file="$1"
    local category="$2"
    
    case "$category" in
        "Database Model")
            echo "└─┬→ Used by: schemas.py & endpoints"
            echo "  ├→ Links to: SQL tables"
            echo "  └→ Extends: SQLAlchemy Base"
            ;;
        "Pydantic Schema")
            echo "└─┬→ Mirror: types/recipe.ts"
            echo "  ├→ Used by: API endpoints"
            echo "  └→ Validates: request/response"
            ;;
        "API Endpoint")
            echo "└─┬→ Called by: frontend services"
            echo "  ├→ Uses: models & schemas"
            echo "  └→ Returns: JSON response"
            ;;
        "Application Entry")
            echo "└─┬→ Initializes: all routers"
            echo "  ├→ Configures: CORS"
            echo "  └→ Starts: FastAPI server"
            ;;
        "TypeScript Types")
            echo "└─┬→ Must match: schemas.py"
            echo "  ├→ Used by: all components"
            echo "  └→ Provides: type safety"
            ;;
        "API Service")
            echo "└─┬→ Calls: backend endpoints"
            echo "  ├→ Used by: context & pages"
            echo "  └→ Returns: typed data"
            ;;
        "State Management")
            echo "└─┬→ Provides: global state"
            echo "  ├→ Consumes: API services"
            echo "  └→ Used by: all components"
            ;;
        "Page Component")
            echo "└─┬→ Imports: components"
            echo "  ├→ Uses: context hooks"
            echo "  └→ Renders: UI"
            ;;
        "UI Component")
            echo "└─┬→ Receives: props"
            echo "  ├→ Emits: events"
            echo "  └→ Renders: UI"
            ;;
        *)
            echo "├─→ Check imports"
            echo "└─→ Review dependencies"
            ;;
    esac
}

get_priority_badge() {
    local file="$1"
    local filename=$(basename "$file")
    
    # Critical files
    if [[ "$filename" == "main.py" ]] || \
       [[ "$filename" == "App.tsx" ]] || \
       [[ "$filename" == "database.py" ]] || \
       [[ "$filename" == "package.json" ]] || \
       [[ "$filename" == "requirements.txt" ]]; then
        echo "${CRITICAL} CRITICAL"
    
    # Important files
    elif [[ "$file" == *"model"* ]] || \
         [[ "$file" == *"schema"* ]] || \
         [[ "$file" == *"api/"* ]] || \
         [[ "$file" == *"context/"* ]] || \
         [[ "$file" == *"types/"* ]] || \
         [[ "$file" == *"services/"* ]]; then
        echo "${IMPORTANT} IMPORTANT"
    
    # Test files
    elif [[ "$file" == *"test"* ]] || [[ "$file" == *"spec"* ]]; then
        echo "${TEST} TESTING"
    
    # Documentation
    elif [[ "$file" == *".md" ]] || [[ "$file" == *"README"* ]]; then
        echo "${DOCS} DOCS"
    
    # Configuration
    elif [[ "$file" == *".json" ]] || \
         [[ "$file" == *".yml" ]] || \
         [[ "$file" == *".yaml" ]] || \
         [[ "$file" == *".env" ]]; then
        echo "${CONFIG} CONFIG"
    
    else
        echo "📄 STANDARD"
    fi
}

get_visual_code_pattern() {
    local file="$1"
    local category="$2"
    
    if [ ! -f "$file" ]; then
        echo "📝 File not accessible"
        return
    fi
    
    case "$category" in
        "Database Model")
            grep -E "^class |__tablename__" "$file" 2>/dev/null | head -2 | \
                sed 's/class /🏗️  class /; s/__tablename__/📋 __tablename__/'
            ;;
        "Pydantic Schema")
            grep -E "^class |BaseModel" "$file" 2>/dev/null | head -2 | \
                sed 's/class /📝 class /; s/BaseModel/🔍 BaseModel/'
            ;;
        "API Endpoint")
            grep -E "@router|def " "$file" 2>/dev/null | head -2 | \
                sed 's/@router\./🌐 @router./; s/def /➡️  def /'
            ;;
        "Application Entry")
            grep -E "FastAPI|include_router|CORS" "$file" 2>/dev/null | head -2 | \
                sed 's/FastAPI/🚀 FastAPI/; s/include_router/🔗 include_router/; s/CORS/🛡️  CORS/'
            ;;
        "TypeScript Types")
            grep -E "^export|interface |type " "$file" 2>/dev/null | head -2 | \
                sed 's/export/📦 export/; s/interface/🔤 interface/; s/type/🎯 type/'
            ;;
        "API Service")
            grep -E "export const|axios|get<|post<" "$file" 2>/dev/null | head -2 | \
                sed 's/export const/📡 export const/; s/axios/🔗 axios/'
            ;;
        "State Management")
            grep -E "createContext|useState|Provider" "$file" 2>/dev/null | head -2 | \
                sed 's/createContext/🧠 createContext/; s/useState/💾 useState/'
            ;;
        *)
            # Generic visual indicators
            if [[ "$file" == *.py ]]; then
                grep -E "^def |^class |import " "$file" 2>/dev/null | head -1 | \
                    sed 's/def /🐍 def /; s/class /🏛️  class /'
            elif [[ "$file" == *.ts ]] || [[ "$file" == *.tsx ]]; then
                grep -E "^export|^import|^const" "$file" 2>/dev/null | head -1 | \
                    sed 's/export/⚛️  export/; s/import/📥 import/'
            else
                head -1 "$file" 2>/dev/null | sed 's/^/📄 /'
            fi
            ;;
    esac | tr '\n' ' ' | sed 's/  \+/ /g'
}

# ====================================================
# VISUAL TABLE GENERATION
# ====================================================

generate_visual_table() {
    echo -e "${YELLOW}📊 Generating visual analysis table...${NC}"
    
    # Create temporary file list
    local temp_files=".temp_visual_files.txt"
    
    # Find important files
    find "$PROJECT_ROOT" -type f \( \
        -name "*.py" -o \
        -name "*.ts" -o \
        -name "*.tsx" -o \
        -name "*.json" -o \
        -name "*.sql" \
    \) | \
    grep -v -E "(node_modules|venv|__pycache__|\.git|dist|build)" | \
    sed "s|$PROJECT_ROOT/||" | \
    sort > "$temp_files"
    
    TOTAL_FILES=$(wc -l < "$temp_files")
    
    # Start the output file with visual header
    cat > "$OUTPUT_FILE" << EOF
# 🎨 VISUAL PROJECT REVISION GUIDE
## 📋 $PROJECT_NAME
### 🕐 Generated: $TIMESTAMP
### 📊 Files Analyzed: $TOTAL_FILES

---

## 📋 COMPLETE FILE ANALYSIS

| Icon | File Path | Layer | Purpose | Dependencies | Priority | Code Pattern |
|:----:|-----------|-------|---------|--------------|----------|--------------|
EOF
    
    # Process each file
    while IFS= read -r rel_path; do
        ((PROCESSED++))
        
        # Show progress
        if (( PROCESSED % 10 == 0 )); then
            progress=$(( (PROCESSED * 100) / TOTAL_FILES ))
            echo -ne "${BLUE}⏳ Processing: $PROCESSED/$TOTAL_FILES ($progress%)\r${NC}"
        fi
        
        full_path="$PROJECT_ROOT/$rel_path"
        
        # Get categorization
        category=$(categorize_file "$rel_path")
        layer=$(get_layer "$rel_path")
        icon=$(get_file_icon "$rel_path" "$category")
        colored_layer=$(get_layer_with_color "$layer")
        priority=$(get_priority_badge "$rel_path")
        pattern=$(get_visual_code_pattern "$full_path" "$category")
        
        # Get purpose based on category
        case "$category" in
            "Database Model")
                purpose="Defines database table structure with SQLAlchemy"
                deps=$(get_visual_dependencies "$rel_path" "$category")
                ;;
            "Pydantic Schema")
                purpose="Validates API request/response data"
                deps=$(get_visual_dependencies "$rel_path" "$category")
                ;;
            "API Endpoint")
                purpose="Handles HTTP requests and responses"
                deps=$(get_visual_dependencies "$rel_path" "$category")
                ;;
            "Application Entry")
                purpose="Main application entry point"
                deps=$(get_visual_dependencies "$rel_path" "$category")
                ;;
            "TypeScript Types")
                purpose="TypeScript interfaces for type safety"
                deps=$(get_visual_dependencies "$rel_path" "$category")
                ;;
            "API Service")
                purpose="Functions to call backend API"
                deps=$(get_visual_dependencies "$rel_path" "$category")
                ;;
            "State Management")
                purpose="Global state management with React Context"
                deps=$(get_visual_dependencies "$rel_path" "$category")
                ;;
            "Page Component")
                purpose="Main page/screen components"
                deps=$(get_visual_dependencies "$rel_path" "$category")
                ;;
            "UI Component")
                purpose="Reusable UI components"
                deps=$(get_visual_dependencies "$rel_path" "$category")
                ;;
            *)
                purpose="Project file - check implementation"
                deps=$(get_visual_dependencies "$rel_path" "$category")
                ;;
        esac
        
        # Escape for markdown
        rel_path_escaped=$(echo "$rel_path" | sed 's/|/\\|/g')
        purpose_escaped=$(echo "$purpose" | sed 's/|/\\|/g')
        deps_escaped=$(echo -e "$deps" | sed 's/|/\\|/g' | tr '\n' ' ' | sed 's/  \+/<br>  /g')
        pattern_escaped=$(echo "$pattern" | sed 's/|/\\|/g')
        
        # Add to table with visual formatting
        echo "| $icon | \`$rel_path_escaped\` | $colored_layer | $purpose_escaped | $deps_escaped | $priority | \`$pattern_escaped\` |" >> "$OUTPUT_FILE"
        
    done < "$temp_files"
    
    echo -e "\n${GREEN}${CHECKMARK} Generated table with $PROCESSED files${NC}"
    rm -f "$temp_files"
}

# ====================================================
# VISUAL ARCHITECTURE DIAGRAM
# ====================================================

add_architecture_diagram() {
    cat >> "$OUTPUT_FILE" << EOF

---

## 🏗️ ARCHITECTURE OVERVIEW

### 🔄 Data Flow Diagram:
\`\`\`mermaid
flowchart TD
    A[👤 User Interface] --> B[🔄 React Components]
    B --> C[🧠 Context/State]
    C --> D[📡 API Services]
    D --> E[🌐 FastAPI Endpoints]
    E --> F[🔍 Pydantic Schemas]
    F --> G[🏗️ Database Models]
    G --> H[🗄️ SQL Database]
    H --> G
    G --> F
    F --> E
    E --> D
    D --> C
    C --> B
    B --> A
\`\`\`

### 📁 Layer Breakdown:

┌─────────────────────────────────────────────────────────┐
│                    LAYER ARCHITECTURE                   │
├─────────────┬───────────────────────────────────────────┤
│    LAYER    │              KEY RESPONSIBILITIES         │
├─────────────┼───────────────────────────────────────────┤
│  🗄️ Database│ • Store persistent data                  │
│             │ • Ensure data integrity                   │
│             │ • Handle transactions                     │
├─────────────┼───────────────────────────────────────────┤
│  🏗️ Models  │ • Define table structure                 │
│             │ • Map Python ↔ SQL                       │
│             │ • Handle relationships                    │
├─────────────┼───────────────────────────────────────────┤
│  🔍 Schemas │ • Validate input/output                  │
│             │ • Serialize/deserialize                   │
│             │ • Define API contracts                   │
├─────────────┼───────────────────────────────────────────┤
│  🌐 API     │ • Handle HTTP requests                   │
│             │ • Route to business logic                │
│             │ • Return JSON responses                  │
├─────────────┼───────────────────────────────────────────┤
│  📡 Services│ • Call external APIs                     │
│             │ • Handle API communication               │
│             │ • Transform data                         │
├─────────────┼───────────────────────────────────────────┤
│  🧠 State   │ • Manage global state                    │
│             │ • Share data between components          │
│             │ • Handle side effects                    │
├─────────────┼───────────────────────────────────────────┤
│  ⚛️ UI      │ • Render user interface                 │
│             │ • Handle user interactions               │
│             │ • Display data                           │
└─────────────┴───────────────────────────────────────────┘
EOF
}

# ====================================================
# VISUAL DEPENDENCY MAP
# ====================================================

add_dependency_map() {
    cat >> "$OUTPUT_FILE" << EOF

---

## 🔗 CRITICAL DEPENDENCY MAP

### 🔄 MUST MATCH (Data Contracts):
\`\`\`
┌─────────────────────┐      ┌─────────────────────┐
│    🐍 Backend       │      │    ⚛️ Frontend      │
│                     │      │                     │
│  schemas/recipe.py  │◄─────┤  types/recipe.ts    │
│                     │      │                     │
│  • title: str       │      │  • title: string    │
│  • ingredients: List│      │  • ingredients: Array│
└─────────────────────┘      └─────────────────────┘
        │                             │
        ▼                             ▼
┌─────────────────────┐      ┌─────────────────────┐
│    🗄️ Database      │      │    🧠 Context       │
│                     │      │                     │
│  recipes table      │      │  RecipeContext.tsx  │
│                     │      │                     │
│  • id INTEGER       │      │  • useState         │
│  • title TEXT       │      │  • useEffect        │
└─────────────────────┘      └─────────────────────┘
\`\`\`

### 📍 API CONNECTIONS:
\`\`\`
Frontend: http://localhost:5173
    │
    ▼ (CORS configured in main.py)
Backend:  http://localhost:8000
    │
    ▼ (Routes defined in recipes_simple.py)
Endpoints: /api/v1/recipes/*
    │
    ▼ (Service calls in recipeService.ts)
Data: JSON response
\`\`\`
EOF
}

# ====================================================
# VISUAL WORKFLOWS
# ====================================================

add_visual_workflows() {
    cat >> "$OUTPUT_FILE" << EOF

---

## 🚀 VISUAL WORKFLOWS

### 1️⃣ Adding a Recipe (CREATE):
\`\`\`
┌─────────────┐   ┌─────────────┐   ┌─────────────┐
│    👤 User  │   │   ⚛️ UI     │   │   🧠 State  │
│             │   │             │   │             │
│  Fills Form │──▶│ RecipeForm  │──▶│ Context     │
│             │   │             │   │ addRecipe() │
└─────────────┘   └─────────────┘   └──────┬──────┘
                                           │
┌─────────────┐   ┌─────────────┐   ┌──────▼──────┐
│   📡 API    │   │   🐍 Backend │   │   🗄️ DB    │
│             │   │             │   │             │
│ recipeService│◀─│ POST /recipes │◀─│ models.py   │
│ .create()   │   │             │   │ Recipe()    │
└─────────────┘   └─────────────┘   └─────────────┘
\`\`\`

### 2️⃣ Viewing Recipes (READ):
\`\`\`
┌─────────────┐   ┌─────────────┐   ┌─────────────┐
│    👤 User  │   │   ⚛️ UI     │   │   🧠 State  │
│             │   │             │   │             │
│  Visits Page│──▶│ Home.tsx    │──▶│ Context     │
│             │   │ useEffect() │   │ fetchRecipes│
└─────────────┘   └─────────────┘   └──────┬──────┘
                                           │
┌─────────────┐   ┌─────────────┐   ┌──────▼──────┐
│   📡 API    │   │   🐍 Backend │   │   🗄️ DB    │
│             │   │             │   │             │
│ recipeService│◀─│ GET /recipes │◀─│ SELECT *    │
│ .getAll()   │   │             │   │ FROM recipes│
└─────────────┘   └─────────────┘   └─────────────┘
\`\`\`

### 3️⃣ Data Validation Flow:
\`\`\`
           ┌─────────────────┐
           │    User Input   │
           │   (RecipeForm)  │
           └────────┬────────┘
                    │
           ┌────────▼────────┐
           │ TypeScript Types│
           │  RecipeFormData │
           └────────┬────────┘
                    │
           ┌────────▼────────┐
           │   API Request   │
           │   (JSON Body)   │
           └────────┬────────┘
                    │
           ┌────────▼────────┐
           │ Pydantic Schema │
           │  RecipeCreate   │
           └────────┬────────┘
                    │
           ┌────────▼────────┐
           │ Database Model  │
           │    Recipe()     │
           └────────┬────────┘
                    │
           ┌────────▼────────┐
           │   SQL Table     │
           │    recipes      │
           └─────────────────┘
\`\`\`
EOF
}

# ====================================================
# QUICK REFERENCE TABLE
# ====================================================

add_quick_reference() {
    cat >> "$OUTPUT_FILE" << EOF

---

## 📋 QUICK REFERENCE TABLE

### 🏗️ Backend Files:
| Icon | File | Purpose | Key Pattern |
|:----:|------|---------|-------------|
| $BACKEND | \`main.py\` | App entry & CORS | \`app = FastAPI()\` |
| $DATABASE | \`models/recipe.py\` | DB table definition | \`class Recipe(Base)\` |
| 🔍 | \`schemas/recipe.py\` | Data validation | \`class RecipeCreate(BaseModel)\` |
| 🌐 | \`recipes_simple.py\` | API endpoints | \`@router.get("/")\` |
| ⚙️ | \`database.py\` | DB connection | \`SessionLocal = sessionmaker()\` |

### ⚛️ Frontend Files:
| Icon | File | Purpose | Key Pattern |
|:----:|------|---------|-------------|
| 📦 | \`types/recipe.ts\` | Type definitions | \`export interface Recipe\` |
| 📡 | \`recipeService.ts\` | API calls | \`api.get<Recipe[]>('/')\` |
| 🧠 | \`RecipeContext.tsx\` | Global state | \`const [recipes, setRecipes]\` |
| 🏠 | \`Home.tsx\` | Main page | \`useEffect(() => {...}, [])\` |
| 📝 | \`RecipeForm.tsx\` | Add recipe form | \`<form onSubmit={handleSubmit}>\` |

### 🔗 Critical Connections:
| From | To | What Must Match |
|------|----|-----------------|
| \`schemas.py\` | \`types/recipe.ts\` | Field names and types |
| \`main.py\` CORS | Frontend URL | Origin permissions |
| API endpoints | Service functions | URL paths |
| DB Models | SQL Tables | Column definitions |

### 🚀 Quick Commands:
\`\`\`
# Backend
python main.py                    # 🐍 Start backend
pytest tests/                     # 🧪 Run tests
python init_db.py                 # 🗄️ Init database

# Frontend
npm start                         # ⚛️ Start dev server
npm run build                     # 🏗️ Build for production
npm test                          # 🧪 Run tests
\`\`\`
EOF
}

# ====================================================
# COLOR-CODED CHECKLIST
# ====================================================

add_checklist() {
    cat >> "$OUTPUT_FILE" << EOF

---

## ✅ COLOR-CODED REVISION CHECKLIST

### 🟢 Database Layer (Complete these first):
- [ ] $DATABASE Models define all required tables
- [ ] $DATABASE Relationships are properly configured
- [ ] $DATABASE Migration scripts exist
- [ ] $DATABASE Connection string is correct

### 🔵 Backend Layer:
- [ ] $BACKEND All API endpoints implemented
- [ ] $BACKEND Pydantic schemas validate inputs
- [ ] $BACKEND Error handling in place
- [ ] $BACKEND CORS configured for frontend
- [ ] $BACKEND Authentication if needed

### 🟡 Frontend Layer:
- [ ] $FRONTEND TypeScript interfaces match backend
- [ ] $FRONTEND Service functions call correct endpoints
- [ ] $FRONTEND Context manages state properly
- [ ] $FRONTEND Components are reusable
- [ ] $FRONTEND Error boundaries implemented

### 🟣 Integration:
- [ ] 🔗 Frontend can connect to backend
- [ ] 🔗 Data flows correctly through all layers
- [ ] 🔗 Environment variables set
- [ ] 🔗 Build scripts work

### ⚫ Testing:
- [ ] $TEST Backend tests pass
- [ ] $TEST Frontend tests pass
- [ ] $TEST Integration tests exist
- [ ] $TEST Error cases tested

---
EOF
}

# ====================================================
# MAIN FUNCTION
# ====================================================

main() {
    clear
    echo -e "${CYAN}╔════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║            🎨 VISUAL REVISION GENERATOR            ║${NC}"
    echo -e "${CYAN}║          📁 Project: $PROJECT_NAME${NC}"
    echo -e "${CYAN}╚════════════════════════════════════════════════════╝${NC}"
    echo ""
    
    # Check project structure
    echo -e "${YELLOW}🔍 Scanning project structure...${NC}"
    if [ ! -f "requirements.txt" ] && [ ! -f "package.json" ]; then
        echo -e "${RED}$WARNING Not in typical project root${NC}"
        read -p "Continue anyway? (y/n): " -n 1 -r
        echo
        [[ ! $REPLY =~ ^[Yy]$ ]] && exit 1
    fi
    
    # Generate sections
    generate_visual_table
    add_architecture_diagram
    add_dependency_map
    add_visual_workflows
    add_quick_reference
    add_checklist
    
    # Final footer
    cat >> "$OUTPUT_FILE" << EOF

## 📊 GENERATION SUMMARY
- 📅 Generated on: $TIMESTAMP
- 📁 Project: $PROJECT_NAME
- 📊 Files analyzed: $TOTAL_FILES
- 🎨 Format: Visual markdown with icons
- 📋 Use: Quick revision & onboarding

---

*✨ Tip: Copy this markdown to Google Docs for collaborative editing*
*📱 Tip: Use a markdown viewer for better visual experience*
*💾 Tip: Keep this guide updated with major changes*

---
EOF
    
    # Show completion message
    echo ""
    echo -e "${GREEN}╔════════════════════════════════════════════════════╗${NC}"
    echo -e "${GREEN}║         ${CHECKMARK} GUIDE GENERATED SUCCESSFULLY!         ║${NC}"
    echo -e "${GREEN}╚════════════════════════════════════════════════════╝${NC}"
    echo ""
    echo -e "${CYAN}📄 Output File:${NC} ${YELLOW}$OUTPUT_FILE${NC}"
    echo -e "${CYAN}📊 File Count:${NC}  ${YELLOW}$TOTAL_FILES files analyzed${NC}"
    echo ""
    echo -e "${BLUE}🎯 QUICK ACTIONS:${NC}"
    echo -e "  📖 View: ${YELLOW}cat $OUTPUT_FILE | less -R${NC}"
    echo -e "  🔍 Search: ${YELLOW}grep '🔥 CRITICAL' $OUTPUT_FILE${NC}"
    echo -e "  📋 Copy: ${YELLOW}pbcopy < $OUTPUT_FILE${NC} (macOS)"
    echo -e "  🖨️  Print: ${YELLOW}pandoc $OUTPUT_FILE -o visual_guide.pdf${NC}"
    echo ""
    echo -e "${GREEN}✨ Your visual revision guide is ready! ✨${NC}"
    echo ""
}

# Run the script
main