import React from 'react';
import { Clock, Users, ChefHat, Flame, Edit, Trash2 } from 'lucide-react';
import Card from '../Common/Card';
import { useNavigate } from 'react-router-dom';
import { useRecipes } from '../../context/RecipeContext';

interface RecipeCardProps {
  recipe: {
    id: number;
    title: string;
    description?: string;
    cuisine_type?: string;
    prep_time: number;
    cook_time: number;
    total_time: number;
    servings?: number;
    difficulty?: string;
    ingredients?: any[];
  };
}

const RecipeCard: React.FC<RecipeCardProps> = ({ recipe }) => {
  const navigate = useNavigate();
  const { deleteRecipe } = useRecipes();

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

  const difficultyColors = {
    Easy: 'bg-green-100 text-green-800',
    Medium: 'bg-yellow-100 text-yellow-800',
    Hard: 'bg-red-100 text-red-800',
  };

  // Get first few ingredients for preview
  const getIngredientPreview = () => {
    if (!recipe.ingredients || recipe.ingredients.length === 0) return '';
    const ingredients = recipe.ingredients.slice(0, 3).map(ing => ing.name);
    return ingredients.join(', ') + (recipe.ingredients.length > 3 ? '...' : '');
  };

  const handleViewDetails = (e: React.MouseEvent) => {
    e.stopPropagation();
    navigate(`/recipe/${recipe.id}`);
  };

  const handleEdit = (e: React.MouseEvent) => {
    e.stopPropagation();
    navigate(`/edit-recipe/${recipe.id}`);
  };

  const handleDelete = async (e: React.MouseEvent) => {
    e.stopPropagation();
    if (window.confirm(`Are you sure you want to delete "${recipe.title}"?`)) {
      await deleteRecipe(recipe.id);
    }
  };

  return (
    <Card 
      className="relative h-full group"
      hoverEffect
    >
      {/* Action Buttons (hover to show) */}
      <div className="absolute top-3 right-3 flex space-x-2 opacity-0 group-hover:opacity-100 transition-opacity duration-300 z-10">
        <button
          onClick={handleEdit}
          className="bg-white p-2 rounded-full shadow-md hover:shadow-lg transition hover:bg-gray-50"
          title="Edit recipe"
        >
          <Edit className="h-4 w-4 text-gray-600" />
        </button>
        <button
          onClick={handleDelete}
          className="bg-white p-2 rounded-full shadow-md hover:shadow-lg transition hover:bg-red-50"
          title="Delete recipe"
        >
          <Trash2 className="h-4 w-4 text-red-600" />
        </button>
      </div>

      {/* Clickable content */}
      <div onClick={handleViewDetails} className="cursor-pointer">
        <div className="h-48 bg-gradient-to-br from-yellow-100 to-orange-100 rounded-xl mb-4 flex items-center justify-center">
          <ChefHat className="h-16 w-16 text-yellow-600 opacity-50" />
        </div>
        
        <div className="space-y-3">
          {/* Title and Badge */}
          <div className="flex items-start justify-between">
            <h3 className="text-xl font-bold text-gray-900 line-clamp-1">{recipe.title}</h3>
            {recipe.difficulty && (
              <span className={`px-3 py-1 rounded-full text-xs font-semibold ${difficultyColors[recipe.difficulty as keyof typeof difficultyColors] || 'bg-gray-100 text-gray-800'}`}>
                {recipe.difficulty}
              </span>
            )}
          </div>
          
          {/* Description */}
          {recipe.description && (
            <p className="text-gray-600 text-sm line-clamp-2">{recipe.description}</p>
          )}
          
          {/* Ingredient Preview */}
          {recipe.ingredients && recipe.ingredients.length > 0 && (
            <p className="text-gray-500 text-xs line-clamp-1">
              🛒 {getIngredientPreview()}
            </p>
          )}
          
          {/* Cuisine */}
          {recipe.cuisine_type && (
            <span className="inline-block px-3 py-1 bg-blue-50 text-blue-700 rounded-full text-xs font-medium">
              {recipe.cuisine_type}
            </span>
          )}
          
          {/* Stats */}
          <div className="flex items-center justify-between pt-4 border-t border-gray-100">
            <div className="flex items-center space-x-4 text-sm text-gray-600">
              <div className="flex items-center">
                <Clock className="h-4 w-4 mr-1" />
                <span>{formatTime(recipe.total_time)}</span>
              </div>
              
              {recipe.servings && (
                <div className="flex items-center">
                  <Users className="h-4 w-4 mr-1" />
                  <span>{formatServings(recipe.servings)}</span>
                </div>
              )}
            </div>
            
            <div className="flex items-center text-sm text-gray-600">
              <Flame className="h-4 w-4 mr-1" />
              <span>Nutrition</span>
            </div>
          </div>
        </div>
      </div>
    </Card>
  );
};

export default RecipeCard;
