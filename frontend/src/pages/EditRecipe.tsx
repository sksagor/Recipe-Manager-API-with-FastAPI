import React, { useState, useEffect } from 'react';
import { useParams, useNavigate } from 'react-router-dom';
import Layout from '../components/Layout/Layout';
import { ArrowLeft, AlertCircle } from 'lucide-react';
import Card from '../components/Common/Card';
import Button from '../components/Common/Button';
import { useRecipes } from '../context/RecipeContext';
import recipeService from '../services/recipeService';
import { RecipeFormData } from '../types/recipe';

const EditRecipe: React.FC = () => {
  const { id } = useParams<{ id: string }>();
  const { updateRecipe, loading } = useRecipes();
  const [initialData, setInitialData] = useState<RecipeFormData | null>(null);
  const [fetching, setFetching] = useState(true);
  const [error, setError] = useState<string | null>(null);
  const [success, setSuccess] = useState(false);
  const navigate = useNavigate();

  useEffect(() => {
    fetchRecipeData();
  }, [id]);

  const fetchRecipeData = async () => {
    if (!id) return;
    
    setFetching(true);
    setError(null);
    try {
      const recipe = await recipeService.getRecipeById(parseInt(id));
      if (!recipe) {
        setError('Recipe not found');
        return;
      }

      // Convert backend format to frontend form data
      const formData: RecipeFormData = {
        title: recipe.title,
        description: recipe.description || '',
        cuisine_type: recipe.cuisine_type || '',
        prep_time: recipe.prep_time,
        cook_time: recipe.cook_time,
        servings: recipe.servings,
        difficulty: recipe.difficulty,
        ingredients: recipe.ingredients.map(ing => {
          let ingredient = ing.name;
          if (ing.quantity) {
            ingredient += ` ${ing.quantity}`;
            if (ing.unit) ingredient += ing.unit;
          }
          if (ing.notes) ingredient += ` (${ing.notes})`;
          return ingredient;
        }),
        instructions: recipe.steps.sort((a, b) => a.step_number - b.step_number).map(step => step.instruction)
      };
      
      setInitialData(formData);
    } catch (err: any) {
      setError('Failed to load recipe data');
      console.error(err);
    } finally {
      setFetching(false);
    }
  };

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!id || !initialData) return;
    
    setSuccess(false);
    setError(null);
    
    const form = e.target as HTMLFormElement;
    const formData = new FormData(form);
    
    try {
      // Parse form data
      const title = formData.get('title') as string;
      const description = formData.get('description') as string;
      const cuisine_type = formData.get('cuisine_type') as string;
      const difficulty = formData.get('difficulty') as string;
      
      // Parse numbers
      const prep_time = parseInt(formData.get('prep_time') as string) || 0;
      const cook_time = parseInt(formData.get('cook_time') as string) || 0;
      const servings = parseInt(formData.get('servings') as string) || 1;
      
      // Parse arrays from textarea
      const ingredientsText = formData.get('ingredients') as string;
      const instructionsText = formData.get('instructions') as string;
      
      const ingredients = ingredientsText
        .split('\n')
        .map(item => item.trim())
        .filter(item => item.length > 0);
      
      const instructions = instructionsText
        .split('\n')
        .map(item => item.trim())
        .filter(item => item.length > 0);
      
      // Validate
      if (!title.trim()) throw new Error('Title is required');
      if (!description.trim()) throw new Error('Description is required');
      if (!cuisine_type.trim()) throw new Error('Cuisine type is required');
      if (ingredients.length === 0) throw new Error('At least one ingredient is required');
      if (instructions.length === 0) throw new Error('At least one instruction is required');
      if (prep_time <= 0) throw new Error('Prep time must be greater than 0');
      if (servings <= 0) throw new Error('Servings must be greater than 0');
      
      const recipeData: RecipeFormData = {
        title,
        description,
        cuisine_type,
        prep_time,
        cook_time,
        servings,
        difficulty,
        ingredients,
        instructions
      };

      const result = await updateRecipe(parseInt(id), recipeData);
      if (result) {
        setSuccess(true);
        setTimeout(() => {
          navigate(`/recipe/${id}`);
        }, 1500);
      }
    } catch (err: any) {
      console.error('Form submission error:', err);
      setError(err.message || 'Failed to update recipe');
    }
  };

  if (fetching) {
    return (
      <Layout>
        <div className="flex items-center justify-center h-96">
          <div className="text-center">
            <div className="h-12 w-12 border-4 border-yellow-600 border-t-transparent rounded-full animate-spin mx-auto mb-4"></div>
            <p className="text-gray-600">Loading recipe data...</p>
          </div>
        </div>
      </Layout>
    );
  }

  if (error || !initialData) {
    return (
      <Layout>
        <div className="max-w-4xl mx-auto">
          <div className="text-center py-12">
            <AlertCircle className="h-16 w-16 text-red-400 mx-auto mb-4" />
            <h3 className="text-xl font-semibold text-gray-900 mb-2">
              {error || 'Recipe not found'}
            </h3>
            <Button onClick={() => navigate('/')}>
              Back to Recipes
            </Button>
          </div>
        </div>
      </Layout>
    );
  }

  if (success) {
    return (
      <Layout>
        <div className="max-w-4xl mx-auto">
          <Card className="p-8 text-center">
            <div className="h-12 w-12 bg-green-100 rounded-full flex items-center justify-center mx-auto mb-4">
              <span className="text-2xl text-green-600">✓</span>
            </div>
            <h2 className="text-2xl font-bold text-gray-900 mb-4">Recipe Updated Successfully!</h2>
            <p className="text-gray-600 mb-6">Redirecting to recipe page...</p>
          </Card>
        </div>
      </Layout>
    );
  }

  return (
    <Layout>
      <div className="max-w-4xl mx-auto">
        {/* Header */}
        <div className="flex items-center justify-between mb-8">
          <div>
            <h1 className="text-3xl font-bold text-gray-900">Edit Recipe</h1>
            <p className="text-gray-600 mt-2">Update your recipe details</p>
          </div>
          <button
            onClick={() => navigate(`/recipe/${id}`)}
            className="flex items-center text-gray-600 hover:text-gray-900 transition"
          >
            <ArrowLeft className="h-5 w-5 mr-2" />
            Back to Recipe
          </button>
        </div>

        {/* Error Message */}
        {error && (
          <div className="mb-6 p-4 bg-red-50 border border-red-200 rounded-xl">
            <div className="flex items-center">
              <AlertCircle className="h-5 w-5 text-red-500 mr-2" />
              <span className="text-red-700 font-medium">{error}</span>
            </div>
          </div>
        )}

        {/* Form Card */}
        <Card className="p-8">
          <form onSubmit={handleSubmit} className="space-y-6">
            {/* Basic Information */}
            <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
              <div>
                <label className="block text-sm font-medium text-gray-700 mb-2">Recipe Title *</label>
                <input
                  name="title"
                  required
                  defaultValue={initialData.title}
                  className="w-full px-4 py-3 border border-gray-300 rounded-xl focus:ring-2 focus:ring-yellow-500 focus:border-transparent transition duration-200 outline-none"
                  placeholder="Enter recipe title"
                />
              </div>

              <div>
                <label className="block text-sm font-medium text-gray-700 mb-2">Cuisine Type *</label>
                <input
                  name="cuisine_type"
                  required
                  defaultValue={initialData.cuisine_type}
                  className="w-full px-4 py-3 border border-gray-300 rounded-xl focus:ring-2 focus:ring-yellow-500 focus:border-transparent transition duration-200 outline-none"
                  placeholder="e.g., Italian, Mexican, Asian"
                />
              </div>

              <div>
                <label className="block text-sm font-medium text-gray-700 mb-2">Prep Time (minutes) *</label>
                <input
                  type="number"
                  name="prep_time"
                  required
                  min="1"
                  defaultValue={initialData.prep_time}
                  className="w-full px-4 py-3 border border-gray-300 rounded-xl focus:ring-2 focus:ring-yellow-500 focus:border-transparent transition duration-200 outline-none"
                />
              </div>

              <div>
                <label className="block text-sm font-medium text-gray-700 mb-2">Cook Time (minutes)</label>
                <input
                  type="number"
                  name="cook_time"
                  min="0"
                  defaultValue={initialData.cook_time}
                  className="w-full px-4 py-3 border border-gray-300 rounded-xl focus:ring-2 focus:ring-yellow-500 focus:border-transparent transition duration-200 outline-none"
                />
              </div>

              <div>
                <label className="block text-sm font-medium text-gray-700 mb-2">Servings *</label>
                <input
                  type="number"
                  name="servings"
                  required
                  min="1"
                  defaultValue={initialData.servings}
                  className="w-full px-4 py-3 border border-gray-300 rounded-xl focus:ring-2 focus:ring-yellow-500 focus:border-transparent transition duration-200 outline-none"
                />
              </div>

              <div>
                <label className="block text-sm font-medium text-gray-700 mb-2">Difficulty *</label>
                <select 
                  name="difficulty"
                  required
                  defaultValue={initialData.difficulty}
                  className="w-full px-4 py-3 border border-gray-300 rounded-xl focus:ring-2 focus:ring-yellow-500 focus:border-transparent transition duration-200 outline-none"
                >
                  <option value="Easy">Easy</option>
                  <option value="Medium">Medium</option>
                  <option value="Hard">Hard</option>
                </select>
              </div>
            </div>

            {/* Description */}
            <div>
              <label className="block text-sm font-medium text-gray-700 mb-2">Description *</label>
              <textarea
                name="description"
                required
                rows={3}
                defaultValue={initialData.description}
                className="w-full px-4 py-3 border border-gray-300 rounded-xl focus:ring-2 focus:ring-yellow-500 focus:border-transparent transition duration-200 outline-none"
                placeholder="Describe your recipe..."
              />
            </div>

            {/* Ingredients */}
            <div>
              <label className="block text-sm font-medium text-gray-700 mb-2">Ingredients *</label>
              <textarea
                name="ingredients"
                required
                rows={4}
                defaultValue={initialData.ingredients.join('\n')}
                className="w-full px-4 py-3 border border-gray-300 rounded-xl focus:ring-2 focus:ring-yellow-500 focus:border-transparent transition duration-200 outline-none"
                placeholder="Enter ingredients, one per line. Example:&#10;Spaghetti 200g&#10;Eggs 2&#10;Parmesan cheese 50g"
              />
              <p className="text-sm text-gray-500 mt-2">Enter each ingredient on a new line</p>
            </div>

            {/* Instructions */}
            <div>
              <label className="block text-sm font-medium text-gray-700 mb-2">Instructions *</label>
              <textarea
                name="instructions"
                required
                rows={5}
                defaultValue={initialData.instructions.join('\n')}
                className="w-full px-4 py-3 border border-gray-300 rounded-xl focus:ring-2 focus:ring-yellow-500 focus:border-transparent transition duration-200 outline-none"
                placeholder="Enter instructions, one step per line. Example:&#10;Boil water in a large pot&#10;Add spaghetti and cook for 10 minutes&#10;Drain and serve"
              />
              <p className="text-sm text-gray-500 mt-2">Enter each instruction step on a new line</p>
            </div>

            {/* Submit Button */}
            <div className="pt-6 border-t">
              <Button type="submit" fullWidth size="lg" isLoading={loading}>
                {loading ? 'Updating Recipe...' : 'Update Recipe'}
              </Button>
            </div>
          </form>
        </Card>
      </div>
    </Layout>
  );
};

export default EditRecipe;
