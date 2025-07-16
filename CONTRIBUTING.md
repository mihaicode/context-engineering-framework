# Contributing to Context Engineering Framework

Thank you for your interest in contributing to the Context Engineering Framework! This guide will help you understand how to contribute effectively to this project.

## Table of Contents

- [Code of Conduct](#code-of-conduct)
- [Getting Started](#getting-started)
- [Types of Contributions](#types-of-contributions)
- [Development Guidelines](#development-guidelines)
- [Hook Development Standards](#hook-development-standards)
- [Template Proposal Process](#template-proposal-process)
- [Core Blueprint Updates](#core-blueprint-updates)
- [Testing Guidelines](#testing-guidelines)
- [Pull Request Process](#pull-request-process)

## Code of Conduct

This project adheres to a code of conduct focused on creating a welcoming environment for all contributors. Please be respectful, constructive, and collaborative in all interactions.

## Getting Started

1. **Fork the repository** and clone your fork locally
2. **Set up the development environment**:

   ```bash
   cd context-engineering-boilerplate
   ./templates/hooks/setup-hooks.sh  # Install validation hooks
   ```

3. **Test the validation system**:

   ```bash
   ./validate-docs.sh  # Run manual validation
   ```

## Types of Contributions

### 🐛 Bug Reports

- Use GitHub Issues with the "bug" label
- Include steps to reproduce, expected vs actual behavior
- Provide context about your environment (OS, shell, etc.)

### 💡 Feature Requests

- Use GitHub Issues with the "enhancement" label
- Explain the use case and benefits
- Consider if it fits the framework's core principles

### 📖 Documentation Improvements

- Fix typos, clarify instructions, add examples
- Ensure changes maintain document interconnectedness
- Update related documents when necessary

### 🔧 Code Contributions

- Hook improvements, new templates, framework enhancements
- Follow the guidelines below for specific types of changes

## Development Guidelines

### General Principles

1. **Maintain Interconnectedness**: All documents and templates must follow the interconnected documentation principles
2. **Backward Compatibility**: Changes should not break existing implementations
3. **Simplicity First**: Prefer simple, dependency-free solutions
4. **Clear Documentation**: All changes must include clear documentation

### File Organization

```
├── README.md                    # Main project overview
├── CONTRIBUTING.md             # This file
├── context-engineering-blueprint.md  # Core framework specification
├── implementation-guide.md     # Step-by-step implementation process
└── templates/                  # All template files
    ├── hooks/                  # Validation scripts
    ├── *-template.md          # Standard templates
    ├── *-template-lite.md     # Simplified templates
    └── agile-sprint-template.md # Sprint-focused template
```

## Hook Development Standards

### Shell Script Standards

All validation hooks must follow these standards:

#### 1. **POSIX Compatibility**

```bash
#!/bin/bash
# Use bash for consistency, but avoid bash-specific features when possible
set -e  # Exit on error
```

#### 2. **No External Dependencies**

- Use only standard Unix tools (grep, sed, awk, find, etc.)
- No external packages or tools required
- Ensure compatibility across different Unix systems

#### 3. **Error Handling**

```bash
# Define error reporting functions
report_error() {
    echo -e "${RED}ERROR: $1${NC}" >&2
    ERRORS=$((ERRORS + 1))
}

report_warning() {
    echo -e "${YELLOW}WARNING: $1${NC}" >&2
}
```

#### 4. **Output Formatting**

```bash
# Use consistent color coding
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Provide clear, actionable messages
echo -e "${GREEN}✓ Validation passed${NC}"
echo -e "${RED}❌ Error: Specific issue description${NC}"
```

#### 5. **Hook Integration Safety**

- **NEVER overwrite existing hooks** - always append or merge
- Check if validation is already present before adding
- Provide clear feedback about existing hook modifications
- Use the pattern from `setup-hooks.sh`:

```bash
HOOK_FILE=".git/hooks/pre-commit"
if [ -f "$HOOK_FILE" ]; then
    if ! grep -q "validate-references.sh" "$HOOK_FILE"; then
        # Append to existing hook
        echo "" >> "$HOOK_FILE"
        echo "# Added by context-engineering-boilerplate" >> "$HOOK_FILE"
        # Add validation call
    fi
else
    # Create new hook
fi
```

#### 6. **Testing Requirements**

Every hook must include:

- Self-validation capabilities
- Test mode for dry-run execution
- Clear success/failure exit codes
- Comprehensive error messages

### Hook Testing

Before submitting hook changes:

```bash
# Test individual hooks
./templates/hooks/validate-commit.sh "Test message (R1)"
./templates/hooks/validate-references.sh

# Test hook installation
./templates/hooks/setup-hooks.sh

# Test integration with git
echo "Test commit (R1)" > test-commit.txt
git add test-commit.txt
git commit -m "Test commit message (R1)"
```

## Template Proposal Process

### 1. **Assess Need**

- Is this addressing a common use case?
- Does it fit within the framework's philosophy?
- Would it complement existing templates?

### 2. **Create Proposal Issue**

Open a GitHub Issue with:

- **Title**: `[Template Proposal] Template Name`
- **Use Case**: Specific scenarios where this template would be valuable
- **Scope**: What the template would include/exclude
- **Relationship**: How it relates to existing templates
- **Examples**: Mock-up or outline of the proposed template

### 3. **Template Development Standards**

#### Structure Requirements

```markdown
# [Template Title]

> **📋 Document Interconnectedness Notice**: This document is part of an interconnected specification system. Changes to [specific aspect] may impact [specific other documents]. Always review and update related documents when modifying [specific elements].

[Template content following the established patterns]
```

#### Consistency Rules

- **Requirement References**: Use `(R1)`, `(R2)` format consistently
- **Human Checkpoints**: Include appropriate checkpoints with SLA and escalation
- **Verification Criteria**: Every task needs clear completion criteria
- **Phase Structure**: Follow logical progression from setup to completion

#### Template Variants

If creating a new template, consider if these variants are needed:

- **Standard Version**: Comprehensive template for complex projects
- **Lite Version**: Simplified template for smaller projects
- **Sprint Version**: Sprint-focused variant if applicable

### 4. **Review Process**

1. Submit Pull Request with the new template
2. Include example usage or filled-out template
3. Update relevant documentation (README.md, implementation-guide.md)
4. Ensure validation scripts work with the new template
5. Get review from framework maintainers

## Core Blueprint Updates

The `context-engineering-blueprint.md` is the foundational document. Changes require special care:

### 1. **Impact Assessment**

- Does this change affect existing implementations?
- Do templates need updates to match?
- Are there breaking changes to the framework?

### 2. **Change Process**

1. **Discuss First**: Open an issue to discuss the proposed change
2. **Document Impact**: List all affected documents and templates
3. **Coordinated Updates**: Update blueprint, implementation guide, and templates together
4. **Version Consideration**: Major changes may require version bump

### 3. **Core Principles (Rarely Changed)**

These foundational elements require community discussion:

- Document interconnectedness requirements
- Progressive disclosure methodology
- Verification-driven development approach
- Phased implementation structure

## Testing Guidelines

### Template Testing

1. **Fill Out Template**: Create a complete example following the template
2. **Validation Testing**: Ensure all validation hooks pass
3. **Cross-Reference Testing**: Verify document links work correctly
4. **Human Checkpoint Testing**: Ensure checkpoints are realistic and actionable

### Hook Testing

1. **Positive Cases**: Test with valid inputs
2. **Negative Cases**: Test with invalid inputs
3. **Edge Cases**: Test with empty files, missing files, malformed content
4. **Integration Testing**: Test with existing git hooks

### Documentation Testing

1. **Link Validation**: All internal links must work
2. **Example Validation**: All code examples must be functional
3. **Consistency Check**: Terminology and format consistency
4. **Completeness Check**: No missing steps or unclear instructions

## Pull Request Process

### 1. **Pre-Submission Checklist**

- [ ] All validation hooks pass locally
- [ ] Documentation updated for any changes
- [ ] Tests written and passing
- [ ] Cross-references updated if needed
- [ ] Commit messages follow format (reference issue numbers)

### 2. **PR Description Template**

```markdown
## Changes Made
Brief description of what was changed and why.

## Type of Change
- [ ] Bug fix
- [ ] New feature
- [ ] Documentation update
- [ ] Template addition/modification
- [ ] Hook improvement
- [ ] Core framework change

## Testing Done
- [ ] Validation hooks pass
- [ ] Manual testing completed
- [ ] Documentation links verified
- [ ] Examples work as expected

## Related Issues
Closes #[issue-number]

## Additional Notes
Any additional context or considerations.
```

### 3. **Review Criteria**

PRs will be reviewed for:

- **Functionality**: Does it work as intended?
- **Standards Compliance**: Follows coding/documentation standards
- **Framework Alignment**: Fits with framework principles
- **Testing**: Adequate testing provided
- **Documentation**: Clear and complete documentation

### 4. **Merge Process**

- Requires approval from framework maintainers
- All automated checks must pass
- Documentation must be up to date
- Breaking changes require special consideration

## Questions or Need Help?

- **General Questions**: Open a GitHub Issue with the "question" label
- **Bug Reports**: Use the "bug" label with reproduction steps
- **Feature Requests**: Use the "enhancement" label with detailed use case

Thank you for contributing to making AI-assisted development more effective and reliable!
