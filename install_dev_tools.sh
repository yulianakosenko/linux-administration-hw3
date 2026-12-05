
#!/bin/bash

set -e

echo "Starting DevOps tools installation..."

# Update package lists
sudo apt-get update

# Install Docker
if ! command -v docker &> /dev/null; then
    echo "Installing Docker..."
    sudo apt-get install -y docker.io
else
    echo "Docker is already installed."
fi

# Install Docker Compose
if ! docker compose version &> /dev/null; then
    echo "Installing Docker Compose..."
    sudo apt-get install -y docker-compose-v2
else
    echo "Docker Compose is already installed."
fi

# Install Python 3.9 or newer
if ! command -v python3 &> /dev/null; then
    echo "Installing Python..."
    sudo apt-get install -y python3
fi

PYTHON_VERSION=$(python3 -c 'import sys; print(sys.version_info >= (3, 9))')

if [ "$PYTHON_VERSION" != "True" ]; then
    echo "Error: Python 3.9 or newer is required."
    exit 1
fi

# Install pip and virtual environment support
sudo apt-get install -y python3-pip python3-venv

# Create virtual environment
VENV_DIR="$HOME/.venvs/dev-tools"

if [ ! -d "$VENV_DIR" ]; then
    mkdir -p "$HOME/.venvs"
    python3 -m venv "$VENV_DIR"
fi

# Install Django
if ! "$VENV_DIR/bin/python" -c "import django" &> /dev/null; then
    echo "Installing Django..."
    "$VENV_DIR/bin/pip" install Django
else
    echo "Django is already installed."
fi

echo "Installation completed successfully!"
echo "Docker: $(docker --version)"
echo "Docker Compose: $(docker compose version)"
echo "Python: $(python3 --version)"
echo "Django: $("$VENV_DIR/bin/python" -m django --version)"
