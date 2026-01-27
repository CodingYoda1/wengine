# Wren Engine Build Scripts

This directory contains automated build scripts for building and running the Wren Engine with Docker.

## Prerequisites

Before running the build scripts, ensure you have the following installed:

- **Python 3.11** - Required for building the Rust Python bindings
- **Poetry** - Python dependency management tool
  ```bash
  curl -sSL https://install.python-poetry.org | python3 -
  ```
- **Rust** - Required for building wren-core-py
  ```bash
  curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh
  ```
- **Docker** - For building and running containers
- **Docker Compose** - For orchestrating services

## Build Scripts

### 1. `build-and-run.sh` (Recommended)

The comprehensive build script with detailed logging and error handling.

**Features:**
- ✅ Checks for required dependencies
- ✅ Validates Python 3.11 environment
- ✅ Builds Rust code (wren-core-py) with maturin
- ✅ Builds Docker image for ibis-server
- ✅ Runs Docker Compose
- ✅ Colored output for better readability
- ✅ Automatic compose file detection

**Usage:**
```bash
./build-and-run.sh
```

**Environment Variables:**
- `ENV` - Set to `prod` for production build (default: `dev`)
- `IMAGE_NAME` - Custom Docker image name (default: `ghcr.io/canner/wren-engine-ibis:latest`)
- `COMPOSE_FILE` - Custom compose file path (auto-detected by default)

**Examples:**
```bash
# Development build
./build-and-run.sh

# Production build
ENV=prod ./build-and-run.sh

# Custom image name
IMAGE_NAME=my-wren-engine:v1.0 ./build-and-run.sh

# Custom compose file
COMPOSE_FILE=./my-compose.yml ./build-and-run.sh
```

### 2. `build-simple.sh`

A simplified version with minimal output for quick builds.

**Usage:**
```bash
./build-simple.sh
```

## Docker Compose Configuration

The `docker-compose.yml` file defines the services:

### Main Service: wren-engine
- **Ports:**
  - `8000` - Main API server
  - `8888` - Jupyter Lab (optional)
- **Volumes:**
  - `./data` - Data directory
  - `./notebooks` - Jupyter notebooks
- **Health Check:** Automatic health monitoring

### Optional Services

You can uncomment the PostgreSQL service in `docker-compose.yml` if needed:

```yaml
postgres:
  image: postgres:15-alpine
  ports:
    - "5432:5432"
  environment:
    - POSTGRES_USER=postgres
    - POSTGRES_PASSWORD=postgres
    - POSTGRES_DB=wren
```

## Build Process

The scripts perform the following steps:

1. **Validate Environment**
   - Check Python 3.11 installation
   - Verify Poetry is available
   - Verify Rust toolchain is installed

2. **Build Rust Python Bindings (wren-core-py)**
   - Navigate to `wren-core-py` directory
   - Install Poetry dependencies
   - Build Rust extension with maturin
   - Create Python wheel package

3. **Build Docker Image**
   - Navigate to `ibis-server` directory
   - Build multi-stage Docker image
   - Include wren-core-py, wren-core, and wren-core-base contexts
   - Tag image as `ghcr.io/canner/wren-engine-ibis:latest`

4. **Run Docker Compose**
   - Start services defined in docker-compose.yml
   - Run in detached mode
   - Display running containers

## Managing Services

### View Logs
```bash
docker compose logs -f
```

### View Specific Service Logs
```bash
docker compose logs -f wren-engine
```

### Stop Services
```bash
docker compose down
```

### Restart Services
```bash
docker compose restart
```

### Rebuild and Restart
```bash
./build-and-run.sh
```

## Troubleshooting

### Python 3.11 Not Found
```bash
# Install Python 3.11 on Ubuntu/Debian
sudo apt update
sudo apt install python3.11 python3.11-venv python3.11-dev

# Or use pyenv
pyenv install 3.11
pyenv local 3.11
```

### Poetry Not Found
```bash
# Install Poetry
curl -sSL https://install.python-poetry.org | python3 -

# Add to PATH
export PATH="$HOME/.local/bin:$PATH"
```

### Rust Not Found
```bash
# Install Rust
curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh

# Reload shell
source $HOME/.cargo/env
```

### Docker Build Fails
```bash
# Clean Docker build cache
docker builder prune -a

# Rebuild without cache
cd ibis-server
docker buildx build --no-cache -t ghcr.io/canner/wren-engine-ibis:latest -f Dockerfile \
    --build-context wren-core-py=../wren-core-py \
    --build-context wren-core=../wren-core \
    --build-context wren-core-base=../wren-core-base \
    .
```

### Permission Denied
```bash
# Make scripts executable
chmod +x build-and-run.sh build-simple.sh
```

## Development Workflow

For active development, you may want to use the individual just commands:

```bash
# Build only wren-core-py
cd wren-core-py
just build

# Build only Docker image
cd ibis-server
just docker-build

# Run without Docker
cd ibis-server
just install
just run
```

## Environment Variables

Create a `.env` file in the project root for custom configuration:

```env
# Server Configuration
WREN_ENGINE_PORT=8000
LOG_LEVEL=INFO

# Database Configuration (if using PostgreSQL)
POSTGRES_HOST=postgres
POSTGRES_PORT=5432
POSTGRES_USER=postgres
POSTGRES_PASSWORD=postgres
POSTGRES_DB=wren

# Build Configuration
ENV=dev  # or 'prod' for production builds
```

## Next Steps

After running the build script:

1. **Access the API**: http://localhost:8000
2. **Access Jupyter Lab** (if enabled): http://localhost:8888
3. **View API Documentation**: http://localhost:8000/docs
4. **Check Health**: http://localhost:8000/health

## Additional Resources

- [Wren Engine Documentation](https://docs.getwren.ai/)
- [MCP Server README](../mcp-server/README.md)
- [Ibis Server README](../ibis-server/README.md)
- [Wren Core Py README](../wren-core-py/README.md)


change file
1. Core Implementation Files
[MODIFY] 
util.py
Purpose: Fixed the GENERIC_INTERNAL_ERROR: Type is not JSON serializable: Timedelta error.
Change: Added logic to detect pandas Timedelta objects in the result set and convert them to strings before JSON serialization.
[NEW] 
interval_rewriter.py
Purpose: Solved the AVG() function limitation (Function 'avg' does not support inputs of type Interval).
Change: Created a new SQL pre-processor that detects AVG() on interval columns and automatically rewrites it to AVG(EXTRACT(EPOCH FROM column)).
[MODIFY] 
rewriter.py
Purpose: Integrated the new 
IntervalRewriter
 into the query pipeline.
Change: Updated the 
rewrite
 method to process SQL through the 
IntervalRewriter
 before sending it to the planning engine.
[MODIFY] 
docker-compose.yml
Purpose: Enabled live testing of these changes.
Change: Added a volume mount (./ibis-server/app:/app/app) so that changes in the Python code take effect immediately inside the container after a restart.