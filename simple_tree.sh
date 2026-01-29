#!/bin/bash
echo "$(basename "$(pwd)")/"
find . -type d -not -path '*/venv*' -not -path '*/.git*' -not -path '*/__pycache__*' -not -path '*/node_modules*' | sort | while read dir; do
    depth=$(echo "$dir" | tr -cd '/' | wc -c)
    indent=$(printf "%${depth}s" | tr ' ' '│   ')
    
    if [ "$dir" != "." ]; then
        dir_name=$(basename "$dir")
        
        # Check if this is the last directory at this level
        parent=$(dirname "$dir")
        last_dir=$(find "$parent" -maxdepth 1 -type d -not -path '*/venv*' -not -path '*/.git*' -not -path '*/__pycache__*' | sort | tail -1)
        
        if [ "$dir" = "$last_dir" ]; then
            echo "${indent%│   }└── $dir_name/"
        else
            echo "${indent%│   }├── $dir_name/"
        fi
        
        # Show important files in this directory
        files=$(find "$dir" -maxdepth 1 -type f \( -name "*.py" -o -name "*.tsx" -o -name "*.ts" -o -name "*.sh" -o -name "*.txt" -o -name "*.md" -o -name "*.json" \) -not -path '*/\.*' | sort)
        
        file_count=$(echo "$files" | wc -l)
        counter=0
        
        echo "$files" | while read file; do
            counter=$((counter + 1))
            filename=$(basename "$file")
            
            if [ $counter -eq $file_count ]; then
                echo "${indent%│   }│   └── $filename"
            else
                echo "${indent%│   }│   ├── $filename"
            fi
        done
    fi
done
