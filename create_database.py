#!/usr/bin/env python3
# create_database.py - Simple database setup

import sqlite3
import os
from datetime import datetime

def create_database():
    print("🗄️  Creating Recipe Manager Database")
    print("=" * 40)
    
    # Create data directory if not exists
    os.makedirs("data", exist_ok=True)
    
    # Connect to SQLite database (creates file if doesn't exist)
    conn = sqlite3.connect("data/recipes.db")
    cursor = conn.cursor()
    
    print("1. Creating tables...")
    
    # Create recipes table
    cursor.execute('''
    CREATE TABLE IF NOT EXISTS recipes (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        description TEXT,
        cuisine_type TEXT,
        prep_time INTEGER,
        cook_time INTEGER,
        servings INTEGER,
        difficulty TEXT,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
    )
    ''')
    
    # Create ingredients table
    cursor.execute('''
    CREATE TABLE IF NOT EXISTS ingredients (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        quantity REAL,
        unit TEXT,
        notes TEXT
    )
    ''')
    
    # Create cooking_steps table
    cursor.execute('''
    CREATE TABLE IF NOT EXISTS cooking_steps (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        recipe_id INTEGER NOT NULL,
        step_number INTEGER NOT NULL,
        instruction TEXT NOT NULL,
        duration INTEGER,
        FOREIGN KEY (recipe_id) REFERENCES recipes (id)
    )
    ''')
    
    # Create recipe_ingredient association table
    cursor.execute('''
    CREATE TABLE IF NOT EXISTS recipe_ingredient (
        recipe_id INTEGER,
        ingredient_id INTEGER,
        PRIMARY KEY (recipe_id, ingredient_id),
        FOREIGN KEY (recipe_id) REFERENCES recipes (id),
        FOREIGN KEY (ingredient_id) REFERENCES ingredients (id)
    )
    ''')
    
    print("✅ Tables created successfully!")
    
    # Insert sample data
    print("\n2. Adding sample recipes...")
    
    # Recipe 1: Spaghetti Carbonara
    cursor.execute('''
    INSERT INTO recipes (title, description, cuisine_type, prep_time, cook_time, servings, difficulty)
    VALUES (?, ?, ?, ?, ?, ?, ?)
    ''', ('Spaghetti Carbonara', 
          'Classic Italian pasta with eggs and pancetta',
          'Italian', 15, 20, 4, 'Medium'))
    
    recipe1_id = cursor.lastrowid
    
    # Ingredients for recipe 1
    ingredients1 = [
        ('Spaghetti', 400, 'g', ''),
        ('Eggs', 3, 'pieces', 'large'),
        ('Pancetta', 150, 'g', 'diced'),
        ('Parmesan', 100, 'g', 'grated'),
        ('Black Pepper', 2, 'tsp', 'freshly ground'),
        ('Salt', 1, 'tsp', '')
    ]
    
    ingredient_ids = []
    for name, quantity, unit, notes in ingredients1:
        cursor.execute('''
        INSERT INTO ingredients (name, quantity, unit, notes)
        VALUES (?, ?, ?, ?)
        ''', (name, quantity, unit, notes))
        ingredient_ids.append(cursor.lastrowid)
    
    # Link ingredients to recipe
    for ing_id in ingredient_ids:
        cursor.execute('''
        INSERT INTO recipe_ingredient (recipe_id, ingredient_id)
        VALUES (?, ?)
        ''', (recipe1_id, ing_id))
    
    # Steps for recipe 1
    steps1 = [
        (1, 'Bring a large pot of salted water to boil', 5),
        (2, 'Cook spaghetti according to package instructions', 10),
        (3, 'While pasta cooks, fry pancetta until crispy', 5),
        (4, 'Mix eggs with grated parmesan and black pepper', 2),
        (5, 'Drain pasta, reserving some pasta water', 1),
        (6, 'Combine everything and mix quickly', 2)
    ]
    
    for step_num, instruction, duration in steps1:
        cursor.execute('''
        INSERT INTO cooking_steps (recipe_id, step_number, instruction, duration)
        VALUES (?, ?, ?, ?)
        ''', (recipe1_id, step_num, instruction, duration))
    
    # Recipe 2: Vegetable Stir Fry
    cursor.execute('''
    INSERT INTO recipes (title, description, cuisine_type, prep_time, cook_time, servings, difficulty)
    VALUES (?, ?, ?, ?, ?, ?, ?)
    ''', ('Vegetable Stir Fry',
          'Quick and healthy Asian-style stir fry',
          'Asian', 15, 10, 3, 'Easy'))
    
    recipe2_id = cursor.lastrowid
    
    # Ingredients for recipe 2
    ingredients2 = [
        ('Broccoli', 300, 'g', 'cut into florets'),
        ('Carrot', 2, 'pieces', 'sliced'),
        ('Bell Pepper', 1, 'piece', 'sliced'),
        ('Soy Sauce', 30, 'ml', ''),
        ('Garlic', 3, 'cloves', 'minced'),
        ('Ginger', 1, 'tbsp', 'grated'),
        ('Sesame Oil', 15, 'ml', '')
    ]
    
    ingredient_ids2 = []
    for name, quantity, unit, notes in ingredients2:
        cursor.execute('''
        INSERT INTO ingredients (name, quantity, unit, notes)
        VALUES (?, ?, ?, ?)
        ''', (name, quantity, unit, notes))
        ingredient_ids2.append(cursor.lastrowid)
    
    # Link ingredients to recipe 2
    for ing_id in ingredient_ids2:
        cursor.execute('''
        INSERT INTO recipe_ingredient (recipe_id, ingredient_id)
        VALUES (?, ?)
        ''', (recipe2_id, ing_id))
    
    # Steps for recipe 2
    steps2 = [
        (1, 'Prepare all vegetables by washing and cutting', 10),
        (2, 'Heat oil in a wok or large pan', 1),
        (3, 'Add garlic and ginger, stir for 30 seconds', 1),
        (4, 'Add vegetables and stir fry for 5-7 minutes', 7),
        (5, 'Add soy sauce and stir for another minute', 1)
    ]
    
    for step_num, instruction, duration in steps2:
        cursor.execute('''
        INSERT INTO cooking_steps (recipe_id, step_number, instruction, duration)
        VALUES (?, ?, ?, ?)
        ''', (recipe2_id, step_num, instruction, duration))
    
    # Commit changes
    conn.commit()
    
    # Count records
    print("3. Counting records...")
    cursor.execute("SELECT COUNT(*) FROM recipes")
    recipes_count = cursor.fetchone()[0]
    
    cursor.execute("SELECT COUNT(*) FROM ingredients")
    ingredients_count = cursor.fetchone()[0]
    
    cursor.execute("SELECT COUNT(*) FROM cooking_steps")
    steps_count = cursor.fetchone()[0]
    
    print(f"\n📊 Database Summary:")
    print(f"   • Recipes: {recipes_count}")
    print(f"   • Ingredients: {ingredients_count}")
    print(f"   • Cooking Steps: {steps_count}")
    
    # Close connection
    conn.close()
    
    print("\n✅ Database created successfully!")
    print(f"📁 Location: data/recipes.db")
    
    # Test the database
    print("\n🔍 Testing database...")
    test_database()

def test_database():
    conn = sqlite3.connect("data/recipes.db")
    cursor = conn.cursor()
    
    # List tables
    cursor.execute("SELECT name FROM sqlite_master WHERE type='table'")
    tables = cursor.fetchall()
    print(f"Tables: {[t[0] for t in tables]}")
    
    # Show sample recipes
    cursor.execute("SELECT id, title, cuisine_type FROM recipes")
    recipes = cursor.fetchall()
    print("\nSample Recipes:")
    for recipe in recipes:
        print(f"  {recipe[0]}. {recipe[1]} ({recipe[2]})")
    
    conn.close()

if __name__ == "__main__":
    create_database()