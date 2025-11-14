#!/bin/bash
# Simple Cross-Reference Validation Script
# No external dependencies - works with standard Unix tools

set -e

echo "🔍 Validating document cross-references..."

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Track errors
ERRORS=0

# Function to report errors
report_error() {
    echo -e "${RED}ERROR: $1${NC}"
    ERRORS=$((ERRORS + 1))
}

# Function to report warnings
report_warning() {
    echo -e "${YELLOW}WARNING: $1${NC}"
}

# Function to report success
report_success() {
    echo -e "${GREEN}✓ $1${NC}"
}

# Check if required files exist
echo "📋 Checking required files..."

REQUIRED_FILES=("README.md")
OPTIONAL_FILES=("steering/product.md" "specs/requirements.md" "specs/design.md" "specs/tasks.md")

for file in "${REQUIRED_FILES[@]}"; do
    if [ ! -f "$file" ]; then
        report_error "Required file missing: $file"
    else
        report_success "Found required file: $file"
    fi
done

for file in "${OPTIONAL_FILES[@]}"; do
    if [ ! -f "$file" ]; then
        report_warning "Optional file missing: $file (may be intentional for lite framework)"
    else
        report_success "Found file: $file"
    fi
done

# Check cross-references between documents
echo "🔗 Checking cross-references..."

# Check if requirements.md references to product.md are valid
if [ -f "specs/requirements.md" ] && [ -f "steering/product.md" ]; then
    if grep -q "product.md\|../steering/product.md" specs/requirements.md; then
        report_success "Requirements correctly references product strategy"
    fi
fi

# Check if tasks reference valid requirements
if [ -f "specs/tasks.md" ] && [ -f "specs/requirements.md" ]; then
    # Extract requirement IDs from tasks.md (R1, R2, etc.)
    task_req_ids=$(grep -o "R[0-9]\+" specs/tasks.md 2>/dev/null || true)
    
    if [ -n "$task_req_ids" ]; then
        echo "📝 Validating requirement references in tasks..."
        
        for req_id in $task_req_ids; do
            if grep -q "$req_id" specs/requirements.md 2>/dev/null; then
                report_success "Task references valid requirement: $req_id"
            else
                report_error "Task references non-existent requirement: $req_id"
            fi
        done
    else
        report_warning "No requirement references found in tasks.md"
    fi
fi

# Check if README.md references exist
if [ -f "README.md" ]; then
    echo "📖 Checking README references..."
    
    # Check for common reference patterns
    if grep -q "requirements\.md\|design\.md\|tasks\.md\|product\.md" README.md; then
        report_success "README contains document references"
    else
        report_warning "README doesn't reference other documents (may be intentional)"
    fi
fi

# Check for broken markdown links
echo "🔗 Checking for potential broken markdown links..."

# Auto-discover all markdown files in the repository
MD_FILES=$(find . -name "*.md" -type f ! -path "./.git/*" | sort)

for file in $MD_FILES; do
    if [ -f "$file" ]; then
        echo "🔍 Checking links in $file..."
        
        # Look for markdown links to local files (improved regex)
        # This regex captures links like [text](file.md) or [text](./path/file.md) or [text](../path/file.md)
        # but excludes http/https URLs and absolute paths starting with /
        broken_links=$(grep -oE '\[[^\]]*\]\([^)]+\)' "$file" 2>/dev/null | grep -v 'https\?://' | grep '\.md)' | while read -r match; do
            # Extract the link part (everything between parentheses)
            link=$(echo "$match" | sed 's/.*(\([^)]*\)).*/\1/')
            
            # Skip if it's an HTTP URL or anchor link
            if echo "$link" | grep -qE '^https?://|^#'; then
                continue
            fi
            
            # Resolve relative paths relative to the current file's directory
            file_dir=$(dirname "$file")
            if [[ "$link" == "../"* ]]; then
                target_file="$file_dir/$link"
            elif [[ "$link" == "./"* ]]; then
                target_file="$file_dir/$link"
            elif [[ "$link" == /* ]]; then
                target_file=".$link"  # Absolute path from repo root
            else
                target_file="$file_dir/$link"
            fi
            
            # Normalize the path (remove redundant . and ..)
            target_file=$(realpath -m "$target_file" 2>/dev/null || echo "$target_file")
            
            if [ ! -f "$target_file" ]; then
                echo "$file -> $link (resolves to $target_file)"
            fi
        done)
        
        if [ -n "$broken_links" ]; then
            echo -e "${RED}Broken links found:${NC}"
            echo "$broken_links"
            ERRORS=$((ERRORS + 1))
        else
            report_success "All links in $file are valid"
        fi
    fi
done

# Check interconnectedness notices
echo "📋 Checking interconnectedness notices..."

# Check for interconnectedness notices in specification documents
# Skip README.md and template files
for file in $MD_FILES; do
    # Skip certain files that don't need interconnectedness notices
    if [[ "$file" == "./README.md" ]] || [[ "$file" == *"template"* ]] || [[ "$file" == *"example"* ]]; then
        continue
    fi
    
    if [ -f "$file" ]; then
        if grep -q "Document Interconnectedness Notice" "$file"; then
            report_success "Found interconnectedness notice in $file"
        else
            report_warning "Missing interconnectedness notice in $file (may be intentional for non-specification documents)"
        fi
    fi
done

# Summary
echo ""
echo "📊 Validation Summary:"
if [ $ERRORS -eq 0 ]; then
    echo -e "${GREEN}✅ All validations passed!${NC}"
    exit 0
else
    echo -e "${RED}❌ Found $ERRORS error(s)${NC}"
    echo "Please fix the errors above before proceeding."
    exit 1
fi 