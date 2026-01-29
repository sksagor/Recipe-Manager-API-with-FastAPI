import { recipeApi, testConnection } from './api';
import { Recipe, RecipeFormData } from '../types/recipe';

class RecipeService {
  constructor() {
    // Test connection on initialization
    testConnection();
  }

  async getAllRecipes(): Promise<Recipe[]> {
    try {
      console.log('Fetching recipes from backend...');
      const response = await recipeApi.getAll();
      console.log('Recipes fetched:', response.data);
      return response.data;
    } catch (error: any) {
      console.error('Error fetching recipes:', error);
      console.error('Error details:', error.response?.data);
      console.error('Error status:', error.response?.status);
      return [];
    }
  }

  async getRecipeById(id: number): Promise<Recipe | null> {
    try {
      const response = await recipeApi.getById(id);
      return response.data;
    } catch (error: any) {
      console.error(`Error fetching recipe ${id}:`, error.response?.data || error.message);
      return null;
    }
  }

  async createRecipe(recipeData: RecipeFormData): Promise<Recipe | null> {
    try {
      console.log('Creating recipe data:', recipeData);
      
      // Prepare data exactly as backend expects - SIMPLE ARRAYS
      const requestData = {
        title: recipeData.title,
        description: recipeData.description,
        cuisine_type: recipeData.cuisine_type,
        prep_time: recipeData.prep_time,
        cook_time: recipeData.cook_time || 0,
        servings: recipeData.servings,
        difficulty: recipeData.difficulty,
        // Send as simple arrays for the backend to parse
        ingredients: recipeData.ingredients,
        instructions: recipeData.instructions
      };
      
      console.log('Sending to API:', requestData);
      
      const response = await recipeApi.create(requestData);
      console.log('Recipe created successfully:', response.data);
      return response.data;
    } catch (error: any) {
      console.error('Full error object:', error);
      console.error('Error response:', error.response);
      console.error('Error data:', error.response?.data);
      console.error('Error status:', error.response?.status);
      console.error('Error message:', error.message);
      
      // Show detailed error message
      let errorMessage = 'Failed to create recipe';
      if (error.response?.data?.detail) {
        if (Array.isArray(error.response.data.detail)) {
          // If it's an array of validation errors
          errorMessage = error.response.data.detail
            .map((err: any) => `${err.loc?.join('.')}: ${err.msg}`)
            .join('\n');
        } else {
          errorMessage = error.response.data.detail;
        }
      } else if (error.message) {
        errorMessage = error.message;
      }
      
      alert(`Error: ${errorMessage}`);
      return null;
    }
  }

  async updateRecipe(id: number, recipeData: RecipeFormData): Promise<Recipe | null> {
    try {
      const requestData = {
        title: recipeData.title,
        description: recipeData.description,
        cuisine_type: recipeData.cuisine_type,
        prep_time: recipeData.prep_time,
        cook_time: recipeData.cook_time || 0,
        servings: recipeData.servings,
        difficulty: recipeData.difficulty,
        ingredients: recipeData.ingredients,
        instructions: recipeData.instructions
      };
      
      const response = await recipeApi.update(id, requestData);
      return response.data;
    } catch (error: any) {
      console.error(`Error updating recipe ${id}:`, error.response?.data || error.message);
      alert(`Failed to update recipe: ${error.response?.data?.detail || error.message}`);
      return null;
    }
  }

  async deleteRecipe(id: number): Promise<boolean> {
    try {
      await recipeApi.delete(id);
      console.log(`Recipe ${id} deleted successfully`);
      return true;
    } catch (error: any) {
      console.error(`Error deleting recipe ${id}:`, error.response?.data || error.message);
      alert(`Failed to delete recipe: ${error.response?.data?.detail || error.message}`);
      return false;
    }
  }

  async searchRecipes(query: string): Promise<Recipe[]> {
    try {
      const response = await recipeApi.search(query);
      return response.data;
    } catch (error: any) {
      console.error('Error searching recipes:', error.response?.data || error.message);
      // If search endpoint doesn't exist, filter locally
      const allRecipes = await this.getAllRecipes();
      if (!query.trim()) return allRecipes;
      
      const lowercaseQuery = query.toLowerCase();
      return allRecipes.filter(recipe => 
        recipe.title.toLowerCase().includes(lowercaseQuery) ||
        recipe.description?.toLowerCase().includes(lowercaseQuery) ||
        recipe.cuisine_type?.toLowerCase().includes(lowercaseQuery) ||
        recipe.ingredients.some(ing => ing.name.toLowerCase().includes(lowercaseQuery))
      );
    }
  }

  async getRecipesByCuisine(cuisine: string): Promise<Recipe[]> {
    try {
      const response = await recipeApi.filterByCuisine(cuisine);
      return response.data;
    } catch (error: any) {
      console.error(`Error fetching ${cuisine} recipes:`, error.response?.data || error.message);
      // If filter endpoint doesn't exist, filter locally
      const allRecipes = await this.getAllRecipes();
      return allRecipes.filter(recipe => 
        recipe.cuisine_type?.toLowerCase() === cuisine.toLowerCase()
      );
    }
  }
}

export default new RecipeService();
