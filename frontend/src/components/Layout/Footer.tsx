import React from 'react';
import { ChefHat, Github, Heart } from 'lucide-react';

const Footer: React.FC = () => {
  return (
    <footer className="bg-gradient-to-r from-gray-900 to-gray-800 text-white mt-20">
      <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-12">
        <div className="grid grid-cols-1 md:grid-cols-4 gap-8">
          {/* Brand */}
          <div className="space-y-4">
            <div className="flex items-center space-x-3">
              <ChefHat className="h-8 w-8 text-yellow-400" />
              <span className="text-2xl font-bold">RecipeManager</span>
            </div>
            <p className="text-gray-400">
              Your digital recipe book for organizing, discovering, and sharing culinary creations.
            </p>
          </div>

          {/* Links */}
          <div>
            <h3 className="text-lg font-semibold mb-4">Explore</h3>
            <ul className="space-y-2">
              <li><a href="/" className="text-gray-400 hover:text-white transition">Browse Recipes</a></li>
              <li><a href="/add-recipe" className="text-gray-400 hover:text-white transition">Add Recipe</a></li>
              <li><a href="#" className="text-gray-400 hover:text-white transition">Seasonal Specials</a></li>
              <li><a href="#" className="text-gray-400 hover:text-white transition">Chef's Picks</a></li>
            </ul>
          </div>

          <div>
            <h3 className="text-lg font-semibold mb-4">Resources</h3>
            <ul className="space-y-2">
              <li><a href="#" className="text-gray-400 hover:text-white transition">Cooking Tips</a></li>
              <li><a href="#" className="text-gray-400 hover:text-white transition">Nutrition Guide</a></li>
              <li><a href="#" className="text-gray-400 hover:text-white transition">Meal Planning</a></li>
              <li><a href="#" className="text-gray-400 hover:text-white transition">Blog</a></li>
            </ul>
          </div>

          <div>
            <h3 className="text-lg font-semibold mb-4">Connect</h3>
            <ul className="space-y-2">
              <li><a href="#" className="text-gray-400 hover:text-white transition">Contact Us</a></li>
              <li><a href="#" className="text-gray-400 hover:text-white transition">Support</a></li>
              <li><a href="#" className="text-gray-400 hover:text-white transition">API Docs</a></li>
              <li className="flex items-center space-x-2">
                <a href="#" className="text-gray-400 hover:text-white transition flex items-center">
                  <Github className="h-5 w-5 mr-2" />
                  GitHub
                </a>
              </li>
            </ul>
          </div>
        </div>

        <div className="border-t border-gray-700 mt-8 pt-8 text-center text-gray-400">
          <p className="flex items-center justify-center">
            Made with <Heart className="h-4 w-4 mx-1 text-red-500 fill-current" /> for food lovers everywhere
          </p>
          <p className="mt-2">© {new Date().getFullYear()} RecipeManager. All recipes reserved.</p>
        </div>
      </div>
    </footer>
  );
};

export default Footer;
