import React from 'react';
import { useForm, useFieldArray } from 'react-hook-form';
import { zodResolver } from '@hookform/resolvers/zod';
import { z } from 'zod';
import { Plus, Trash2 } from 'lucide-react';
import { RecipeFormData } from '../../types/recipe';
import Button from '../Common/Button';

const recipeSchema = z.object({
  title: z.string().min(1, 'Title is required').max(100),
  description: z.string().min(1, 'Description is required').max(500),
  ingredients: z.array(z.string().min(1, 'Ingredient cannot be empty')).min(1, 'At least one ingredient is required'),
  instructions: z.array(z.string().min(1, 'Instruction cannot be empty')).min(1, 'At least one instruction is required'),
  prep_time: z.number().min(1, 'Prep time must be at least 1 minute'),
  cook_time: z.number().min(0, 'Cook time cannot be negative'),
  servings: z.number().min(1, 'Servings must be at least 1'),
  difficulty: z.enum(['Easy', 'Medium', 'Hard']),
  cuisine_type: z.string().min(1, 'Cuisine type is required'),
});

interface RecipeFormProps {
  initialData?: RecipeFormData;
  onSubmit: (data: RecipeFormData) => Promise<void>;
  isLoading?: boolean;
  submitText?: string;
}

const RecipeForm: React.FC<RecipeFormProps> = ({
  initialData,
  onSubmit,
  isLoading = false,
  submitText = 'Save Recipe'
}) => {
  const defaultValues: RecipeFormData = initialData || {
    title: '',
    description: '',
    ingredients: [''],
    instructions: [''],
    prep_time: 10,
    cook_time: 20,
    servings: 4,
    difficulty: 'Medium',
    cuisine_type: '',
  };

  const {
    register,
    control,
    handleSubmit,
    formState: { errors },
  } = useForm<RecipeFormData>({
    resolver: zodResolver(recipeSchema),
    defaultValues,
  });

  const {
    fields: ingredientFields,
    append: appendIngredient,
    remove: removeIngredient,
  } = useFieldArray({
    control,
    name: 'ingredients',
  });

  const {
    fields: instructionFields,
    append: appendInstruction,
    remove: removeInstruction,
  } = useFieldArray({
    control,
    name: 'instructions',
  });

  const handleFormSubmit = async (data: RecipeFormData) => {
    try {
      await onSubmit(data);
    } catch (error) {
      console.error('Form submission error:', error);
    }
  };

  return (
    <form onSubmit={handleSubmit(handleFormSubmit)} className="space-y-6">
      {/* Basic Information */}
      <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
        <div>
          <label className="form-label">Recipe Title *</label>
          <input
            {...register('title')}
            className="form-input"
            placeholder="Enter recipe title"
          />
          {errors.title && (
            <p className="mt-1 text-sm text-red-600">{errors.title.message}</p>
          )}
        </div>

        <div>
          <label className="form-label">Cuisine Type *</label>
          <input
            {...register('cuisine_type')}
            className="form-input"
            placeholder="e.g., Italian, Mexican, Asian"
          />
          {errors.cuisine_type && (
            <p className="mt-1 text-sm text-red-600">{errors.cuisine_type.message}</p>
          )}
        </div>

        <div>
          <label className="form-label">Prep Time (minutes) *</label>
          <input
            type="number"
            {...register('prep_time', { valueAsNumber: true })}
            className="form-input"
            min="1"
          />
          {errors.prep_time && (
            <p className="mt-1 text-sm text-red-600">{errors.prep_time.message}</p>
          )}
        </div>

        <div>
          <label className="form-label">Cook Time (minutes)</label>
          <input
            type="number"
            {...register('cook_time', { valueAsNumber: true })}
            className="form-input"
            min="0"
          />
          {errors.cook_time && (
            <p className="mt-1 text-sm text-red-600">{errors.cook_time.message}</p>
          )}
        </div>

        <div>
          <label className="form-label">Servings *</label>
          <input
            type="number"
            {...register('servings', { valueAsNumber: true })}
            className="form-input"
            min="1"
          />
          {errors.servings && (
            <p className="mt-1 text-sm text-red-600">{errors.servings.message}</p>
          )}
        </div>

        <div>
          <label className="form-label">Difficulty *</label>
          <select {...register('difficulty')} className="form-input">
            <option value="Easy">Easy</option>
            <option value="Medium">Medium</option>
            <option value="Hard">Hard</option>
          </select>
          {errors.difficulty && (
            <p className="mt-1 text-sm text-red-600">{errors.difficulty.message}</p>
          )}
        </div>
      </div>

      {/* Description */}
      <div>
        <label className="form-label">Description *</label>
        <textarea
          {...register('description')}
          className="form-input h-32"
          placeholder="Describe your recipe..."
        />
        {errors.description && (
          <p className="mt-1 text-sm text-red-600">{errors.description.message}</p>
        )}
      </div>

      {/* Ingredients */}
      <div>
        <div className="flex items-center justify-between mb-4">
          <label className="form-label">Ingredients *</label>
          <Button
            type="button"
            variant="outline"
            size="sm"
            onClick={() => appendIngredient('')}
          >
            <Plus className="h-4 w-4 mr-1" />
            Add Ingredient
          </Button>
        </div>
        {ingredientFields.map((field, index) => (
          <div key={field.id} className="flex items-center gap-2 mb-2">
            <span className="text-gray-500 w-6">{index + 1}.</span>
            <input
              {...register(`ingredients.${index}`)}
              className="form-input flex-1"
              placeholder={`Ingredient ${index + 1}`}
            />
            {ingredientFields.length > 1 && (
              <button
                type="button"
                onClick={() => removeIngredient(index)}
                className="p-2 text-red-600 hover:bg-red-50 rounded-lg"
              >
                <Trash2 className="h-5 w-5" />
              </button>
            )}
          </div>
        ))}
        {errors.ingredients && (
          <p className="mt-1 text-sm text-red-600">{errors.ingredients.message}</p>
        )}
      </div>

      {/* Instructions */}
      <div>
        <div className="flex items-center justify-between mb-4">
          <label className="form-label">Instructions *</label>
          <Button
            type="button"
            variant="outline"
            size="sm"
            onClick={() => appendInstruction('')}
          >
            <Plus className="h-4 w-4 mr-1" />
            Add Step
          </Button>
        </div>
        {instructionFields.map((field, index) => (
          <div key={field.id} className="mb-4">
            <div className="flex items-start gap-4">
              <div className="bg-primary-100 text-primary-800 font-bold rounded-lg w-8 h-8 flex items-center justify-center flex-shrink-0">
                {index + 1}
              </div>
              <textarea
                {...register(`instructions.${index}`)}
                className="form-input flex-1 h-24"
                placeholder={`Step ${index + 1}`}
              />
              {instructionFields.length > 1 && (
                <button
                  type="button"
                  onClick={() => removeInstruction(index)}
                  className="p-2 text-red-600 hover:bg-red-50 rounded-lg mt-2"
                >
                  <Trash2 className="h-5 w-5" />
                </button>
              )}
            </div>
          </div>
        ))}
        {errors.instructions && (
          <p className="mt-1 text-sm text-red-600">{errors.instructions.message}</p>
        )}
      </div>

      {/* Submit Button */}
      <div className="pt-6 border-t">
        <Button type="submit" fullWidth size="lg" isLoading={isLoading}>
          {submitText}
        </Button>
      </div>
    </form>
  );
};

export default RecipeForm;
