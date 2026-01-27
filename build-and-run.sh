#!/bin/bash

# Build and Run Script for Wren Engine
# This script builds Rust code in Python 3.11 environment, builds Docker image, and runs Docker Compose

set -e  # Exit on error

# Add Poetry to PATH if it exists in the default location
if [ -d "$HOME/.local/bin" ]; then
    export PATH="$HOME/.local/bin:$PATH"
fi

# Color codes for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to print colored messages
print_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Get the script directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

print_info "Starting Wren Engine build process..."

# Step 1: Check Python version
print_info "Checking Python version..."
PYTHON_VERSION=$(python3 --version 2>&1 | grep -oP '\d+\.\d+' | head -1)
PYTHON_MAJOR=$(echo "$PYTHON_VERSION" | cut -d. -f1)
PYTHON_MINOR=$(echo "$PYTHON_VERSION" | cut -d. -f2)
REQUIRED_VERSION="3.11"

# Check if Python version is 3.11 or higher
if [[ "$PYTHON_MAJOR" -eq 3 ]] && [[ "$PYTHON_MINOR" -ge 11 ]]; then
    PYTHON_CMD="python3"
    if [[ "$PYTHON_VERSION" == "$REQUIRED_VERSION" ]]; then
        print_success "Python $REQUIRED_VERSION detected (perfect match)"
    else
        print_warning "Python $PYTHON_VERSION detected. Python $REQUIRED_VERSION is recommended."
        print_info "Attempting to continue with Python $PYTHON_VERSION (may have compatibility issues)..."
    fi
else
    print_warning "Python $PYTHON_VERSION detected. Python $REQUIRED_VERSION or higher is required."
    print_info "Attempting to use python3.11 explicitly..."
    
    if command -v python3.11 &> /dev/null; then
        PYTHON_CMD="python3.11"
        print_success "Found python3.11"
    else
        print_error "Python 3.11+ not found. Please install Python 3.11 or higher"
        print_info "Install with: sudo apt install python3.11 python3.11-venv python3.11-dev"
        exit 1
    fi
fi

# Step 2: Check if Poetry is installed
print_info "Checking for Poetry..."
if ! command -v poetry &> /dev/null; then
    print_error "Poetry is not installed. Please install Poetry first."
    print_info "Install with: curl -sSL https://install.python-poetry.org | python3 -"
    exit 1
fi
print_success "Poetry found"

# Step 3: Check if Rust is installed
print_info "Checking for Rust..."
if ! command -v cargo &> /dev/null; then
    print_error "Rust is not installed. Please install Rust first."
    print_info "Install with: curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh"
    exit 1
fi
print_success "Rust found: $(rustc --version)"

# Step 4: Build wren-core-py (Rust Python bindings)
print_info "Building wren-core-py (Rust Python bindings)..."
cd "$SCRIPT_DIR/wren-core-py"

# Install dependencies
print_info "Installing wren-core-py dependencies..."
poetry env use "$PYTHON_CMD"
poetry install --no-root

# Build the Rust extension
print_info "Building Rust extension with maturin..."
ENV=${ENV:-dev}
if [[ "$ENV" == "prod" ]]; then
    print_info "Building in production mode (optimized)..."
    poetry run maturin build --release
else
    print_info "Building in development mode..."
    poetry run maturin build
fi

print_success "wren-core-py built successfully"

# Step 5: Build Docker image for ibis-server
print_info "Building Docker image for ibis-server..."
cd "$SCRIPT_DIR/ibis-server"

IMAGE_NAME="${IMAGE_NAME:-ghcr.io/canner/wren-engine-ibis:latest}"
print_info "Building image: $IMAGE_NAME"

docker buildx build -t "$IMAGE_NAME" -f Dockerfile \
    --build-context wren-core-py=../wren-core-py \
    --build-context wren-core=../wren-core \
    --build-context wren-core-base=../wren-core-base \
    .

print_success "Docker image built successfully: $IMAGE_NAME"

# Step 6: Run Docker Compose
print_info "Starting services with Docker Compose..."

# Check which compose file to use
COMPOSE_FILE=""
if [[ -f "$SCRIPT_DIR/docker/compose.yaml" ]]; then
    COMPOSE_FILE="$SCRIPT_DIR/docker/compose.yaml"
elif [[ -f "$SCRIPT_DIR/wren-core-legacy/docker/compose.yaml" ]]; then
    COMPOSE_FILE="$SCRIPT_DIR/wren-core-legacy/docker/compose.yaml"
    print_warning "Using wren-core-legacy compose file"
elif [[ -f "$SCRIPT_DIR/mcp-server/docker/compose.yaml" ]]; then
    COMPOSE_FILE="$SCRIPT_DIR/mcp-server/docker/compose.yaml"
    print_warning "Using mcp-server compose file"
else
    print_error "No docker-compose.yaml file found!"
    print_info "Please specify the compose file path manually"
    print_info "Usage: COMPOSE_FILE=/path/to/compose.yaml $0"
    exit 1
fi

print_info "Using compose file: $COMPOSE_FILE"

# Run docker compose
docker compose -f "$COMPOSE_FILE" up -d

print_success "Docker Compose services started successfully!"

# Step 7: Show running containers
print_info "Running containers:"
docker compose -f "$COMPOSE_FILE" ps

print_success "Build and deployment completed successfully!"
print_info "To view logs: docker compose -f $COMPOSE_FILE logs -f"
print_info "To stop services: docker compose -f $COMPOSE_FILE down"
