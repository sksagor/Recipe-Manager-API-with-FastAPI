import React, { useEffect, useState } from 'react';
import { useNavigate, useSearchParams } from 'react-router-dom';
import Layout from '../components/Layout/Layout';
import RecipeCard from '../components/Recipe/RecipeCard';
import Button from '../components/Common/Button';
import { Plus, Filter, TrendingUp, Star, ChefHat, Search } from 'lucide-react';
import { useRecipes } from '../context/RecipeContext';

const Home: React.FC = () => {
  const { recipes, loading, error, fetchRecipes, searchRecipes } = useRecipes();
  const [searchParams, setSearchParams] = useSearchParams();
  const [searchQuery, setSearchQuery] = useState(searchParams.get('search') || '');
  const [selectedCuisine, setSelectedCuisine] = useState<string | null>(null);
  const navigate = useNavigate();

  useEffect(() => {
    fetchRecipes();
  }, []);

  useEffect(() => {
    if (searchQuery) {
      searchRecipes(searchQuery);
    } else {
      fetchRecipes();
    }
  }, [searchQuery]);

  const handleSearch = (e: React.FormEvent) => {
    e.preventDefault();
    if (searchQuery.trim()) {
      setSearchParams({ search: searchQuery });
      searchRecipes(searchQuery);
    } else {
      setSearchParams({});
      fetchRecipes();
    }
  };

  const handleAddRecipe = () => {
    navigate('/add-recipe');
  };

  const handleViewAll = () => {
    setSearchQuery('');
    setSelectedCuisine(null);
    setSearchParams({});
    fetchRecipes();
  };

  const filteredRecipes = selectedCuisine
    ? recipes.filter(recipe => recipe.cuisine_type?.toLowerCase() === selectedCuisine.toLowerCase())
    : recipes;

  const cuisineTypes = Array.from(new Set(recipes.map(r => r.cuisine_type).filter(Boolean))) as string[];

  if (loading && recipes.length === 0) {
    return (
      <Layout>
        <div className="flex items-center justify-center h-96">
          <div className="text-center">
            <div className="h-12 w-12 border-4 border-yellow-600 border-t-transparent rounded-full animate-spin mx-auto mb-4"></div>
            <p className="text-gray-600">Loading recipes...</p>
          </div>
        </div>
      </Layout>
    );
  }

  return (
    <Layout>
      {/* Hero Section */}
      <div className="text-center mb-12">
        <h1 className="text-5xl font-bold mb-6">
          <span className="bg-gradient-to-r from-yellow-600 to-orange-600 bg-clip-text text-transparent">Discover & Create</span>
          <br />
          <span className="text-gray-900">Amazing Recipes</span>
        </h1>
        <p className="text-xl text-gray-600 max-w-3xl mx-auto mb-8">
          Your personal digital cookbook. Organize, discover, and share your favorite recipes with beautiful visuals and detailed instructions.
        </p>
        <div className="flex justify-center space-x-4">
          <Button size="lg" className="flex items-center" onClick={handleAddRecipe}>
            <Plus className="h-5 w-5 mr-2" />
            Add New Recipe
          </Button>
          <Button variant="secondary" size="lg" className="flex items-center" onClick={handleViewAll}>
            <Filter className="h-5 w-5 mr-2" />
            Browse All Recipes ({recipes.length})
          </Button>
        </div>
      </div>

      {/* Search Bar */}
      <div className="mb-8">
        <form onSubmit={handleSearch} className="max-w-2xl mx-auto">
          <div className="relative">
            <Search className="absolute left-4 top-1/2 transform -translate-y-1/2 text-gray-400 h-5 w-5" />
            <input
              type="search"
              value={searchQuery}
              onChange={(e) => setSearchQuery(e.target.value)}
              placeholder="Search recipes by name, ingredient, or cuisine..."
              className="w-full pl-12 pr-4 py-3 bg-white border border-gray-300 rounded-2xl focus:ring-2 focus:ring-yellow-500 focus:border-transparent outline-none transition duration-200 shadow-sm"
            />
            <button 
              type="submit" 
              className="absolute right-3 top-1/2 transform -translate-y-1/2 text-yellow-600 font-medium hover:text-yellow-700"
            >
              Search
            </button>
          </div>
        </form>
      </div>

      {/* Stats */}
      <div className="grid grid-cols-1 md:grid-cols-3 gap-6 mb-12">
        <div className="bg-gradient-to-r from-yellow-50 to-yellow-100 rounded-2xl p-6 text-center">
          <TrendingUp className="h-12 w-12 text-yellow-600 mx-auto mb-4" />
          <h3 className="text-3xl font-bold text-gray-900">{recipes.length}</h3>
          <p className="text-gray-600">Recipes Available</p>
        </div>
        <div className="bg-gradient-to-r from-blue-50 to-blue-100 rounded-2xl p-6 text-center">
          <ChefHat className="h-12 w-12 text-blue-600 mx-auto mb-4" />
          <h3 className="text-3xl font-bold text-gray-900">{cuisineTypes.length}</h3>
          <p className="text-gray-600">Cuisine Types</p>
        </div>
        <div className="bg-gradient-to-r from-green-50 to-green-100 rounded-2xl p-6 text-center">
          <Star className="h-12 w-12 text-green-600 mx-auto mb-4" />
          <h3 className="text-3xl font-bold text-gray-900">4.8</h3>
          <p className="text-gray-600">Average Rating</p>
        </div>
      </div>

      {/* Cuisine Filter */}
      {cuisineTypes.length > 0 && (
        <div className="mb-12">
          <h2 className="text-3xl font-bold text-gray-900 mb-8">Browse by Cuisine</h2>
          <div className="flex flex-wrap gap-4">
            <button
              onClick={handleViewAll}
              className={`px-6 py-3 rounded-xl font-medium transition duration-300 ${
                !selectedCuisine 
                  ? 'bg-yellow-600 text-white shadow-md' 
                  : 'bg-gray-100 text-gray-700 hover:bg-gray-200'
              }`}
            >
              All Cuisines
            </button>
            
            {cuisineTypes.slice(0, 10).map((cuisine) => (
              <button
                key={cuisine}
                onClick={() => setSelectedCuisine(cuisine)}
                className={`px-6 py-3 rounded-xl font-medium transition duration-300 ${
                  selectedCuisine === cuisine
                    ? 'bg-yellow-600 text-white shadow-md' 
                    : 'bg-gray-100 text-gray-700 hover:bg-gray-200'
                }`}
              >
                {cuisine}
              </button>
            ))}
          </div>
        </div>
      )}

      {/* Recipes Grid */}
      <div className="mb-12">
        <div className="flex items-center justify-between mb-8">
          <h2 className="text-3xl font-bold text-gray-900">
            {searchQuery ? `Search Results for "${searchQuery}"` : 
             selectedCuisine ? `${selectedCuisine} Recipes` : 'All Recipes'}
            <span className="text-lg text-gray-600 ml-2">({filteredRecipes.length})</span>
          </h2>
          {(searchQuery || selectedCuisine) && (
            <Button variant="outline" onClick={handleViewAll}>
              View All Recipes
            </Button>
          )}
        </div>
        
        {filteredRecipes.length === 0 ? (
          <div className="text-center py-12">
            <ChefHat className="h-16 w-16 text-gray-400 mx-auto mb-4" />
            <h3 className="text-xl font-semibold text-gray-900 mb-2">
              {searchQuery ? `No recipes found for "${searchQuery}"` : 
               selectedCuisine ? `No ${selectedCuisine} recipes found` : 'No recipes yet'}
            </h3>
            <p className="text-gray-600 mb-4">
              {searchQuery || selectedCuisine 
                ? 'Try a different search or add a new recipe!' 
                : 'Be the first to add a recipe!'}
            </p>
            <Button onClick={handleAddRecipe}>
              <Plus className="h-5 w-5 mr-2" />
              Add Your First Recipe
            </Button>
          </div>
        ) : (
          <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-6">
            {filteredRecipes.map((recipe) => (
              <RecipeCard key={recipe.id} recipe={recipe} />
            ))}
          </div>
        )}
      </div>
    </Layout>
  );
};

export default Home;
