# Quick Start Guide

## Important: Use bash, not sh!

The build script uses bash-specific features. Always run it with `bash`:

```bash
# ✅ CORRECT
bash ./build.sh

# ❌ WRONG - will cause "Bad substitution" errors
sh ./build.sh
```

## Prerequisites

Install these before running the build script:

### 1. Poetry (Python package manager)
```bash
curl -sSL https://install.python-poetry.org | python3 -
echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.bashrc
source ~/.bashrc
```

### 2. Rust
```bash
curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y
source $HOME/.cargo/env
```

### 3. Docker & Docker Compose
Already installed on most systems. Verify with:
```bash
docker --version
docker compose version
```

## Running the Build

```bash
# Make executable (first time only)
chmod +x build.sh

# Run the build
bash ./build.sh
```

## What the Script Does

1. ✅ Validates all prerequisites (Python, Poetry, Rust, Docker)
2. 🔨 Builds wren-core-py (Rust Python bindings)
3. 🐳 Builds Docker image for ibis-server
4. 🚀 Starts services with Docker Compose

## After Build

- **API Server**: http://localhost:8000
- **API Docs**: http://localhost:8000/docs
- **Jupyter Lab**: http://localhost:8888 (if enabled)

## Common Commands

```bash
# View logs
docker compose logs -f

# Stop services
docker compose down

# Rebuild everything
bash ./build.sh
```

## Troubleshooting

### "Bad substitution" error
You're using `sh` instead of `bash`. Use: `bash ./build.sh`

### "Poetry not found"
```bash
export PATH="$HOME/.local/bin:$PATH"
poetry --version
```

### "Rust not found"
```bash
source $HOME/.cargo/env
cargo --version
```
