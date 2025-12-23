#!/bin/bash
set -e

echo "🔐 Fixing JWT dependency (python-jose)..."

### Ensure venv
if [ ! -d "venv" ]; then
  echo "❌ venv not found"
  exit 1
fi

source venv/bin/activate
echo "✅ venv activated"

### Install python-jose with crypto backend
echo "📦 Installing python-jose..."
pip install --upgrade pip
pip install "python-jose[cryptography]"

### Verify jose
python - <<EOF
from jose import jwt
print("✅ python-jose working")
EOF

### Stop old gunicorn
echo "🛑 Stopping Gunicorn..."
pkill gunicorn || true
sleep 2

### Restart backend
echo "🚀 Restarting backend..."
bash start.sh

echo "🎉 JWT fix complete"
