#!/bin/bash

# Test Recipe Manager API

API_URL="http://localhost:8000"

echo "Testing Recipe Manager API..."
echo "API URL: $API_URL"
echo ""

# Wait for API to be ready
echo "Waiting for API to be ready..."
for i in {1..10}; do
    if curl -s "$API_URL/health" > /dev/null; then
        echo "API is ready!"
        break
    fi
    echo "Attempt $i/10 - API not ready yet..."
    sleep 2
done

# Test endpoints
echo ""
echo "1. Testing health endpoint:"
curl -s "$API_URL/health" | python -m json.tool

echo ""
echo "2. Creating a test recipe:"
RECIPE_DATA='{
  "title": "Test Spaghetti",
  "description": "Test recipe",
  "cuisine_type": "Italian",
  "prep_time": 10,
  "cook_time": 15,
  "servings": 2,
  "difficulty": "Easy",
  "ingredients": [
    {"name": "pasta", "quantity": 200, "unit": "g"},
    {"name": "tomato", "quantity": 100, "unit": "g"}
  ],
  "steps": [
    {"step_number": 1, "instruction": "Boil pasta", "duration": 10},
    {"step_number": 2, "instruction": "Add tomatoes", "duration": 5}
  ]
}'

curl -s -X POST "$API_URL/api/v1/recipes/" \
  -H "Content-Type: application/json" \
  -d "$RECIPE_DATA" | python -m json.tool

echo ""
echo "3. Getting all recipes:"
curl -s "$API_URL/api/v1/recipes/" | python -m json.tool

echo ""
echo "✅ Test completed!"
echo "Visit $API_URL/api/docs for interactive API documentation"
