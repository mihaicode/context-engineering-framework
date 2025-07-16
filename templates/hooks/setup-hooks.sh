#!/bin/bash
# Setup Script for Context Engineering Validation Hooks
# Installs local validation hooks without external dependencies

set -e

echo "🔧 Setting up Context Engineering validation hooks..."

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Check if we're in a git repository
if [ ! -d ".git" ]; then
    echo -e "${RED}❌ ERROR: Not in a git repository. Please run this from your project root.${NC}"
    exit 1
fi

# Create hooks directory if it doesn't exist
mkdir -p .git/hooks

# Get the directory where this script is located
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Install pre-commit hook
echo "📝 Installing pre-commit hook (cross-reference validation)..."
if [ -f "$SCRIPT_DIR/validate-references.sh" ]; then
    HOOK_FILE=".git/hooks/pre-commit"
    if [ -f "$HOOK_FILE" ]; then
        echo -e "${YELLOW}ℹ️ Existing pre-commit hook found${NC}"
        # Check if our script is already in the hook
        if ! grep -q "validate-references.sh" "$HOOK_FILE"; then
            echo -e "${GREEN}✓ Appending reference validation to existing pre-commit hook${NC}"
            echo "" >> "$HOOK_FILE"
            echo "# Added by context-engineering-boilerplate" >> "$HOOK_FILE"
            echo 'SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"' >> "$HOOK_FILE"
            echo 'HOOK_DIR="$(dirname "$SCRIPT_DIR")/templates/hooks"' >> "$HOOK_FILE"
            echo 'if [ -f "$HOOK_DIR/validate-references.sh" ]; then' >> "$HOOK_FILE"
            echo '    "$HOOK_DIR/validate-references.sh"' >> "$HOOK_FILE"
            echo 'elif [ -f "templates/hooks/validate-references.sh" ]; then' >> "$HOOK_FILE"
            echo '    "templates/hooks/validate-references.sh"' >> "$HOOK_FILE"
            echo 'fi' >> "$HOOK_FILE"
        else
            echo -e "${GREEN}✓ Reference validation already present in pre-commit hook${NC}"
        fi
    else
        echo -e "${GREEN}✓ Installing new pre-commit hook${NC}"
        cp "$SCRIPT_DIR/validate-references.sh" "$HOOK_FILE"
        chmod +x "$HOOK_FILE"
    fi
else
    echo -e "${YELLOW}⚠️ WARNING: validate-references.sh not found, skipping pre-commit hook${NC}"
fi

# Install commit-msg hook
echo "📝 Installing commit-msg hook (commit message validation)..."
if [ -f "$SCRIPT_DIR/validate-commit.sh" ]; then
    HOOK_FILE=".git/hooks/commit-msg"
    if [ -f "$HOOK_FILE" ]; then
        echo -e "${YELLOW}ℹ️ Existing commit-msg hook found${NC}"
        # Check if our script is already in the hook
        if ! grep -q "validate-commit.sh" "$HOOK_FILE"; then
            echo -e "${GREEN}✓ Appending commit validation to existing commit-msg hook${NC}"
            echo "" >> "$HOOK_FILE"
            echo "# Added by context-engineering-boilerplate" >> "$HOOK_FILE"
            echo 'SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"' >> "$HOOK_FILE"
            echo 'HOOK_DIR="$(dirname "$SCRIPT_DIR")/templates/hooks"' >> "$HOOK_FILE"
            echo 'if [ -f "$HOOK_DIR/validate-commit.sh" ]; then' >> "$HOOK_FILE"
            echo '    "$HOOK_DIR/validate-commit.sh" "$1"' >> "$HOOK_FILE"
            echo 'elif [ -f "templates/hooks/validate-commit.sh" ]; then' >> "$HOOK_FILE"
            echo '    "templates/hooks/validate-commit.sh" "$1"' >> "$HOOK_FILE"
            echo 'fi' >> "$HOOK_FILE"
        else
            echo -e "${GREEN}✓ Commit validation already present in commit-msg hook${NC}"
        fi
    else
        echo -e "${GREEN}✓ Installing new commit-msg hook${NC}"
        # Create a wrapper for the commit-msg hook
        cat > "$HOOK_FILE" << 'EOF'
#!/bin/bash
# Git commit-msg hook wrapper
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
HOOK_DIR="$(dirname "$SCRIPT_DIR")/templates/hooks"

# Try to find the validation script
if [ -f "$HOOK_DIR/validate-commit.sh" ]; then
    "$HOOK_DIR/validate-commit.sh" "$1"
elif [ -f "templates/hooks/validate-commit.sh" ]; then
    "templates/hooks/validate-commit.sh" "$1"
else
    # Fallback to simple validation
    COMMIT_MSG=$(cat "$1")
    if [ ${#COMMIT_MSG} -lt 10 ]; then
        echo "❌ ERROR: Commit message too short (minimum 10 characters)"
        exit 1
    fi
    echo "✅ Basic commit validation passed"
fi
EOF
        chmod +x "$HOOK_FILE"
    fi
else
    echo -e "${YELLOW}⚠️ WARNING: validate-commit.sh not found, skipping commit-msg hook${NC}"
fi

# Create a manual validation script in project root
echo "🔍 Creating manual validation script..."
cat > validate-docs.sh << 'EOF'
#!/bin/bash
# Manual document validation script
# Run this anytime to check document consistency

echo "🔍 Running Context Engineering document validation..."

# Try to find the validation script
if [ -f "templates/hooks/validate-references.sh" ]; then
    "templates/hooks/validate-references.sh"
elif [ -f ".git/hooks/pre-commit" ]; then
    ".git/hooks/pre-commit"
else
    echo "❌ ERROR: Validation scripts not found"
    echo "Please ensure templates/hooks/validate-references.sh exists"
    exit 1
fi
EOF
chmod +x validate-docs.sh

echo -e "${GREEN}✓ Manual validation script created: ./validate-docs.sh${NC}"

# Test the hooks
echo "🧪 Testing validation hooks..."

if [ -f ".git/hooks/pre-commit" ]; then
    echo "Testing pre-commit hook..."
    if .git/hooks/pre-commit; then
        echo -e "${GREEN}✓ Pre-commit hook test passed${NC}"
    else
        echo -e "${YELLOW}⚠️ Pre-commit hook test failed (may be expected if documents are incomplete)${NC}"
    fi
fi

# Create a .gitignore entry for hook logs if needed
if [ -f ".gitignore" ] && ! grep -q "hook-logs" .gitignore; then
    echo "hook-logs/" >> .gitignore
    echo -e "${GREEN}✓ Added hook-logs/ to .gitignore${NC}"
fi

echo ""
echo "🎉 Setup complete!"
echo ""
echo "Installed hooks:"
echo "  • Pre-commit: Validates cross-references before commits"
echo "  • Commit-msg: Validates commit message format and requirement IDs"
echo "  • Manual script: ./validate-docs.sh for manual validation"
echo ""
echo "Usage:"
echo "  • Hooks run automatically on git commit"
echo "  • Run './validate-docs.sh' for manual validation"
echo "  • Skip hooks with 'git commit --no-verify' (not recommended)"
echo ""
echo -e "${YELLOW}💡 TIP: Test your setup by making a small change and committing${NC}" 