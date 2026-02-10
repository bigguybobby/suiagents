# Contributing to SuiAgents

Thank you for your interest in contributing to SuiAgents! We welcome contributions from the community.

## Getting Started

1. **Fork the repository**
   ```bash
   git clone https://github.com/bigguybobby/suiagents.git
   cd suiagents
   ```

2. **Install Sui CLI**
   Follow instructions at [docs.sui.io](https://docs.sui.io/guides/developer/getting-started/sui-install)

3. **Build the project**
   ```bash
   sui move build
   ```

4. **Run tests**
   ```bash
   sui move test
   ```

## Development Workflow

1. **Create a branch**
   ```bash
   git checkout -b feature/your-feature-name
   ```

2. **Make your changes**
   - Write clean, documented Move code
   - Follow existing code style
   - Add tests for new functionality

3. **Test your changes**
   ```bash
   sui move test
   sui move build
   ```

4. **Commit your changes**
   ```bash
   git add .
   git commit -m "feat: describe your changes"
   ```

   Use conventional commit messages:
   - `feat:` - New features
   - `fix:` - Bug fixes
   - `docs:` - Documentation changes
   - `test:` - Test additions/changes
   - `refactor:` - Code refactoring
   - `chore:` - Build/tooling changes

5. **Push and create a Pull Request**
   ```bash
   git push origin feature/your-feature-name
   ```

## Code Style

### Move Code
- Use 4-space indentation
- Add comments for complex logic
- Document all public functions
- Use descriptive variable names
- Follow Sui Move best practices

### Example
```move
/// Submit feedback for an agent
/// 
/// # Arguments
/// * `registry` - Mutable reference to the reputation registry
/// * `agent_id` - ID of the agent receiving feedback
/// * `rating` - Rating value (1-5)
/// * `comment` - Textual feedback
public entry fun submit_feedback(
    registry: &mut ReputationRegistry,
    agent_id: ID,
    rating: u8,
    comment: String,
    ctx: &mut TxContext
) {
    // Implementation
}
```

## Testing

### Unit Tests
Write unit tests for all new functionality:

```move
#[test]
fun test_register_agent() {
    // Test implementation
}

#[test]
#[expected_failure(abort_code = 0)]
fun test_unauthorized_update() {
    // Test implementation
}
```

### Integration Tests
Test module interactions and edge cases.

## Pull Request Guidelines

1. **Title**: Use clear, descriptive titles
2. **Description**: Explain what and why
3. **Tests**: Include tests for new features
4. **Documentation**: Update docs if needed
5. **Single Purpose**: One feature/fix per PR

## Reporting Issues

### Bug Reports
Include:
- Clear description of the bug
- Steps to reproduce
- Expected vs actual behavior
- Environment (Sui version, OS, etc.)
- Error messages/logs

### Feature Requests
Include:
- Use case description
- Proposed solution
- Alternative approaches considered
- Impact on existing functionality

## Security

**Do not open public issues for security vulnerabilities.**

Email security@suiagents.dev with:
- Description of the vulnerability
- Steps to reproduce
- Potential impact
- Suggested fix (if any)

## Community

- **GitHub Discussions**: For questions and ideas
- **Issues**: For bugs and feature requests
- **Pull Requests**: For code contributions

## Code of Conduct

Be respectful and professional:
- Welcome newcomers
- Be constructive in feedback
- Focus on the work, not the person
- Respect different viewpoints

## License

By contributing, you agree that your contributions will be licensed under the MIT License.

## Questions?

Open a GitHub Discussion or reach out to the maintainers.

Thank you for making SuiAgents better! 🌊
