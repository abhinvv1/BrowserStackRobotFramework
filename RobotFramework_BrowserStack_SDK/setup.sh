#!/bin/bash
# BrowserStack SDK Robot Framework iOS Setup Script
# Usage: ./setup.sh

echo "=================================================="
echo "BrowserStack SDK - Robot Framework iOS Setup"
echo "=================================================="

# Check Python version
echo ""
echo "Checking Python version..."
python3 --version

# Create virtual environment
echo ""
echo "Creating virtual environment..."
python3 -m venv venv

# Activate virtual environment
echo ""
echo "Activating virtual environment..."
source venv/bin/activate

# Upgrade pip
echo ""
echo "Upgrading pip..."
pip install --upgrade pip

# Install dependencies
echo ""
echo "Installing dependencies..."
pip install -r requirements.txt

echo ""
echo "=================================================="
echo "Setup Complete!"
echo "=================================================="
echo ""
echo "Next steps:"
echo ""
echo "1. Activate virtual environment:"
echo "   source venv/bin/activate"
echo ""
echo "2. Set BrowserStack credentials:"
echo "   export BROWSERSTACK_USERNAME=\"your_username\""
echo "   export BROWSERSTACK_ACCESS_KEY=\"your_access_key\""
echo ""
echo "3. Run the test:"
echo "   export BROWSERSTACK_CONFIG_FILE=\"tests/ios/config/browserstack.yml\""
echo "   browserstack-sdk robot --outputdir ./results tests/ios/SingleTestiOS.robot"
echo ""
