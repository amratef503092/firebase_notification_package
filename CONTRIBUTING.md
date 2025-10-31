# Contributing to Firebase Notification Service

First off, thank you for considering contributing to Firebase Notification Service! 🎉

## How to Contribute

### Using This Package

You can use this package in two ways:

#### 1. Use the Main Repository (Recommended)

```yaml
dependencies:
  firebase_notification_service:
    git:
      url: https://github.com/amratef503092/firebase_notification_package.git
      ref: main
```

**Benefits:**
- ✅ Get official updates and bug fixes
- ✅ Maintained and tested by the core team
- ✅ Stable and reliable

#### 2. Fork and Customize

If you need custom modifications:

1. Fork this repository to your GitHub account
2. Clone your fork:
```bash
git clone https://github.com/amratef503092/firebase_notification_package.git
```

3. Make your changes
4. Use your fork in your project:
```yaml
dependencies:
  firebase_notification_service:
    git:
      url: https://github.com/amratef503092/firebase_notification_package.git
      ref: main
```

**Note:** If you make improvements that could benefit others, please consider submitting a Pull Request back to this repository!

---

## Contributing Changes

### Reporting Bugs

1. Check if the bug hasn't already been reported in [Issues](https://github.com/amratef503092/firebase_notification_package/issues)
2. Create a new issue with:
   - Clear title and description
   - Steps to reproduce
   - Expected vs actual behavior
   - Flutter/Dart version
   - Platform (Android/iOS)

### Suggesting Features

1. Check if the feature hasn't been suggested in [Issues](https://github.com/amratef503092/firebase_notification_package/issues)
2. Create a new issue with:
   - Clear description of the feature
   - Use cases
   - Potential implementation approach (if you have ideas)

### Pull Requests

1. **Fork the repository**
2. **Create a branch** for your changes:
   ```bash
   git checkout -b feature/your-feature-name
   # or
   git checkout -b fix/your-bug-fix
   ```

3. **Make your changes:**
   - Follow the existing code style
   - Add tests if applicable
   - Update documentation
   - Follow SOLID principles

4. **Test your changes:**
   ```bash
   flutter test
   flutter analyze
   ```

5. **Commit your changes:**
   ```bash
   git commit -m "Add: Description of your changes"
   ```
   
   Use prefixes:
   - `Add:` for new features
   - `Fix:` for bug fixes
   - `Update:` for updates to existing features
   - `Docs:` for documentation changes
   - `Refactor:` for code refactoring

6. **Push to your fork:**
   ```bash
   git push origin feature/your-feature-name
   ```

7. **Create a Pull Request** on GitHub:
   - Clear title and description
   - Link to related issues
   - Screenshots/videos if UI related

---

## Code Guidelines

### Architecture

- Follow **SOLID principles**
- Maintain **separation of concerns**
- Use **interfaces** for testability
- Keep methods **focused and single-purpose**

### Code Style

- Follow [Dart Style Guide](https://dart.dev/guides/language/effective-dart/style)
- Use meaningful variable and method names
- Add comments for complex logic
- Document public APIs

### Testing

- Add unit tests for new features
- Test edge cases
- Ensure tests pass before submitting PR

### Documentation

- Update README if adding features
- Add code examples
- Update CHANGELOG.md

---

## Development Setup

1. **Clone the repository:**
   ```bash
   git clone https://github.com/amratef503092/firebase_notification_package.git
   cd firebase_notification_service
   ```

2. **Get dependencies:**
   ```bash
   flutter pub get
   ```

3. **Run tests:**
   ```bash
   flutter test
   ```

4. **Run example app:**
   ```bash
   cd example
   flutter run
   ```

5. **Analyze code:**
   ```bash
   flutter analyze
   ```

---

## Version Control

### About This Repository

This is the **official maintained version** of the package. While you're welcome to:
- ✅ Fork and customize for your needs
- ✅ Submit Pull Requests with improvements
- ✅ Report bugs and suggest features

Please note:
- ⚠️ **This repository** is the official source
- ⚠️ **Forks** are independent and won't receive automatic updates
- ✅ **Pull Requests** can bring your improvements to the main version

### Maintaining Your Fork

If you fork this repository:

1. **Keep it updated:**
   ```bash
   # Add upstream
   git remote add upstream https://github.com/amratef503092/firebase_notification_package.git
   
   # Fetch updates
   git fetch upstream
   
   # Merge updates
   git merge upstream/main
   ```

2. **Track your customizations:**
   - Document changes in your fork's README
   - Keep your fork's changes minimal if possible
   - Consider PRs for improvements

---

## Questions?

- Open an [Issue](https://github.com/amratef503092/firebase_notification_package/issues)
- Check existing [Discussions](https://github.com/amratef503092/firebase_notification_package/discussions)

---

Thank you for contributing! 🙏

