# Branching Strategy

This document describes how to create branches and merge changes in the **Liasse-App-IOS** repository.

## Main branches

| Branch    | Purpose                                                                     |
|-----------|-----------------------------------------------------------------------------|
| `main`    | **Release branch.** Holds only stable code that has shipped (or is shipping). Nobody commits to `main` directly. |
| `develop` | **Development branch.** All finished features and bug fixes are merged here. Every working branch is created from it. |

```
main      ──●────────────────────●──────────────  (releases)
             \                  /
develop       ●──●──●──●──●──●──●──●──●──────────  (integration)
                 \     /  \     /
feature/...       ●──●     \   /
bugfix/...                  ●─●
```

## Working branches

Every working branch is **created only from `develop`** and **merged only back into `develop`**.

| Type    | Prefix     | When to use                              | Example                         |
|---------|------------|------------------------------------------|---------------------------------|
| Feature | `feature/` | New functionality or improvements        | `feature/login-screen`          |
| Bug fix | `bugfix/`  | Fixing a bug found in `develop`          | `bugfix/crash-on-profile-open`  |

### Naming rules

- Lowercase Latin letters only, words separated by hyphens: `feature/push-notifications`.
- The name briefly describes the change.
- If there is a tracker ticket, include its number: `feature/LIA-123-login-screen`, `bugfix/LIA-456-fix-crash`.

## Creating a branch

### Feature

```bash
git checkout develop
```

```bash
git pull origin develop
```

```bash
git checkout -b feature/feature-name
```

```bash
git push -u origin feature/feature-name
```

### Bug fix

```bash
git checkout develop
```

```bash
git pull origin develop
```

```bash
git checkout -b bugfix/bugfix-name
```

```bash
git push -u origin bugfix/bugfix-name
```

> ⚠️ Always update `develop` (`git pull`) before creating a branch, so you start from the latest code.

## Merging changes

1. Before opening a Pull Request, bring the latest `develop` into your branch:

   ```bash
   git fetch origin
   ```

   ```bash
   git merge origin/develop
   ```

2. Open a **Pull Request** from your branch into `develop` (not `main`!).
3. The PR needs a code review (at least 1 approval) and must pass all CI checks.
4. Delete the working branch after it is merged.

## Release

1. When `develop` is stable and ready to ship, open a Pull Request from `develop` into `main`.
2. After it is merged into `main`, tag the version:

   ```bash
   git checkout main
   ```

   ```bash
   git pull origin main
   ```

   ```bash
   git tag -a v1.0.0 -m "Release 1.0.0"
   ```

   ```bash
   git push origin v1.0.0
   ```

## Quick reference: do's and don'ts

✅ Do:
- Create `feature/*` and `bugfix/*` from `develop`.
- Merge `feature/*` and `bugfix/*` into `develop` through a Pull Request.
- Merge `develop` into `main` when releasing.

❌ Don't:
- Commit directly to `main` or `develop`.
- Create working branches from `main`.
- Merge `feature/*` or `bugfix/*` directly into `main`.
