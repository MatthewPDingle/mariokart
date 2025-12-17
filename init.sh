#!/bin/bash

# =============================================================================
# Mario Kart Project - Initialization Script
# =============================================================================
# This script quickly sets up the development environment and verifies
# basic functionality before implementing new features.
#
# Run this at the start of each development session.
# =============================================================================

set -e  # Exit on any error

PROJECT_DIR="/home/therealpananon/dev/mariokart"
cd "$PROJECT_DIR"

echo "=================================================="
echo "  Mario Kart Project - Environment Initialization"
echo "=================================================="
echo ""

# -----------------------------------------------------------------------------
# 1. Verify working directory
# -----------------------------------------------------------------------------
echo "[1/6] Verifying working directory..."
if [ "$(pwd)" != "$PROJECT_DIR" ]; then
    echo "ERROR: Not in project directory!"
    exit 1
fi
echo "      ✓ Working directory: $PROJECT_DIR"

# -----------------------------------------------------------------------------
# 2. Check git status
# -----------------------------------------------------------------------------
echo "[2/6] Checking git status..."
if [ -d ".git" ]; then
    echo "      Recent commits:"
    git log --oneline -5 2>/dev/null || echo "      No commits yet"
    echo ""
    echo "      Modified files:"
    git status --short 2>/dev/null || echo "      Clean working tree"
else
    echo "      ⚠ Git repository not initialized"
fi

# -----------------------------------------------------------------------------
# 3. Display progress summary
# -----------------------------------------------------------------------------
echo "[3/6] Reading progress file..."
if [ -f "claude-progress.txt" ]; then
    echo "      ✓ Progress file exists"
    # Show last session entry
    echo "      Last entry:"
    tail -20 claude-progress.txt | head -10
else
    echo "      ⚠ No progress file found"
fi

# -----------------------------------------------------------------------------
# 4. Check feature status
# -----------------------------------------------------------------------------
echo ""
echo "[4/6] Checking feature status..."
if [ -f "feature-list.json" ]; then
    echo "      ✓ Feature list exists"
    # Count features by status
    if command -v jq &> /dev/null; then
        total=$(jq '.features | length' feature-list.json)
        in_progress=$(jq '[.features[] | select(.status == "in_progress")] | length' feature-list.json)
        completed=$(jq '[.features[] | select(.status == "complete")] | length' feature-list.json)
        pending=$(jq '[.features[] | select(.status == "pending")] | length' feature-list.json)
        echo "      Features: $total total | $completed complete | $in_progress in progress | $pending pending"
    else
        echo "      (Install jq for feature statistics)"
    fi
else
    echo "      ⚠ No feature list found"
fi

# -----------------------------------------------------------------------------
# 5. Check dependencies (customize based on your tech stack)
# -----------------------------------------------------------------------------
echo ""
echo "[5/6] Checking dependencies..."

# Check for Node.js (if using JavaScript/TypeScript)
if command -v node &> /dev/null; then
    echo "      ✓ Node.js: $(node --version)"
fi

# Check for npm
if command -v npm &> /dev/null; then
    echo "      ✓ npm: $(npm --version)"
fi

# Check for Python (if using Python)
if command -v python3 &> /dev/null; then
    echo "      ✓ Python: $(python3 --version)"
fi

# Check for game engine CLIs (customize as needed)
# if command -v godot &> /dev/null; then
#     echo "      ✓ Godot: $(godot --version)"
# fi

# Install dependencies if package.json exists
if [ -f "package.json" ]; then
    echo "      Installing npm dependencies..."
    npm install --silent
fi

# Install Python dependencies if requirements.txt exists
if [ -f "requirements.txt" ]; then
    echo "      Installing Python dependencies..."
    pip install -q -r requirements.txt
fi

# -----------------------------------------------------------------------------
# 6. Run basic tests (customize based on your test setup)
# -----------------------------------------------------------------------------
echo ""
echo "[6/6] Running basic verification..."

# Run tests if test script exists
if [ -f "package.json" ] && grep -q '"test"' package.json; then
    echo "      Running npm tests..."
    npm test --silent 2>/dev/null || echo "      ⚠ Tests failed or not configured"
fi

# Run Python tests if pytest is available
if [ -d "tests" ] && command -v pytest &> /dev/null; then
    echo "      Running pytest..."
    pytest --quiet 2>/dev/null || echo "      ⚠ Tests failed or not configured"
fi

# -----------------------------------------------------------------------------
# Summary
# -----------------------------------------------------------------------------
echo ""
echo "=================================================="
echo "  Initialization Complete!"
echo "=================================================="
echo ""
echo "Next steps:"
echo "  1. Review feature-list.json for highest-priority incomplete feature"
echo "  2. Work on ONE feature at a time"
echo "  3. Run end-to-end tests before marking complete"
echo "  4. Create git commit with descriptive message"
echo "  5. Update claude-progress.txt"
echo ""
