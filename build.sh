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

# 4. Run Build
echo "Starting Flutter Web Build..."
flutter config --enable-web
flutter build web --release

echo "Build Complete!"
