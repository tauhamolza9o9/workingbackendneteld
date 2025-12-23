#!/bin/bash
set -e

echo "🔧 Fixing NetYield import structure..."

### 1️⃣ Ensure required folders exist
for dir in services utils models schemas api; do
  if [ ! -d "$dir" ]; then
    echo "❌ Missing directory: $dir"
    exit 1
  fi
done

### 2️⃣ Ensure Python package markers
echo "📦 Ensuring __init__.py files..."

for dir in services utils models schemas api; do
  touch "$dir/__init__.py"
done

touch app/__init__.py

echo "✅ Package structure fixed"

### 3️⃣ Fix incorrect imports (CRITICAL)
echo "🧠 Fixing incorrect imports..."

# Replace app.services → services
find . -name "*.py" -exec sed -i 's/from app.services/from services/g' {} \;
find . -name "*.py" -exec sed -i 's/import app.services/import services/g' {} \;

# Replace app.utils → utils
find . -name "*.py" -exec sed -i 's/from app.utils/from utils/g' {} \;
find . -name "*.py" -exec sed -i 's/import app.utils/import utils/g' {} \;

# Replace app.models → models
find . -name "*.py" -exec sed -i 's/from app.models/from models/g' {} \;
find . -name "*.py" -exec sed -i 's/import app.models/import models/g' {} \;

# Replace app.schemas → schemas
find . -name "*.py" -exec sed -i 's/from app.schemas/from schemas/g' {} \;
find . -name "*.py" -exec sed -i 's/import app.schemas/import schemas/g' {} \;

# Replace app.api → api
find . -name "*.py" -exec sed -i 's/from app.api/from api/g' {} \;
find . -name "*.py" -exec sed -i 's/import app.api/import api/g' {} \;

echo "✅ Imports normalized"

### 4️⃣ Kill any broken gunicorn
echo "🛑 Stopping old Gunicorn processes..."
pkill gunicorn || true
sleep 2

### 5️⃣ Restart backend
echo "🚀 Restarting backend..."
bash start.sh

echo "🎉 IMPORT FIX COMPLETE — Backend restarted"
