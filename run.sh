#!/bin/bash

# Recipe Manager API - Run Script

# Activate virtual environment
if [ -d "venv" ]; then
    echo "Activating virtual environment..."
    source venv/bin/activate
else
    echo "Virtual environment not found. Creating one..."
    python3 -m venv venv
    source venv/bin/activate
    pip install -r requirements.txt
fi

# Initialize database if not exists
if [ ! -f "data/recipes.db" ]; then
    echo "Initializing database..."
    python init_db.py
fi

echo "Starting Recipe Manager API..."
echo "API Documentation: http://localhost:8000/api/docs"
echo "Press Ctrl+C to stop the server"
echo ""

python -m uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
