#!/bin/bash
set -e

echo "🔧 NetYield Backend Auto-Fix Script Started"

# 1️⃣ Activate venv
if [ ! -d "venv" ]; then
  echo "❌ venv not found. Please create venv first."
  exit 1
fi

source venv/bin/activate
echo "✅ Virtual environment activated"

# 2️⃣ Ensure required packages
echo "📦 Installing required packages..."
pip install --upgrade pip
pip install email-validator pymysql gunicorn uvicorn sqlalchemy fastapi pydantic-settings

# 3️⃣ Fix .env formatting
echo "📝 Fixing .env file..."

if ! grep -q "^DATABASE_URL=" .env; then
  echo "❌ DATABASE_URL not found in .env"
  exit 1
fi

# Remove accidental quotes or duplicated keys
sed -i 's/^DATABASE_URL=DATABASE_URL=/DATABASE_URL=/g' .env
sed -i 's/^DATABASE_URL="\(.*\)"/DATABASE_URL=\1/g' .env

echo "✅ .env normalized"

# 4️⃣ Verify DATABASE_URL value
DB_URL=$(grep '^DATABASE_URL=' .env | cut -d '=' -f2-)

if [[ "$DB_URL" == *"DATABASE_URL="* ]]; then
  echo "❌ DATABASE_URL still malformed"
  exit 1
fi

echo "🔗 DATABASE_URL detected:"
echo "$DB_URL"

# 5️⃣ Fix import paths globally
echo "🧠 Fixing import paths..."

find . -name "*.py" -exec sed -i 's/from api\./from app.api./g' {} \;
find . -name "*.py" -exec sed -i 's/from schemas\./from app.schemas./g' {} \;
find . -name "*.py" -exec sed -i 's/from models\./from app.models./g' {} \;
find . -name "*.py" -exec sed -i 's/from services\./from app.services./g' {} \;
find . -name "*.py" -exec sed -i 's/from workers\./from app.workers./g' {} \;

echo "✅ Import paths fixed"

# 6️⃣ Remove fraud worker execution from main.py
echo "🧹 Cleaning main.py..."

sed -i '/decay_risk_scores()/d' app/main.py
sed -i '/fraud_monitor/d' app/main.py

echo "✅ main.py cleaned"

# 7️⃣ MySQL connectivity test
echo "🗄️ Testing MySQL connection..."

DB_HOST=$(echo "$DB_URL" | sed -E 's|.*@([^:/]+).*|\1|')
DB_NAME=$(echo "$DB_URL" | sed -E 's|.*/([^/?]+).*|\1|')

if ! mysql -h "$DB_HOST" -e "USE $DB_NAME;" >/dev/null 2>&1; then
  echo "❌ MySQL connection failed"
  echo "➡️ Please ensure MySQL is running and credentials are correct"
  exit 1
fi

echo "✅ MySQL connection successful"

# 8️⃣ Restart backend
echo "🚀 Restarting backend..."

pkill gunicorn || true
sleep 1

bash start.sh

echo "🎉 Backend fixed and running successfully"

