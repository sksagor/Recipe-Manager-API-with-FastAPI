import React, { useState, useEffect } from 'react';
import { useParams, useNavigate } from 'react-router-dom';
import { 
  Clock, 
  Users, 
  ChefHat, 
  Flame, 
  Edit, 
  Trash2, 
  ArrowLeft,
  Clock as PrepIcon,
  ChefHat as CookIcon,
  ListOrdered,
  ShoppingCart
} from 'lucide-react';
import Card from '../Common/Card';
import Button from '../Common/Button';
import recipeService from '../../services/recipeService';
import { Recipe } from '../../types/recipe';

const RecipeDetails: React.FC = () => {
  const { id } = useParams<{ id: string }>();
  const navigate = useNavigate();
  const [recipe, setRecipe] = useState<Recipe | null>(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);
  const [isDeleting, setIsDeleting] = useState(false);

  useEffect(() => {
    fetchRecipe();
  }, [id]);

  const fetchRecipe = async () => {
    if (!id) return;
    
    setLoading(true);
    setError(null);
    try {
      const data = await recipeService.getRecipeById(parseInt(id));
      setRecipe(data);
    } catch (err) {
      setError('Failed to load recipe details');
      console.error(err);
    } finally {
      setLoading(false);
    }
  };

  const formatTime = (minutes: number): string => {
    if (!minutes && minutes !== 0) return 'N/A';
    if (minutes < 60) {
      return `${minutes} min`;
    }
    const hours = Math.floor(minutes / 60);
    const mins = minutes % 60;
    return mins > 0 ? `${hours}h ${mins}m` : `${hours}h`;
  };

  const formatServings = (servings: number): string => {
    if (!servings) return 'N/A';
    return `${servings} ${servings === 1 ? 'serving' : 'servings'}`;
  };

  const formatIngredient = (ingredient: any): string => {
    let result = ingredient.name;
    if (ingredient.quantity) {
      result += ` ${ingredient.quantity}`;
      if (ingredient.unit) {
        result += ingredient.unit;
      }
    }
    if (ingredient.notes) {
      result += ` (${ingredient.notes})`;
    }
    return result;
  };

  const handleEdit = () => {
    navigate(`/edit-recipe/${id}`);
  };

  const handleDelete = async () => {
    if (!recipe || !id) return;
    
    if (window.confirm('Are you sure you want to delete this recipe? This action cannot be undone.')) {
      setIsDeleting(true);
      try {
        await recipeService.deleteRecipe(parseInt(id));
        navigate('/');
      } catch (err) {
        console.error('Error deleting recipe:', err);
        setError('Failed to delete recipe');
      } finally {
        setIsDeleting(false);
      }
    }
  };

  if (loading) {
    return (
      <div className="flex items-center justify-center h-96">
        <div className="text-center">
          <div className="h-12 w-12 border-4 border-yellow-600 border-t-transparent rounded-full animate-spin mx-auto mb-4"></div>
          <p className="text-gray-600">Loading recipe details...</p>
        </div>
      </div>
    );
  }

  if (error || !recipe) {
    return (
      <div className="text-center py-12">
        <ChefHat className="h-16 w-16 text-gray-400 mx-auto mb-4" />
        <h3 className="text-xl font-semibold text-gray-900 mb-2">
          {error || 'Recipe not found'}
        </h3>
        <Button variant="secondary" onClick={() => navigate('/')}>
          <ArrowLeft className="h-5 w-5 mr-2" />
          Back to Recipes
        </Button>
      </div>
    );
  }

  const difficultyColors = {
    Easy: 'bg-green-100 text-green-800',
    Medium: 'bg-yellow-100 text-yellow-800',
    Hard: 'bg-red-100 text-red-800',
  };

  return (
    <div className="max-w-4xl mx-auto">
      {/* Back Button */}
      <Button
        variant="secondary"
        onClick={() => navigate('/')}
        className="mb-6"
      >
        <ArrowLeft className="h-5 w-5 mr-2" />
        Back to Recipes
      </Button>

      <Card className="mb-6">
        {/* Header with Actions */}
        <div className="flex justify-between items-start mb-6">
          <div>
            <h1 className="text-3xl font-bold text-gray-900 mb-2">{recipe.title}</h1>
            <p className="text-gray-600">{recipe.description}</p>
          </div>
          <div className="flex space-x-2">
            <Button variant="outline" onClick={handleEdit}>
              <Edit className="h-4 w-4 mr-2" />
              Edit
            </Button>
            <Button variant="danger" onClick={handleDelete} isLoading={isDeleting}>
              <Trash2 className="h-4 w-4 mr-2" />
              Delete
            </Button>
          </div>
        </div>

        {/* Recipe Info */}
        <div className="grid grid-cols-2 md:grid-cols-4 gap-4 mb-8">
          <div className="bg-gray-50 rounded-xl p-4 text-center">
            <div className="flex items-center justify-center mb-2">
              <PrepIcon className="h-6 w-6 text-yellow-600 mr-2" />
              <span className="font-semibold">Prep Time</span>
            </div>
            <p className="text-xl font-bold">{formatTime(recipe.prep_time)}</p>
          </div>
          
          <div className="bg-gray-50 rounded-xl p-4 text-center">
            <div className="flex items-center justify-center mb-2">
              <CookIcon className="h-6 w-6 text-yellow-600 mr-2" />
              <span className="font-semibold">Cook Time</span>
            </div>
            <p className="text-xl font-bold">{formatTime(recipe.cook_time)}</p>
          </div>
          
          <div className="bg-gray-50 rounded-xl p-4 text-center">
            <div className="flex items-center justify-center mb-2">
              <Clock className="h-6 w-6 text-yellow-600 mr-2" />
              <span className="font-semibold">Total Time</span>
            </div>
            <p className="text-xl font-bold">{formatTime(recipe.total_time)}</p>
          </div>
          
          <div className="bg-gray-50 rounded-xl p-4 text-center">
            <div className="flex items-center justify-center mb-2">
              <Users className="h-6 w-6 text-yellow-600 mr-2" />
              <span className="font-semibold">Servings</span>
            </div>
            <p className="text-xl font-bold">{formatServings(recipe.servings)}</p>
          </div>
        </div>

        {/* Tags */}
        <div className="flex flex-wrap gap-2 mb-8">
          <span className={`px-4 py-2 rounded-full font-semibold ${difficultyColors[recipe.difficulty as keyof typeof difficultyColors]}`}>
            {recipe.difficulty}
          </span>
          {recipe.cuisine_type && (
            <span className="px-4 py-2 bg-blue-100 text-blue-800 rounded-full font-semibold">
              {recipe.cuisine_type}
            </span>
          )}
        </div>

        {/* Ingredients */}
        <div className="mb-8">
          <div className="flex items-center mb-4">
            <ShoppingCart className="h-6 w-6 text-yellow-600 mr-2" />
            <h2 className="text-2xl font-bold text-gray-900">Ingredients</h2>
          </div>
          <ul className="space-y-2">
            {recipe.ingredients.map((ingredient, index) => (
              <li key={index} className="flex items-start">
                <span className="text-yellow-600 mr-3">•</span>
                <span className="text-gray-700">{formatIngredient(ingredient)}</span>
              </li>
            ))}
          </ul>
        </div>

        {/* Instructions */}
        <div>
          <div className="flex items-center mb-4">
            <ListOrdered className="h-6 w-6 text-yellow-600 mr-2" />
            <h2 className="text-2xl font-bold text-gray-900">Instructions</h2>
          </div>
          <div className="space-y-6">
            {recipe.steps && recipe.steps.length > 0 ? (
              recipe.steps.map((step, index) => (
                <div key={step.id} className="flex gap-4">
                  <div className="bg-yellow-600 text-white font-bold rounded-lg w-10 h-10 flex items-center justify-center flex-shrink-0">
                    {step.step_number}
                  </div>
                  <div className="pt-2 flex-1">
                    <p className="text-gray-700">{step.instruction}</p>
                    {step.duration && (
                      <p className="text-sm text-gray-500 mt-1">
                        ⏱️ {formatTime(step.duration)}
                      </p>
                    )}
                  </div>
                </div>
              ))
            ) : (
              <p className="text-gray-500 italic">No instructions available.</p>
            )}
          </div>
        </div>

        {/* Metadata */}
        <div className="mt-8 pt-8 border-t text-sm text-gray-500">
          <p>Created: {new Date(recipe.created_at).toLocaleDateString()}</p>
          <p>Last updated: {new Date(recipe.updated_at).toLocaleDateString()}</p>
        </div>
      </Card>
    </div>
  );
};

export default RecipeDetails;
