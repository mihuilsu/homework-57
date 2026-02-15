# Contributing to Node.js HTTP Server

First off, thank you for considering contributing to this project! It's people like you that make this project better.

## Table of Contents

- [Code of Conduct](#code-of-conduct)
- [How Can I Contribute?](#how-can-i-contribute)
- [Development Setup](#development-setup)
- [Coding Standards](#coding-standards)
- [Commit Guidelines](#commit-guidelines)
- [Pull Request Process](#pull-request-process)
- [Testing](#testing)
- [Documentation](#documentation)

## Code of Conduct

This project and everyone participating in it is governed by basic principles of respect and professionalism. By participating, you are expected to uphold this code.

### Our Standards

- Be respectful and inclusive
- Accept constructive criticism gracefully
- Focus on what is best for the community
- Show empathy towards other community members

## How Can I Contribute?

### Reporting Bugs

Before creating bug reports, please check existing issues to avoid duplicates.

**When submitting a bug report, include:**

- A clear and descriptive title
- Steps to reproduce the behavior
- Expected behavior
- Actual behavior
- Node.js version (`node --version`)
- Operating system and version
- Any error messages or stack traces

**Example:**

```markdown
**Bug:** Server crashes on malformed POST data

**Steps to Reproduce:**
1. Start server with `node server.js`
2. Send POST request with invalid data
3. Server crashes with error

**Expected:** Server should return 400 Bad Request
**Actual:** Server crashes

**Environment:**
- Node.js: v18.17.0
- OS: Ubuntu 22.04
```

### Suggesting Enhancements

Enhancement suggestions are tracked as GitHub issues.

**When submitting an enhancement:**

- Use a clear and descriptive title
- Provide a detailed description of the proposed functionality
- Explain why this enhancement would be useful
- List any alternative solutions you've considered

### Your First Code Contribution

Unsure where to begin? Look for issues labeled:

- `good first issue` - Good for newcomers
- `help wanted` - Extra attention needed
- `bug` - Something isn't working
- `enhancement` - New feature or request

## Development Setup

### Prerequisites

- Node.js >= 14.0.0
- Git

### Setup Steps

1. Fork the repository
2. Clone your fork:
```bash
git clone https://github.com/your-username/nodejs-http-server.git
cd nodejs-http-server
```

3. Create a branch:
```bash
git checkout -b feature/your-feature-name
```

4. Make your changes

5. Test your changes:
```bash
node server.js
./test.sh
```

## Coding Standards

### General Guidelines

- Use meaningful variable and function names
- Write clear comments for complex logic
- Keep functions small and focused
- Follow the existing code style
- No external dependencies (use only Node.js built-in modules)

### JavaScript Style Guide

```javascript
// Use const for constants
const PORT = 3000;

// Use let for variables that will change
let bodySize = 0;

// Function naming: camelCase, descriptive
function handleGetRequest(req, res) {
  // Function implementation
}

// Comments: Explain why, not what
// Check if body size exceeds limit to prevent DoS
if (bodySize > MAX_BODY_SIZE) {
  // ...
}

// Use template literals for strings
const message = `Server running on port ${PORT}`;

// Use arrow functions for callbacks
data.map(item => item.value);

// Proper error handling
try {
  // Code that might throw
} catch (error) {
  console.error('Error:', error);
  // Handle error appropriately
}
```

### File Organization

```
handlers/     - Request handlers
routes/       - Routing logic
utils/        - Utility functions
*.md          - Documentation files
```

### Code Comments

```javascript
/**
 * Generate HTML page with proper structure
 * @param {string} title - Page title
 * @param {string} body - HTML body content
 * @returns {string} Complete HTML page
 */
function generateHTML(title, body) {
  // Implementation
}
```

## Commit Guidelines

### Commit Message Format

```
<type>(<scope>): <subject>

<body>

<footer>
```

### Types

- `feat`: New feature
- `fix`: Bug fix
- `docs`: Documentation changes
- `style`: Code style changes (formatting, etc.)
- `refactor`: Code refactoring
- `test`: Adding or updating tests
- `chore`: Maintenance tasks

### Examples

```bash
# Feature
git commit -m "feat(handlers): add JSON response support"

# Bug fix
git commit -m "fix(validation): correct email validation regex"

# Documentation
git commit -m "docs(readme): update installation instructions"

# Refactoring
git commit -m "refactor(router): simplify route matching logic"
```

### Commit Best Practices

- Use present tense ("add feature" not "added feature")
- Use imperative mood ("move cursor to..." not "moves cursor to...")
- Limit the first line to 72 characters
- Reference issues and pull requests when relevant

## Pull Request Process

### Before Submitting

1. **Test your changes:**
```bash
node server.js
./test.sh
```

2. **Update documentation:**
- Update README.md if needed
- Update CHANGELOG.md
- Add JSDoc comments to new functions

3. **Ensure code quality:**
- Follow coding standards
- No console.log statements (use console.error for errors)
- Proper error handling

### Submitting a Pull Request

1. Push your branch to your fork:
```bash
git push origin feature/your-feature-name
```

2. Open a Pull Request with:
   - Clear title describing the change
   - Detailed description of changes
   - Reference to related issues
   - Screenshots (if applicable)

3. Address review feedback

### Pull Request Template

```markdown
## Description
Brief description of changes

## Type of Change
- [ ] Bug fix
- [ ] New feature
- [ ] Breaking change
- [ ] Documentation update

## Testing
Describe how you tested your changes

## Checklist
- [ ] Code follows project style guidelines
- [ ] Self-review completed
- [ ] Comments added for complex code
- [ ] Documentation updated
- [ ] No new warnings generated
- [ ] Tests pass
- [ ] CHANGELOG.md updated
```

## Testing

### Manual Testing

```bash
# Start the server
node server.js

# In another terminal, run tests
./test.sh
```

### Testing Checklist

- [ ] All GET routes work correctly
- [ ] POST form submission works
- [ ] Form validation works
- [ ] XSS prevention works
- [ ] Error pages display correctly
- [ ] 404 handling works
- [ ] Payload size limiting works
- [ ] Security headers are set

### Adding New Tests

When adding new features, add corresponding tests to `test.sh`:

```bash
# Add your test
test_status "Your test name" "$BASE_URL/your-route" "GET" "" "200"
```

## Documentation

### What to Document

- New features and how to use them
- Changes to existing features
- Breaking changes
- Configuration options
- API changes

### Documentation Files

- `README.md` - Main project documentation
- `EXAMPLES.md` - Usage examples
- `ARCHITECTURE.md` - System design
- `DEPLOYMENT.md` - Deployment guides
- `CHANGELOG.md` - Version history

### Documentation Style

- Use clear, concise language
- Include code examples
- Add diagrams when helpful
- Keep it up to date

## Questions?

Feel free to open an issue with the `question` label if you need help or clarification.

## Recognition

Contributors will be recognized in:
- Project README
- Release notes
- CHANGELOG

Thank you for contributing! 🎉
