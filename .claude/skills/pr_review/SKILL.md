name: PR Review - SOLID, DRY, KISS

# PR Review Skill: SOLID, DRY, KISS Principles

## Purpose

This skill is designed to review pull requests (PRs) for code quality and maintainability, ensuring that all code adheres to the following principles:

- **SOLID** (Single Responsibility, Open/Closed, Liskov Substitution, Interface Segregation, Dependency Inversion)
- **DRY** (Don't Repeat Yourself)
- **KISS** (Keep It Simple, Stupid)

## Clean Architecture Principles

- Separation of concerns: Presentation, domain, and data layers must be clearly separated.
- Business logic should be independent of frameworks and UI.
- Dependencies must always point inwards (outer layers depend on inner layers, never vice versa).
- Entities and use cases must not depend on infrastructure or external libraries.
- Data sources, frameworks, and devices are implementation details and should be isolated.

## Security & Dependency Checklist

- **Data Security**
  - Device ID and other sensitive data must be stored only in secure storage (e.g., secure storage, not plain SharedPreferences).
  - It is forbidden to log, print, or expose deviceId or other sensitive data in plain text.
  - Device ID should only be used where necessary and must not be duplicated in different parts of the code.

- **Dependencies**
  - Avoid unnecessary dependencies: if a library is used only in one place and can be replaced with standard means, prefer standard libraries.
  - Remove unused or obsolete dependencies.
  - Prefer standard Dart/Flutter libraries unless a third-party dependency provides significant value.

## Review Checklist

### 1. SOLID Principles

- Each class and function should have a single responsibility.
- Code should be open for extension but closed for modification.
- Subtypes must be substitutable for their base types.
- No client should be forced to depend on methods it does not use.
- High-level modules should not depend on low-level modules; both should depend on abstractions.

### 2. DRY Principle

- No code duplication. Common logic should be extracted into reusable functions or classes.
- Avoid copy-paste blocks; use composition or inheritance where appropriate.

### 3. KISS Principle

- Code should be as simple as possible, but no simpler.
- Avoid unnecessary complexity, over-engineering, or premature optimization.
- Prefer clear, straightforward solutions over clever but obscure ones.

### 4. Clean Architecture

- Ensure that code respects layer boundaries (no domain logic in UI, no framework code in domain, etc).
- Check that dependencies point only from outer to inner layers.
- Verify that business rules are not coupled to infrastructure or frameworks.
- Confirm that data access and external APIs are abstracted behind interfaces/repositories.

- For each PR, check all new and modified code for adherence to the above principles.
- Leave comments on any violations, suggesting concrete improvements.
- Approve only if the code is clean, maintainable, and follows SOLID, DRY, and KISS.

## Example Comments

- "This class has multiple responsibilities. Please refactor to follow SRP (Single Responsibility Principle)."
- "There is duplicated logic here and in X. Please extract to a shared method (DRY)."
- "This method is overly complex. Can it be simplified? (KISS)"

---

**Use this skill to ensure every PR upholds the highest standards of code quality and maintainability.**

