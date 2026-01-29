export interface Ingredient {
  id: number;
  name: string;
  quantity?: number;
  unit?: string;
  notes?: string;
}

export interface CookingStep {
  id: number;
  recipe_id: number;
  step_number: number;
  instruction: string;
  duration?: number;
}

export interface Recipe {
  id: number;
  title: string;
  description?: string;
  cuisine_type?: string;
  prep_time: number;
  cook_time: number;
  total_time: number;
  servings: number;
  difficulty: string;
  created_at: string;
  updated_at: string;
  ingredients: Ingredient[];
  steps: CookingStep[];
}

// Frontend-friendly form data
export interface RecipeFormData {
  title: string;
  description: string;
  cuisine_type: string;
  prep_time: number;
  cook_time: number;
  servings: number;
  difficulty: string;
  ingredients: string[];  // Simple array for frontend
  instructions: string[]; // Simple array for frontend
}

export interface RecipeContextType {
  recipes: Recipe[];
  loading: boolean;
  error: string | null;
  fetchRecipes: () => Promise<void>;
  addRecipe: (recipe: RecipeFormData) => Promise<void>;
  updateRecipe: (id: number, recipe: RecipeFormData) => Promise<void>;
  deleteRecipe: (id: number) => Promise<void>;
  searchRecipes: (query: string) => Promise<void>;
}
