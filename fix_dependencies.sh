#!/bin/bash
set -e

echo "🔧 Fixing missing backend dependencies..."

### Ensure venv
if [ ! -d "venv" ]; then
  echo "❌ venv not found"
  exit 1
fi

source venv/bin/activate
echo "✅ venv activated"

### Install required security libs
echo "📦 Installing Passlib + bcrypt..."
pip install --upgrade pip
pip install "passlib[bcrypt]"

### Verify passlib
python - <<EOF
from passlib.context import CryptContext
print("✅ Passlib working")
EOF

### Stop broken Gunicorn
echo "🛑 Stopping old Gunicorn..."
pkill gunicorn || true
sleep 2

### Restart backend
echo "🚀 Restarting backend..."
bash start.sh

echo "🎉 Dependency fix complete"
