import React from 'react';
import Layout from '../components/Layout/Layout';
import RecipeDetails from '../components/Recipe/RecipeDetails';

const RecipeDetailsPage: React.FC = () => {
  return (
    <Layout>
      <RecipeDetails />
    </Layout>
  );
};

export default RecipeDetailsPage;
