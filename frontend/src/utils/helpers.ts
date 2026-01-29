/**
 * Format time in minutes to readable string
 */
export const formatTime = (minutes: number): string => {
  if (!minutes && minutes !== 0) return 'N/A';
  if (minutes < 60) {
    return `${minutes} min`;
  }
  const hours = Math.floor(minutes / 60);
  const mins = minutes % 60;
  return mins > 0 ? `${hours}h ${mins}m` : `${hours}h`;
};

/**
 * Format servings
 */
export const formatServings = (servings: number): string => {
  if (!servings) return 'N/A';
  return `${servings} ${servings === 1 ? 'serving' : 'servings'}`;
};

/**
 * Capitalize first letter
 */
export const capitalize = (str: string): string => {
  if (!str) return '';
  return str.charAt(0).toUpperCase() + str.slice(1).toLowerCase();
};

/**
 * Truncate text with ellipsis
 */
export const truncateText = (text: string, maxLength: number): string => {
  if (!text) return '';
  if (text.length <= maxLength) return text;
  return text.substring(0, maxLength) + '...';
};

/**
 * Format date to readable string
 */
export const formatDate = (dateString: string): string => {
  if (!dateString) return '';
  try {
    const date = new Date(dateString);
    return date.toLocaleDateString('en-US', {
      year: 'numeric',
      month: 'short',
      day: 'numeric'
    });
  } catch {
    return '';
  }
};

/**
 * Calculate total time from prep and cook time
 */
export const calculateTotalTime = (prepTime: number, cookTime: number): number => {
  return (prepTime || 0) + (cookTime || 0);
};

/**
 * Format ingredient quantity
 */
export const formatQuantity = (quantity: number, unit: string): string => {
  if (!quantity && quantity !== 0) return '';
  const formattedQuantity = Number.isInteger(quantity) ? quantity.toString() : quantity.toFixed(1);
  return unit ? `${formattedQuantity} ${unit}` : formattedQuantity;
};
