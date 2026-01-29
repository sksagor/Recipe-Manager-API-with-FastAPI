import axios from 'axios';

const API_BASE_URL = 'http://localhost:8000/api/v1';

const api = axios.create({
  baseURL: API_BASE_URL,
  headers: {
    'Content-Type': 'application/json',
  },
});

// Recipe API endpoints - Updated for your database structure
export const recipeApi = {
  // Get all recipes
  getAll: () => api.get('/recipes'),
  
  // Get single recipe by ID
  getById: (id: number) => api.get(`/recipes/${id}`),
  
  // Create new recipe - expects simple arrays
  create: (data: any) => api.post('/recipes', data),
  
  // Update recipe
  update: (id: number, data: any) => api.put(`/recipes/${id}`, data),
  
  // Delete recipe
  delete: (id: number) => api.delete(`/recipes/${id}`),
  
  // Search recipes
  search: (query: string) => api.get(`/recipes/search?q=${encodeURIComponent(query)}`),
  
  // Filter by cuisine
  filterByCuisine: (cuisine: string) => api.get(`/recipes/cuisine/${cuisine}`),
};

// Test the connection
export const testConnection = async () => {
  try {
    const response = await axios.get('http://localhost:8000/');
    console.log('Backend connection:', response.data);
    return true;
  } catch (error) {
    console.error('Backend connection failed:', error);
    return false;
  }
};

export default api;
