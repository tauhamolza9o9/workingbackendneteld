#!/bin/bash
set -e

echo "🔧 NetYield FULL AUTO-FIX (MySQL + Backend)"

### CONFIG (CHANGE PASSWORD HERE ONLY)
DB_NAME="netyield"
DB_USER="netyield_user"
DB_PASSWORD="Netyield@123!"
DB_HOST="127.0.0.1"

### 1️⃣ Ensure MySQL installed
if ! command -v mysql >/dev/null 2>&1; then
  echo "📦 Installing MySQL..."
  sudo apt update
  sudo apt install mysql-server -y
fi

### 2️⃣ Ensure MySQL running
echo "🚀 Starting MySQL..."
sudo systemctl start mysql
sudo systemctl enable mysql

### 3️⃣ Reset DB + User
echo "🗄️ Resetting database and user..."

sudo mysql <<EOF
CREATE DATABASE IF NOT EXISTS ${DB_NAME};

DROP USER IF EXISTS '${DB_USER}'@'${DB_HOST}';
CREATE USER '${DB_USER}'@'${DB_HOST}' IDENTIFIED WITH mysql_native_password BY '${DB_PASSWORD}';

GRANT ALL PRIVILEGES ON ${DB_NAME}.* TO '${DB_USER}'@'${DB_HOST}';
FLUSH PRIVILEGES;
EOF

echo "✅ MySQL user & database ready"

### 4️⃣ Fix .env
echo "📝 Updating .env..."

if [ ! -f .env ]; then
  echo "❌ .env not found"
  exit 1
fi

sed -i '/^DATABASE_URL=/d' .env
echo "DATABASE_URL=mysql+pymysql://${DB_USER}:${DB_PASSWORD}@${DB_HOST}:3306/${DB_NAME}" >> .env

echo "✅ .env updated"

### 5️⃣ Activate venv
if [ ! -d "venv" ]; then
  echo "❌ venv not found. Create it first."
  exit 1
fi

source venv/bin/activate
echo "✅ venv activated"

### 6️⃣ Ensure dependencies
pip install --upgrade pip
pip install email-validator pymysql gunicorn uvicorn sqlalchemy fastapi pydantic-settings

### 7️⃣ Fix import paths
echo "🧠 Fixing import paths..."

find . -name "*.py" -exec sed -i 's/from api\./from app.api./g' {} \;
find . -name "*.py" -exec sed -i 's/from schemas\./from app.schemas./g' {} \;
find . -name "*.py" -exec sed -i 's/from models\./from app.models./g' {} \;
find . -name "*.py" -exec sed -i 's/from services\./from app.services./g' {} \;
find . -name "*.py" -exec sed -i 's/from workers\./from app.workers./g' {} \;

### 8️⃣ Clean main.py (NO WORKERS)
echo "🧹 Cleaning app/main.py..."

sed -i '/decay_risk_scores/d' app/main.py
sed -i '/fraud_monitor/d' app/main.py

### 9️⃣ Test MySQL login
echo "🧪 Testing MySQL login..."

mysql -h ${DB_HOST} -u ${DB_USER} -p${DB_PASSWORD} ${DB_NAME} -e "SELECT 1;" >/dev/null

echo "✅ MySQL connection verified"

### 🔟 Restart backend
echo "🚀 Restarting backend..."

pkill gunicorn || true
sleep 2
bash start.sh

echo "🎉 ALL FIXES APPLIED — BACKEND SHOULD BE LIVE"

