# Contributing to Kubernetes Multi-Cluster Management

Thank you for your interest in contributing! This document provides guidelines and instructions for contributing.

## Code of Conduct

- Be respectful and inclusive
- Welcome newcomers
- Focus on constructive feedback
- Help maintain a positive community

## How to Contribute

### Reporting Bugs

1. Check existing issues first
2. Use the bug report template
3. Include:
   - Clear description
   - Steps to reproduce
   - Expected vs actual behavior
   - Environment details
   - Logs and screenshots

### Suggesting Features

1. Check existing feature requests
2. Use the feature request template
3. Explain the use case
4. Describe the proposed solution

### Submitting Changes

1. Fork the repository
2. Create a feature branch:
```bash
   git checkout -b feature/your-feature-name
```

3. Make your changes:
   - Follow code style guidelines
   - Add tests if applicable
   - Update documentation

4. Commit your changes:
```bash
   git commit -m "feat: add new feature"
```
   
   Use conventional commits:
   - `feat:` New feature
   - `fix:` Bug fix
   - `docs:` Documentation
   - `refactor:` Code refactoring
   - `test:` Tests
   - `chore:` Maintenance

5. Push to your fork:
```bash
   git push origin feature/your-feature-name
```

6. Create a Pull Request

## Development Setup
```bash
# Clone repository
git clone https://github.com/uthrapathy-m/kubernetes-multi-cluster-management.git
cd kubernetes-multi-cluster-management

# Install dependencies
./scripts/setup-dev-environment.sh

# Run tests
./scripts/run-tests.sh
```

## Code Style

### Bash Scripts
- Use `#!/bin/bash`
- Set `set -e` for error handling
- Include comments
- Use meaningful variable names

### YAML
- 2 spaces for indentation
- Use `---` separator
- Include comments
- Validate with yamllint

### Terraform
- Use `terraform fmt`
- Include descriptions
- Follow AWS naming conventions

## Testing

### Local Testing
```bash
# Validate Terraform
terraform validate

# Test scripts
shellcheck scripts/*.sh

# Validate YAML
yamllint .
```

### Integration Testing
- Test in staging environment first
- Verify ArgoCD sync
- Check monitoring dashboards
- Run DR test

## Documentation

- Update relevant .md files
- Include code examples
- Add screenshots for UI changes
- Update CHANGELOG.md

## Review Process

1. Automated checks must pass
2. At least one approval required
3. All comments must be resolved
4. Documentation must be updated

## Release Process

1. Update version number
2. Update CHANGELOG.md
3. Create release tag
4. Deploy to staging
5. Deploy to production

## Questions?

- Open a GitHub issue
- Contact maintainers
- Check documentation

Thank you for contributing! 🚀
```

### `LICENSE`
```
MIT License

Copyright (c) 2024 Uthrapathy M

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.