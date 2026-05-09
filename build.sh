#!/bin/bash

# 1. Install dependencies
# No extra deps needed for this build script

# 2. Clone Flutter
if [ ! -d "flutter" ]; then
  echo "Cloning Flutter SDK..."
  git clone https://github.com/flutter/flutter.git -b stable --depth 1
fi

# 3. Add Flutter to path
export PATH="$PATH:`pwd`/flutter/bin"

# 4. Create .env file from Vercel Environment Variables
echo "Creating .env file..."
echo "SUPABASE_URL=$SUPABASE_URL" > .env
echo "SUPABASE_ANON_KEY=$SUPABASE_ANON_KEY" >> .env
echo "OPENROUTER_API_KEY=$OPENROUTER_API_KEY" >> .env

# 5. Run Build
echo "Starting Flutter Web Build..."
flutter config --enable-web
flutter build web --release

echo "Build Complete!"
