#!/usr/bin/env bash

# Build and Run Script for Wren Engine
# IMPORTANT: Run with bash, not sh: bash ./build.sh

set -e  # Exit on error

# Add Poetry to PATH if it exists
export PATH="$HOME/.local/bin:$PATH"

# Colors
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

echo -e "${BLUE}[INFO]${NC} Starting Wren Engine build process..."

# Check Python
echo -e "${BLUE}[INFO]${NC} Checking Python..."
if command -v python3.11 >/dev/null 2>&1; then
    PYTHON_CMD="python3.11"
    echo -e "${GREEN}[OK]${NC} Python 3.11 found: $(python3.11 --version)"
elif command -v python3 >/dev/null 2>&1; then
    PYTHON_CMD="python3"
    echo -e "${GREEN}[OK]${NC} Python found: $(python3 --version)"
else
    echo -e "${RED}[ERROR]${NC} Python 3 not found"
    exit 1
fi

# Check Poetry
echo -e "${BLUE}[INFO]${NC} Checking Poetry..."
if command -v poetry >/dev/null 2>&1; then
    echo -e "${GREEN}[OK]${NC} Poetry found: $(poetry --version)"
else
    echo -e "${RED}[ERROR]${NC} Poetry not found. Install with:"
    echo "curl -sSL https://install.python-poetry.org | python3 -"
    exit 1
fi

# Check Rust
echo -e "${BLUE}[INFO]${NC} Checking Rust..."
if command -v cargo >/dev/null 2>&1; then
    echo -e "${GREEN}[OK]${NC} Rust found: $(rustc --version)"
else
    echo -e "${RED}[ERROR]${NC} Rust not found. Install with:"
    echo "curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh"
    exit 1
fi

# Check Docker
echo -e "${BLUE}[INFO]${NC} Checking Docker..."
if command -v docker >/dev/null 2>&1; then
    echo -e "${GREEN}[OK]${NC} Docker found"
else
    echo -e "${RED}[ERROR]${NC} Docker not found"
    exit 1
fi

# Build wren-core-py
echo -e "${BLUE}[INFO]${NC} Building wren-core-py..."
cd "$(dirname "$0")/wren-core-py"
poetry env use $PYTHON_CMD
poetry install --no-root
poetry run maturin build
echo -e "${GREEN}[SUCCESS]${NC} wren-core-py built"

# Build Docker image
echo -e "${BLUE}[INFO]${NC} Building Docker image..."
cd ../ibis-server
docker buildx build -t ghcr.io/canner/wren-engine-ibis:latest -f Dockerfile \
    --build-context wren-core-py=../wren-core-py \
    --build-context wren-core=../wren-core \
    --build-context wren-core-base=../wren-core-base \
    .
echo -e "${GREEN}[SUCCESS]${NC} Docker image built"

# Run Docker Compose
echo -e "${BLUE}[INFO]${NC} Starting Docker Compose..."
cd ..
docker compose up -d

echo -e "${GREEN}[SUCCESS]${NC} All done!"
echo -e "${BLUE}[INFO]${NC} View logs: docker compose logs -f"
echo -e "${BLUE}[INFO]${NC} Stop: docker compose down"
