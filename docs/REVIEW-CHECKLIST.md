# REVIEW-CHECKLIST.md

## Code Review Checklist

**Project:** Moviq  
**Use for:** Pull Request reviews and self-review before submission

---

## Architecture

- [ ] Feature follows feature-based structure under `lib/features/<feature>/`
- [ ] Directory structure matches: data/, domain/, presentation/
- [ ] Dependencies point inward (Presentation → Domain ← Data)
- [ ] No business logic in UI widgets
- [ ] No direct API calls from presentation layer
- [ ] Use cases are in domain layer, not data or presentation
- [ ] Repository interfaces are in domain, implementations in data

## State Management

- [ ] Only one state management approach used (Bloc/Cubit via `flutter_bloc`; no Provider/Riverpod/GetX)
- [ ] Cubits live in `presentation/cubit/` and are provided/disposed correctly (`BlocProvider.value` for GetIt singletons; local Cubits closed)
- [ ] Widgets read state through `BlocBuilder`/`BlocSelector`/`context.read` and contain no business logic
- [ ] Loading, error, and success states are all handled
- [ ] State is immutable (`Equatable` or `sealed`) where applicable

## UI/UX (Clean Minimal)

- [ ] Uses `ThemeData`/`ColorScheme`/`context.moviq` tokens consistently (brand palette in `AppColors`)
- [ ] No hardcoded colors; uses theme colors
- [ ] Uses `const` constructors where possible
- [ ] Uses `ListView.builder` for long lists
- [ ] Responsive layout using LayoutBuilder/MediaQuery
- [ ] Semantics labels for accessibility (screen readers)
- [ ] Minimum touch target 44x44 dp
- [ ] Loading states shown for async operations
- [ ] Empty states with clear messaging
- [ ] Error states with user-friendly messages

## Code Quality

- [ ] Follows flutter_lints rules
- [ ] No `print()` statements in production code
- [ ] Meaningful variable and function names
- [ ] Functions are small and single-purpose
- [ ] `final` and `const` used where possible
- [ ] Doc comments on public APIs and classes
- [ ] No commented-out code left in files
- [ ] No unused imports
- [ ] Proper error handling (no empty catch blocks)

## Data Layer

- [ ] Models are separate from entities
- [ ] Models have `fromJson`/`toJson` or use json_serializable
- [ ] Data sources handle API/local storage only
- [ ] Repository implementation handles data source switching
- [ ] Errors are mapped to Failure classes, not thrown as raw exceptions
- [ ] Secure storage used for tokens (flutter_secure_storage)
- [ ] No sensitive data logged

## Testing

- [ ] Unit tests for domain layer use cases and pure rules (e.g. pricing, formatters)
- [ ] Cubit tests for state transitions (load, filter, create, cancel, errors)
- [ ] Widget tests for presentation layer pages/flows
- [ ] Tests isolate dependencies (GetIt reset + in-memory data sources or test doubles)
- [ ] Test names are descriptive (Given/When/Then pattern)
- [ ] Edge cases covered (empty data, errors, loading)

## Security

- [ ] API keys in .env, not in source code
- [ ] .env is in .gitignore
- [ ] All API calls over HTTPS
- [ ] Tokens stored in encrypted storage
- [ ] No passwords stored locally
- [ ] No sensitive data in logs or error messages shown to user

## Performance

- [ ] No unnecessary rebuilds
- [ ] Const widgets used appropriately
- [ ] Images cached and use placeholders
- [ ] List pagination for large datasets
- [ ] App launch time acceptable (< 2s)

## Git & Commit

- [ ] Branch created from main
- [ ] Commit message follows conventional commits (feat:, fix:, refactor:, docs:, test:)
- [ ] PR description includes changes and testing notes
- [ ] Screenshots attached for UI changes (if applicable)

---

## Reviewer Sign-Off

- [ ] Architecture approved
- [ ] Code quality approved
- [ ] UI/UX approved
- [ ] Tests approved
- [ ] Security approved

**Reviewer:** ___________________  
**Date:** ___________________  
**Approved:** ☐ Yes ☐ No
