import React, { useState } from 'react';
import { useNavigate } from 'react-router-dom';
import Layout from '../components/Layout/Layout';
import { ArrowLeft, CheckCircle } from 'lucide-react';
import Card from '../components/Common/Card';
import Button from '../components/Common/Button';
import { useRecipes } from '../context/RecipeContext';

const AddRecipe: React.FC = () => {
  const { addRecipe, loading } = useRecipes();
  const navigate = useNavigate();
  const [success, setSuccess] = useState(false);

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    setSuccess(false);
    
    const formData = new FormData(e.target as HTMLFormElement);
    
    // Parse ingredients and instructions
    const ingredients = (formData.get('ingredients') as string)
      .split('\n')
      .map(i => i.trim())
      .filter(i => i.length > 0);
    
    const instructions = (formData.get('instructions') as string)
      .split('\n')
      .map(i => i.trim())
      .filter(i => i.length > 0);
    
    const recipeData = {
      title: formData.get('title') as string,
      description: formData.get('description') as string,
      ingredients: ingredients,
      instructions: instructions,
      prep_time: parseInt(formData.get('prep_time') as string),
      cook_time: parseInt(formData.get('cook_time') as string) || 0,
      servings: parseInt(formData.get('servings') as string),
      difficulty: formData.get('difficulty') as string,
      cuisine_type: formData.get('cuisine_type') as string,
    };

    console.log('Submitting recipe:', recipeData);

    try {
      const result = await addRecipe(recipeData);
      if (result) {
        setSuccess(true);
        // Reset form
        (e.target as HTMLFormElement).reset();
        // Show success message for 3 seconds, then redirect
        setTimeout(() => {
          navigate('/');
        }, 2000);
      }
    } catch (error) {
      console.error('Error adding recipe:', error);
    }
  };

  if (success) {
    return (
      <Layout>
        <div className="max-w-4xl mx-auto">
          <Card className="p-8 text-center">
            <CheckCircle className="h-16 w-16 text-green-500 mx-auto mb-4" />
            <h2 className="text-2xl font-bold text-gray-900 mb-4">Recipe Added Successfully!</h2>
            <p className="text-gray-600 mb-6">Your recipe has been saved to the database.</p>
            <p className="text-gray-500 text-sm">Redirecting to home page...</p>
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
            <h1 className="text-3xl font-bold text-gray-900">Add New Recipe</h1>
            <p className="text-gray-600 mt-2">Share your culinary creation with the world</p>
          </div>
          <button
            onClick={() => navigate('/')}
            className="flex items-center text-gray-600 hover:text-gray-900 transition"
          >
            <ArrowLeft className="h-5 w-5 mr-2" />
            Back to Recipes
          </button>
        </div>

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
                  className="w-full px-4 py-3 border border-gray-300 rounded-xl focus:ring-2 focus:ring-yellow-500 focus:border-transparent transition duration-200 outline-none"
                  placeholder="Enter recipe title"
                />
              </div>

              <div>
                <label className="block text-sm font-medium text-gray-700 mb-2">Cuisine Type *</label>
                <input
                  name="cuisine_type"
                  required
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
                  defaultValue="10"
                  className="w-full px-4 py-3 border border-gray-300 rounded-xl focus:ring-2 focus:ring-yellow-500 focus:border-transparent transition duration-200 outline-none"
                />
              </div>

              <div>
                <label className="block text-sm font-medium text-gray-700 mb-2">Cook Time (minutes)</label>
                <input
                  type="number"
                  name="cook_time"
                  min="0"
                  defaultValue="20"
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
                  defaultValue="4"
                  className="w-full px-4 py-3 border border-gray-300 rounded-xl focus:ring-2 focus:ring-yellow-500 focus:border-transparent transition duration-200 outline-none"
                />
              </div>

              <div>
                <label className="block text-sm font-medium text-gray-700 mb-2">Difficulty *</label>
                <select 
                  name="difficulty"
                  required
                  defaultValue="Medium"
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
                className="w-full px-4 py-3 border border-gray-300 rounded-xl focus:ring-2 focus:ring-yellow-500 focus:border-transparent transition duration-200 outline-none"
                placeholder="Describe your recipe..."
                defaultValue="A delicious homemade recipe"
              />
            </div>

            {/* Ingredients */}
            <div>
              <label className="block text-sm font-medium text-gray-700 mb-2">Ingredients *</label>
              <textarea
                name="ingredients"
                required
                rows={4}
                className="w-full px-4 py-3 border border-gray-300 rounded-xl focus:ring-2 focus:ring-yellow-500 focus:border-transparent transition duration-200 outline-none"
                placeholder="Enter ingredients, one per line. Example:&#10;Spaghetti 200g&#10;Eggs 2&#10;Parmesan cheese 50g"
                defaultValue="Ingredient 1\nIngredient 2\nIngredient 3"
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
                className="w-full px-4 py-3 border border-gray-300 rounded-xl focus:ring-2 focus:ring-yellow-500 focus:border-transparent transition duration-200 outline-none"
                placeholder="Enter instructions, one step per line. Example:&#10;Boil water in a large pot&#10;Add spaghetti and cook for 10 minutes&#10;Drain and serve"
                defaultValue="Step 1\nStep 2\nStep 3"
              />
              <p className="text-sm text-gray-500 mt-2">Enter each instruction step on a new line</p>
            </div>

            {/* Submit Button */}
            <div className="pt-6 border-t">
              <Button type="submit" fullWidth size="lg" isLoading={loading}>
                {loading ? 'Saving Recipe...' : 'Create Recipe'}
              </Button>
            </div>
          </form>
        </Card>
      </div>
    </Layout>
  );
};

export default AddRecipe;
