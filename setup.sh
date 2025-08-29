# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check if running in WSL
if ! grep -q Microsoft /proc/version; then
    print_warning "Not running in WSL. This script is optimized for WSL Ubuntu."
fi

# Update system packages
print_status "Updating system packages..."
sudo apt update && sudo apt upgrade -y

# Install essential packages
print_status "Installing essential packages..."
sudo apt install -y \
    build-essential \
    bc \
    curl \
    wget \
    git \
    vim \
    python3 \
    python3-pip \
    python3-venv \
    python3-dev \
    chromium-browser \
    chromium-chromedriver \
    sqlite3 \
    libssl-dev \
    libffi-dev \
    libbz2-dev \
    libreadline-dev \
    libsqlite3-dev \
    python3-tk \
    lxml \
    libxml2-dev \
    libxslt1-dev

# Verify Python version
PYTHON_VERSION=$(python3 --version | cut -d' ' -f2 | cut -d'.' -f1-2)
print_status "Python version: $PYTHON_VERSION"

if [[ $(echo "$PYTHON_VERSION >= 3.8" | bc -l) -eq 0 ]]; then
    print_error "Python 3.8+ required. Please upgrade Python."
    exit 1
fi

# Create project directory
PROJECT_DIR="$HOME/cba-betting-system"
print_status "Creating project directory: $PROJECT_DIR"

if [ -d "$PROJECT_DIR" ]; then
    print_warning "Project directory already exists. Backing up..."
    mv "$PROJECT_DIR" "$PROJECT_DIR.backup.$(date +%Y%m%d_%H%M%S)"
fi

mkdir -p "$PROJECT_DIR"
cd "$PROJECT_DIR"

# Create virtual environment
print_status "Creating Python virtual environment..."
python3 -m venv venv

# Activate virtual environment
print_status "Activating virtual environment..."
source venv/bin/activate

# Upgrade pip
print_status "Upgrading pip..."
pip install --upgrade pip setuptools wheel

# Install Python packages
print_status "Installing Python packages (this may take 5-10 minutes)..."

# Create requirements.txt
cat > requirements.txt << 'EOF'
pandas>=1.5.0
numpy>=1.23.0
scikit-learn>=1.2.0
xgboost>=1.7.0
lightgbm>=3.3.0
catboost>=1.1.0
tensorflow>=2.12.0
beautifulsoup4>=4.11.0
requests>=2.28.0
selenium>=4.8.0
optuna>=3.1.0
joblib>=1.2.0
matplotlib>=3.6.0
seaborn>=0.12.0
plotly>=5.13.0
gspread>=5.7.0
oauth2client>=4.1.3
schedule>=1.1.0
tweepy>=4.12.0
scipy>=1.10.0
lxml>=4.9.0
html5lib>=1.1
python-dotenv>=1.0.0
EOF

# Install packages with better error handling
pip install -r requirements.txt

print_status "Python packages installed successfully!"

# Create directories
print_status "Creating project structure..."
mkdir -p models logs exports

# Set up ChromeDriver
print_status "Setting up ChromeDriver..."
sudo ln -sf /usr/bin/chromedriver /usr/local/bin/chromedriver || true

# Create the main Python files (will be populated by the package)
print_status "Project files will be created by the package extraction..."

# Create .bashrc aliases
print_status "Creating helpful aliases..."
cat >> ~/.bashrc << 'EOF'

# CBA Betting System Aliases
alias betting-cd='cd ~/cba-betting-system && source venv/bin/activate'
alias betting-status='cd ~/cba-betting-system && source venv/bin/activate && python3 monitor.py'
alias betting-run='cd ~/cba-betting-system && source venv/bin/activate && python3 automation.py --manual'
alias betting-signals='cd ~/cba-betting-system && source venv/bin/activate && python3 automation.py --manual signal_generation'
alias betting-logs='cd ~/cba-betting-system && tail -f logs/cba_automation.log'
EOF

# Create activation script
cat > activate.sh << 'EOF'
#!/bin/bash
cd ~/cba-betting-system
source venv/bin/activate
echo "🏀 CBA Betting System Environment Activated"
echo "Use 'python3 automation.py --status' to check system status"
echo "Use 'python3 automation.py --manual' to run pipeline manually"
EOF
chmod +x activate.sh

print_status "Setup completed successfully!"
echo ""
echo "=================================================="
echo -e "${GREEN}✅ CBA Betting System Setup Complete!${NC}"
echo "=================================================="
echo ""
echo "📁 Project Location: $PROJECT_DIR"
echo "🐍 Virtual Environment: $PROJECT_DIR/venv"
echo ""
echo "🚀 Next Steps:"
echo "1. Extract the project files to this directory"
echo "2. Edit config.json with your settings"
echo "3. Run: source activate.sh"
echo "4. Test: python3 automation.py --status"
echo ""
echo "💡 Helpful Commands:"
echo " betting-cd - Navigate to project and activate environment"
echo " betting-status - Check system status"
echo " betting-run - Run the full pipeline"
echo ""
print_status "Restart your terminal or run 'source ~/.bashrc' to use aliase
