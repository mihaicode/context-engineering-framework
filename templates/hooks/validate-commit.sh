#!/bin/bash
# Simple Commit Message Validation Script
# No external dependencies - works with standard Unix tools

# Get the commit message
if [ $# -eq 1 ]; then
    # Called as git hook with commit message file
    COMMIT_MSG_FILE="$1"
    COMMIT_MSG=$(cat "$COMMIT_MSG_FILE")
elif [ -n "$1" ]; then
    # Called with commit message as argument
    COMMIT_MSG="$1"
else
    # Get the last commit message
    COMMIT_MSG=$(git log -1 --pretty=%B 2>/dev/null || echo "")
fi

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo "🔍 Validating commit message..."

# Skip validation for merge commits and other special commits
if echo "$COMMIT_MSG" | grep -q "^Merge\|^Revert\|^Initial commit\|^WIP\|^fixup!\|^squash!"; then
    echo -e "${YELLOW}ℹ️ Skipping validation for special commit type${NC}"
    exit 0
fi

# Check if this is a feature branch commit
BRANCH_NAME=$(git rev-parse --abbrev-ref HEAD 2>/dev/null || echo "unknown")

# Only require requirement IDs for feature branches or if requirements.md exists
REQUIRE_REQ_ID=false

if [[ "$BRANCH_NAME" == feature/* ]] || [[ "$BRANCH_NAME" == feat/* ]]; then
    REQUIRE_REQ_ID=true
elif [ -f "specs/requirements.md" ]; then
    REQUIRE_REQ_ID=true
fi

# Extract requirement IDs from commit message (R1, R2, etc.)
COMMIT_REQ_IDS=$(echo "$COMMIT_MSG" | grep -o "R[0-9]\+" | sort -u)

if [ "$REQUIRE_REQ_ID" = true ]; then
    if [ -z "$COMMIT_REQ_IDS" ]; then
        echo -e "${RED}❌ ERROR: Commit message should reference requirement IDs (R1, R2, etc.)${NC}"
        echo ""
        echo "Example commit messages:"
        echo "  - Implement user authentication (R1)"
        echo "  - Add dashboard components (R2, R3)"
        echo "  - Fix validation bug in R1 implementation"
        echo ""
        echo "Current commit message:"
        echo "  $COMMIT_MSG"
        exit 1
    fi
fi

# If requirement IDs are present, validate they exist
if [ -n "$COMMIT_REQ_IDS" ] && [ -f "specs/requirements.md" ]; then
    echo "📝 Validating requirement references..."
    
    INVALID_IDS=""
    for req_id in $COMMIT_REQ_IDS; do
        if grep -q "$req_id" specs/requirements.md; then
            echo -e "${GREEN}✓ Found valid requirement: $req_id${NC}"
        else
            echo -e "${RED}✗ Invalid requirement: $req_id${NC}"
            INVALID_IDS="$INVALID_IDS $req_id"
        fi
    done
    
    if [ -n "$INVALID_IDS" ]; then
        echo -e "${RED}❌ ERROR: Invalid requirement IDs in commit:$INVALID_IDS${NC}"
        echo ""
        echo "Valid requirement IDs in specs/requirements.md:"
        grep -o "R[0-9]\+" specs/requirements.md | sort -u | sed 's/^/  - /'
        exit 1
    fi
elif [ -n "$COMMIT_REQ_IDS" ]; then
    echo -e "${YELLOW}⚠️ WARNING: Requirements file not found, cannot validate requirement IDs${NC}"
fi

# Check commit message format (basic best practices)
FIRST_LINE=$(echo "$COMMIT_MSG" | head -1)
WORD_COUNT=$(echo "$FIRST_LINE" | wc -w | tr -d ' ')

if [ "$WORD_COUNT" -lt 3 ]; then
    echo -e "${RED}❌ ERROR: Commit message should contain at least 3 words for clarity${NC}"
    echo ""
    echo "Current message: '$FIRST_LINE'"
    echo "Example: 'Add user authentication feature (R1)'"
    exit 1
fi

# Check line length but ignore lines that are predominantly URLs
if [ ${#FIRST_LINE} -gt 72 ]; then
    # Skip warning if the line contains a URL
    if ! echo "$FIRST_LINE" | grep -q 'https\?://'; then
        echo -e "${YELLOW}⚠️ WARNING: First line of commit message is longer than 72 characters${NC}"
    fi
fi

# Check for conventional commit format (optional)
if echo "$FIRST_LINE" | grep -q "^(feat\|fix\|docs\|style\|refactor\|test\|chore)"; then
    echo -e "${GREEN}✓ Using conventional commit format${NC}"
fi

echo -e "${GREEN}✅ Commit message validation passed${NC}"
exit 0 