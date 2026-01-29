import React, { createContext, useContext, useState, ReactNode } from 'react';
import { Recipe, RecipeFormData, RecipeContextType } from '../types/recipe';
import recipeService from '../services/recipeService';

const RecipeContext = createContext<RecipeContextType | undefined>(undefined);

export const useRecipes = () => {
  const context = useContext(RecipeContext);
  if (!context) {
    throw new Error('useRecipes must be used within a RecipeProvider');
  }
  return context;
};

interface RecipeProviderProps {
  children: ReactNode;
}

export const RecipeProvider: React.FC<RecipeProviderProps> = ({ children }) => {
  const [recipes, setRecipes] = useState<Recipe[]>([]);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState<string | null>(null);

  const fetchRecipes = async () => {
    setLoading(true);
    setError(null);
    try {
      const data = await recipeService.getAllRecipes();
      setRecipes(data);
    } catch (err: any) {
      setError('Failed to fetch recipes');
      console.error('Fetch error:', err);
    } finally {
      setLoading(false);
    }
  };

  const addRecipe = async (recipeData: RecipeFormData) => {
    setLoading(true);
    setError(null);
    try {
      const newRecipe = await recipeService.createRecipe(recipeData);
      if (newRecipe) {
        setRecipes(prev => [...prev, newRecipe]);
      }
      return newRecipe;
    } catch (err: any) {
      setError('Failed to add recipe');
      console.error('Add recipe error:', err);
      throw err;
    } finally {
      setLoading(false);
    }
  };

  const updateRecipe = async (id: number, recipeData: RecipeFormData) => {
    setLoading(true);
    setError(null);
    try {
      const updatedRecipe = await recipeService.updateRecipe(id, recipeData);
      if (updatedRecipe) {
        setRecipes(prev => prev.map(recipe => 
          recipe.id === id ? updatedRecipe : recipe
        ));
      }
      return updatedRecipe;
    } catch (err: any) {
      setError('Failed to update recipe');
      console.error('Update recipe error:', err);
      throw err;
    } finally {
      setLoading(false);
    }
  };

  const deleteRecipe = async (id: number) => {
    setLoading(true);
    setError(null);
    try {
      const success = await recipeService.deleteRecipe(id);
      if (success) {
        setRecipes(prev => prev.filter(recipe => recipe.id !== id));
      }
    } catch (err: any) {
      setError('Failed to delete recipe');
      console.error('Delete recipe error:', err);
      throw err;
    } finally {
      setLoading(false);
    }
  };

  const searchRecipes = async (query: string) => {
    setLoading(true);
    setError(null);
    try {
      const results = await recipeService.searchRecipes(query);
      setRecipes(results);
    } catch (err: any) {
      setError('Failed to search recipes');
      console.error('Search error:', err);
    } finally {
      setLoading(false);
    }
  };

  return (
    <RecipeContext.Provider value={{
      recipes,
      loading,
      error,
      fetchRecipes,
      addRecipe,
      updateRecipe,
      deleteRecipe,
      searchRecipes
    }}>
      {children}
    </RecipeContext.Provider>
  );
};
