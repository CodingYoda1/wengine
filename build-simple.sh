#!/bin/bash

# Simple Build and Run Script for Wren Engine
# This script builds Rust code in Python 3.11 environment, builds Docker image, and runs Docker Compose

set -e  # Exit on error

# Add Poetry to PATH if it exists in the default location
if [ -d "$HOME/.local/bin" ]; then
    export PATH="$HOME/.local/bin:$PATH"
fi

# Color codes for output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}[INFO]${NC} Starting Wren Engine build process..."

# Navigate to project root
cd "$(dirname "$0")"

# Step 1: Build wren-core-py (Rust Python bindings)
echo -e "${BLUE}[INFO]${NC} Building wren-core-py..."
cd wren-core-py
poetry env use python3.11
poetry install --no-root
poetry run maturin build
echo -e "${GREEN}[SUCCESS]${NC} wren-core-py built"

# Step 2: Build Docker image
echo -e "${BLUE}[INFO]${NC} Building Docker image..."
cd ../ibis-server
docker buildx build -t ghcr.io/canner/wren-engine-ibis:latest -f Dockerfile \
    --build-context wren-core-py=../wren-core-py \
    --build-context wren-core=../wren-core \
    --build-context wren-core-base=../wren-core-base \
    .
echo -e "${GREEN}[SUCCESS]${NC} Docker image built"

# Step 3: Run Docker Compose
echo -e "${BLUE}[INFO]${NC} Starting Docker Compose..."
cd ..
docker compose up -d

echo -e "${GREEN}[SUCCESS]${NC} All done! Services are running."
echo -e "${BLUE}[INFO]${NC} View logs: docker compose logs -f"
echo -e "${BLUE}[INFO]${NC} Stop services: docker compose down"
