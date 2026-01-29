#!/bin/bash

echo "🔧 Applying quick fix for buttons and recipe details..."

# Backup your Home.tsx
cp src/pages/Home.tsx src/pages/Home.tsx.backup.$(date +%s)

# Create a simple fix that addresses only the issues
cat > src/pages/Home.tsx << 'EOF'
import React, { useState, useEffect } from 'react';
import Layout from '../components/Layout/Layout';
import RecipeCard from '../components/Recipe/RecipeCard';
import Button from '../components/Common/Button';
import Modal from '../components/Common/Modal';
import RecipeForm from '../components/Recipe/RecipeForm';
import { Plus, Filter, ChefHat, AlertCircle, CheckCircle, Search, X } from 'lucide-react';
import { recipeApi } from '../services/api';

const Home: React.FC = () => {
  const [recipes, setRecipes] = useState<any[]>([]);
  const [filteredRecipes, setFilteredRecipes] = useState<any[]>([]);
  const [loading, setLoading] = useState(true);
  const [backendStatus, setBackendStatus] = useState<'checking' | 'connected' | 'disconnected'>('checking');
  const [isAddRecipeModalOpen, setIsAddRecipeModalOpen] = useState(false);
  const [isRecipeDetailsModalOpen, setIsRecipeDetailsModalOpen] = useState(false);
  const [isSubmitting, setIsSubmitting] = useState(false);
  const [searchTerm, setSearchTerm] = useState('');
  const [selectedRecipe, setSelectedRecipe] = useState<any>(null);

  // Test backend connection on component mount
  useEffect(() => {
    checkBackendConnection();
  }, []);

  // Filter recipes when search term changes
  useEffect(() => {
    if (searchTerm.trim() === '') {
      setFilteredRecipes(recipes);
    } else {
      const term = searchTerm.toLowerCase();
      const filtered = recipes.filter(recipe =>
        recipe.title.toLowerCase().includes(term) ||
        (recipe.description && recipe.description.toLowerCase().includes(term)) ||
        (recipe.cuisine_type && recipe.cuisine_type.toLowerCase().includes(term))
      );
      setFilteredRecipes(filtered);
    }
  }, [searchTerm, recipes]);

  const checkBackendConnection = async () => {
    try {
      const response = await fetch('http://localhost:8000/health');
      if (response.ok) {
        setBackendStatus('connected');
        loadRecipes();
      } else {
        setBackendStatus('disconnected');
      }
    } catch (error) {
      console.log('Backend not reachable:', error);
      setBackendStatus('disconnected');
      setLoading(false);
    }
  };

  const loadRecipes = async () => {
    try {
      const response = await recipeApi.getAll({ limit: 100 });
      setRecipes(response.data || []);
      setFilteredRecipes(response.data || []);
    } catch (error) {
      console.error('Error loading recipes:', error);
      // Use mock data if API fails
      setRecipes(getMockRecipes());
      setFilteredRecipes(getMockRecipes());
    } finally {
      setLoading(false);
    }
  };

  const getMockRecipes = () => [
    {
      id: 1,
      title: 'Spaghetti Carbonara',
      description: 'Classic Italian pasta with eggs, cheese, and pancetta',
      cuisine_type: 'Italian',
      prep_time: 10,
      cook_time: 20,
      total_time: 30,
      servings: 4,
      difficulty: 'Medium',
    },
    {
      id: 2,
      title: 'Vegetable Stir Fry',
      description: 'Quick and healthy Asian-style vegetable stir fry',
      cuisine_type: 'Asian',
      prep_time: 15,
      cook_time: 10,
      total_time: 25,
      servings: 3,
      difficulty: 'Easy',
    },
    {
      id: 3,
      title: 'Beef Wellington',
      description: 'Elegant beef tenderloin wrapped in puff pastry',
      cuisine_type: 'French',
      prep_time: 45,
      cook_time: 35,
      total_time: 80,
      servings: 6,
      difficulty: 'Hard',
    },
    {
      id: 4,
      title: 'Greek Salad',
      description: 'Fresh Mediterranean salad with feta and olives',
      cuisine_type: 'Greek',
      prep_time: 15,
      cook_time: 0,
      total_time: 15,
      servings: 4,
      difficulty: 'Easy',
    },
  ];

  // FIXED: Add Recipe button handler
  const handleAddRecipe = () => {
    console.log('DEBUG: Add Recipe button clicked');
    setIsAddRecipeModalOpen(true);
  };

  const handleCloseRecipeModal = () => {
    setIsAddRecipeModalOpen(false);
  };

  const handleRecipeSubmit = async (formData: any) => {
    setIsSubmitting(true);
    try {
      const recipeData = {
        title: formData.title,
        description: formData.description,
        cuisine_type: formData.cuisine_type,
        prep_time: parseInt(formData.prep_time) || 0,
        cook_time: parseInt(formData.cook_time) || 0,
        servings: parseInt(formData.servings) || 1,
        difficulty: formData.difficulty,
        ingredients: formData.ingredients
          .filter((ing: any) => ing.name.trim() !== '')
          .map((ing: any) => ({
            name: ing.name,
            quantity: parseFloat(ing.quantity) || 0,
            unit: ing.unit,
            notes: ing.notes,
          })),
        steps: formData.steps
          .filter((step: any) => step.instruction.trim() !== '')
          .map((step: any) => ({
            step_number: step.step_number,
            instruction: step.instruction,
            duration: parseInt(step.duration) || null,
          })),
      };

      const response = await recipeApi.create(recipeData);
      
      if (response.status === 201) {
        alert('🎉 Recipe created successfully!');
        setIsAddRecipeModalOpen(false);
        loadRecipes();
      }
    } catch (error: any) {
      console.error('Error creating recipe:', error);
      alert(`Failed to create recipe: ${error.response?.data?.detail || error.message}`);
    } finally {
      setIsSubmitting(false);
    }
  };

  // FIXED: Browse Recipes handler
  const handleBrowseRecipes = () => {
    console.log('DEBUG: Browse Recipes button clicked');
    alert('Browse Recipes feature coming soon!');
  };

  // FIXED: View All handler
  const handleViewAllRecipes = () => {
    console.log('DEBUG: View All button clicked');
    alert('View All feature coming soon!');
  };

  // FIXED: Recipe click handler - opens modal with details
  const handleRecipeClick = (recipe: any) => {
    console.log('DEBUG: Recipe clicked:', recipe.title);
    setSelectedRecipe(recipe);
    setIsRecipeDetailsModalOpen(true);
  };

  // FIXED: Close details modal
  const handleCloseDetailsModal = () => {
    setIsRecipeDetailsModalOpen(false);
    setSelectedRecipe(null);
  };

  // FIXED: Search handler
  const handleSearchChange = (e: React.ChangeEvent<HTMLInputElement>) => {
    setSearchTerm(e.target.value);
  };

  // FIXED: Clear search
  const handleClearSearch = () => {
    setSearchTerm('');
  };

  return (
    <Layout>
      {/* Add Recipe Modal */}
      <Modal
        isOpen={isAddRecipeModalOpen}
        onClose={handleCloseRecipeModal}
        title="Create New Recipe"
        size="xl"
      >
        <RecipeForm
          onSubmit={handleRecipeSubmit}
          onCancel={handleCloseRecipeModal}
          isLoading={isSubmitting}
        />
      </Modal>

      {/* Recipe Details Modal */}
      <Modal
        isOpen={isRecipeDetailsModalOpen}
        onClose={handleCloseDetailsModal}
        title={selectedRecipe ? selectedRecipe.title : 'Recipe Details'}
        size="lg"
      >
        {selectedRecipe && (
          <div className="p-6">
            <div className="mb-6">
              <h3 className="text-xl font-bold text-gray-900 mb-2">{selectedRecipe.title}</h3>
              <div className="flex items-center space-x-2 mb-4">
                <span className="px-3 py-1 bg-blue-100 text-blue-800 text-sm font-medium rounded-full">
                  {selectedRecipe.cuisine_type}
                </span>
                <span className={`px-3 py-1 text-sm font-medium rounded-full ${
                  selectedRecipe.difficulty === 'Easy'
                    ? 'bg-green-100 text-green-800'
                    : selectedRecipe.difficulty === 'Medium'
                    ? 'bg-yellow-100 text-yellow-800'
                    : 'bg-red-100 text-red-800'
                }`}>
                  {selectedRecipe.difficulty}
                </span>
              </div>
              <p className="text-gray-600 mb-4">{selectedRecipe.description}</p>
              
              <div className="grid grid-cols-3 gap-4 mb-6">
                <div className="bg-gray-50 p-4 rounded-lg">
                  <p className="text-sm text-gray-500">Prep Time</p>
                  <p className="text-lg font-semibold">{selectedRecipe.prep_time || 0} min</p>
                </div>
                <div className="bg-gray-50 p-4 rounded-lg">
                  <p className="text-sm text-gray-500">Cook Time</p>
                  <p className="text-lg font-semibold">{selectedRecipe.cook_time || 0} min</p>
                </div>
                <div className="bg-gray-50 p-4 rounded-lg">
                  <p className="text-sm text-gray-500">Servings</p>
                  <p className="text-lg font-semibold">{selectedRecipe.servings}</p>
                </div>
              </div>
              
              <div className="flex justify-end space-x-3">
                <Button
                  variant="danger"
                  onClick={() => {
                    if (window.confirm('Are you sure you want to delete this recipe?')) {
                      alert('Delete feature would go here');
                      handleCloseDetailsModal();
                    }
                  }}
                >
                  Delete Recipe
                </Button>
                <Button
                  onClick={() => {
                    alert('Edit feature would go here');
                  }}
                >
                  Edit Recipe
                </Button>
              </div>
            </div>
          </div>
        )}
      </Modal>

      {/* Backend Connection Status */}
      {backendStatus === 'disconnected' && (
        <div className="mb-6 p-4 bg-red-50 border border-red-200 rounded-xl flex items-center">
          <AlertCircle className="h-5 w-5 text-red-600 mr-3 flex-shrink-0" />
          <div>
            <p className="text-red-800 font-medium">⚠️ Backend API not connected</p>
            <p className="text-red-600 text-sm mt-1">
              Please make sure the Recipe Manager API is running on port 8000
            </p>
            <button 
              onClick={checkBackendConnection}
              className="mt-2 text-sm text-red-700 hover:text-red-900 font-medium"
            >
              Click here to retry connection
            </button>
          </div>
        </div>
      )}

      {backendStatus === 'connected' && (
        <div className="mb-6 p-4 bg-green-50 border border-green-200 rounded-xl flex items-center">
          <CheckCircle className="h-5 w-5 text-green-600 mr-3 flex-shrink-0" />
          <div>
            <p className="text-green-800 font-medium">✅ Connected to Recipe Manager API</p>
            <p className="text-green-600 text-sm">
              Backend is running at: http://localhost:8000
            </p>
          </div>
        </div>
      )}

      {/* Search Bar - FIXED WORKING */}
      <div className="mb-8">
        <div className="relative max-w-2xl mx-auto">
          <Search className="absolute left-4 top-1/2 transform -translate-y-1/2 text-gray-400 h-5 w-5" />
          <input
            type="text"
            placeholder="Search recipes by title, description, or cuisine..."
            value={searchTerm}
            onChange={handleSearchChange}
            className="w-full pl-12 pr-12 py-3 border border-gray-300 rounded-xl focus:ring-2 focus:ring-blue-500 focus:border-blue-500 text-lg"
          />
          {searchTerm && (
            <button
              onClick={handleClearSearch}
              className="absolute right-4 top-1/2 transform -translate-y-1/2 text-gray-400 hover:text-gray-600"
            >
              <X className="h-5 w-5" />
            </button>
          )}
        </div>
        
        {searchTerm && (
          <p className="text-center text-gray-600 mt-2">
            Found {filteredRecipes.length} recipe{filteredRecipes.length !== 1 ? 's' : ''} matching "{searchTerm}"
          </p>
        )}
      </div>

      {/* Hero Section */}
      <div className="text-center mb-12">
        <h1 className="text-5xl font-bold mb-6">
          <span className="text-blue-600">Recipe</span>
          <span className="text-gray-900">Manager</span>
        </h1>
        <p className="text-xl text-gray-600 max-w-3xl mx-auto mb-8">
          Your personal digital cookbook. Organize, discover, and share your favorite recipes.
        </p>
        <div className="flex flex-col sm:flex-row justify-center gap-4">
          {/* FIXED: Add Recipe Button */}
          <Button 
            size="lg" 
            onClick={handleAddRecipe}
            className="flex items-center justify-center"
          >
            <Plus className="h-5 w-5 mr-2" />
            Add New Recipe
          </Button>
          {/* FIXED: Browse Recipes Button */}
          <Button 
            variant="secondary" 
            size="lg" 
            onClick={handleBrowseRecipes}
            className="flex items-center justify-center"
          >
            <Filter className="h-5 w-5 mr-2" />
            Browse Recipes
          </Button>
        </div>
      </div>

      {/* Featured Recipes */}
      <div className="mb-12">
        <div className="flex items-center justify-between mb-8">
          <h2 className="text-3xl font-bold text-gray-900">Featured Recipes</h2>
          {/* FIXED: View All Button */}
          <Button variant="outline" onClick={handleViewAllRecipes}>
            View All
          </Button>
        </div>
        
        {loading ? (
          <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-6">
            {[1, 2, 3, 4].map((i) => (
              <div key={i} className="bg-gray-100 rounded-2xl p-6 animate-pulse h-64"></div>
            ))}
          </div>
        ) : (
          <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-6">
            {filteredRecipes.map((recipe) => (
              // FIXED: Recipe Card with onClick
              <div 
                key={recipe.id} 
                className="bg-white rounded-2xl shadow-sm border border-gray-200 p-6 cursor-pointer hover:shadow-md transition-shadow"
                onClick={() => handleRecipeClick(recipe)}
              >
                <div className="flex justify-between items-start mb-4">
                  <div className="flex-1">
                    <h3 className="text-xl font-bold text-gray-900 mb-2 line-clamp-1">
                      {recipe.title}
                    </h3>
                    <span className="inline-block px-3 py-1 bg-blue-100 text-blue-800 text-sm font-medium rounded-full">
                      {recipe.cuisine_type}
                    </span>
                  </div>
                  <span className={`px-3 py-1 text-sm font-medium rounded-full ${
                    recipe.difficulty === 'Easy'
                      ? 'bg-green-100 text-green-800'
                      : recipe.difficulty === 'Medium'
                      ? 'bg-yellow-100 text-yellow-800'
                      : 'bg-red-100 text-red-800'
                  }`}>
                    {recipe.difficulty}
                  </span>
                </div>
                
                <p className="text-gray-600 mb-4 line-clamp-2">
                  {recipe.description}
                </p>
                
                <div className="flex items-center justify-between text-sm text-gray-500">
                  <div className="flex items-center">
                    <span className="mr-4">⏱️ {recipe.total_time || ((recipe.prep_time || 0) + (recipe.cook_time || 0))} min</span>
                    <span>👥 {recipe.servings} servings</span>
                  </div>
                  <span>👨‍🍳 {recipe.difficulty}</span>
                </div>
              </div>
            ))}
          </div>
        )}
      </div>
    </Layout>
  );
};

export default Home;
