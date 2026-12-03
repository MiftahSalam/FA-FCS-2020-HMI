#!/usr/bin/env bash
set -e # Stop immediately if any build fails

APP_NAME="fa_fcs_hmi"

DETECTED_QT="Qt-$(qmake6 -query QT_VERSION 2>/dev/null || qmake -query QT_VERSION 2>/dev/null || echo 'default')"
KIT_NAME="${1:-$DETECTED_QT}"
BUILD_TYPE="${2:-Release}"
KIT_DIR=$(echo "$KIT_NAME" | tr ' ' '-')
BUILD_DIR="builds/${KIT_DIR}/${BUILD_TYPE}"
FULL_VERSION=$(git describe --tags --always --dirty | sed 's/^v//')

mkdir -p dist "$BUILD_DIR"
echo "Building $APP_NAME | Kit: $KIT_DIR | Type: $BUILD_TYPE | Version: $FULL_VERSION"

# --- Option A: CMake ---
cmake -B "$BUILD_DIR" -DCMAKE_PREFIX_PATH=/opt/Qt/6.7.3/gcc_64 -DCMAKE_BUILD_TYPE="$BUILD_TYPE" -DAPP_VERSION="$FULL_VERSION"
ln -sf "$BUILD_DIR/compile_commands.json" compile_commands.json
cmake --build "$BUILD_DIR" -j$(nproc)

cp "$BUILD_DIR/$APP_NAME" "dist/${APP_NAME}-${FULL_VERSION}"
echo "Done -> dist/${APP_NAME}-${FULL_VERSION}"


# mkdir -p dist "$BUILD_DIR"
# echo "Packaging $APP_NAME ($BUILD_TYPE) version: $FULL_VERSION"

# cmake -B "$BUILD_DIR" -DCMAKE_BUILD_TYPE="$BUILD_TYPE" -DCMAKE_PREFIX_PATH=/opt/Qt/6.7.3/gcc_64
# cmake --build "$BUILD_DIR" -j$(nproc)
# cp "$BUILD_DIR/$APP_NAME" "dist/${APP_NAME}-${FULL_VERSION}"

# cmake -B build -DCMAKE_BUILD_TYPE="$BUILD_TYPE" -DAPP_VERSION="$FULL_VERSION"
# cmake -S . -B ./builds -DCMAKE_BUILD_TYPE="$BUILD_TYPE" -DCMAKE_PREFIX_PATH=/opt/Qt/6.7.3/gcc_64 -DAPP_VERSION="$FULL_VERSION"
# cmake --build ./builds -j$(nproc)
# cp "builds/$APP_NAME" "dist/${APP_NAME}-${FULL_VERSION}"

# --- Option B: qmake (Comment out Option A and uncomment below if using qmake) ---
# cd build
# qmake ../*.pro "APP_VERSION=$FULL_VERSION"
# make -j$(nproc)
# cp "$APP_NAME" "../dist/${APP_NAME}-${FULL_VERSION}"
# cd ..

# echo "Done -> dist/${APP_NAME}-${FULL_VERSION}"


# 1. Extract versions directly from Git tags (expects tags like v1.2.0 or 1.2.0)
# Full version for binaries (e.g., 1.2.0 or 1.2.0-4-ga1b2c3d-dirty)
# FULL_VERSION=$(git describe --tags --always --dirty | sed 's/^v//')

# Clean base SemVer for Maven & npm (e.g., 1.2.0)
# BASE_VERSION=$(git describe --tags --abbrev=0 2>/dev/null | sed 's/^v//' || echo "0.0.0")

# mkdir -p dist
# echo "=========================================="
# echo "Git Tag Base Version : $BASE_VERSION"
# echo "Full Build Version   : $FULL_VERSION"
# echo "=========================================="

# mkdir -p dist
# echo "=========================================="
# echo "Building Release: $FULL_VERSION"
# echo "=========================================="

# # 2. Qt C++ Frontend (CMake example - swap for qmake lines if preferred)
# echo "-> Building FA FCS HMI Frontend..."
# cmake -S . -B ./builds -DCMAKE_PREFIX_PATH=/opt/Qt/6.7.3/gcc_64 -DAPP_VERSION="$FULL_VERSION"
# cmake --build ./builds -j$(nproc)
# # cp ./builds/fa-fcs-hmi "dist/frontend-${BASE_VERSION}"

# # --- Alternative qmake commands ---
# mkdir -p frontend-qt/build && cd frontend-qt/build
# qmake ../your-project.pro "APP_VERSION=$FULL_VERSION"
# make -j$(nproc)
# cp your-qt-binary "../../dist/frontend-${BASE_VERSION}"
# cd ../..
