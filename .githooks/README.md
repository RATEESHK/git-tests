# Git Flow Enforcement Hook Suite

> **Enterprise-grade Git hooks for enforcing Git Flow branching strategy, curated history, and development best practices.**

[![Version](https://img.shields.io/badge/version-1.0.0-blue.svg)]()
[![License](https://img.shields.io/badge/license-MIT-green.svg)]()
[![Platform](https://img.shields.io/badge/platform-Linux%20%7C%20macOS%20%7C%20Windows-lightgrey.svg)]()

## 📋 Table of Contents

- [Overview](#overview)
- [Features](#features)
- [Installation](#installation)
- [Git Flow Branching Model](#git-flow-branching-model)
- [Branch Naming Conventions](#branch-naming-conventions)
- [Commit Message Format](#commit-message-format)
- [Curated History Policy](#curated-history-policy)
- [Custom Commands](#custom-commands)
- [Configuration](#configuration)
- [Bypass Mechanisms](#bypass-mechanisms)
- [Troubleshooting](#troubleshooting)
- [Examples](#examples)
- [Architecture](#architecture)

---

## 🎯 Overview

This hook suite implements comprehensive enforcement of the [Git Flow branching model](https://nvie.com/posts/a-successful-git-branching-model/) with additional quality-of-life features for modern development workflows.

### Why Use This?

- **Consistency**: Enforce naming conventions and commit standards across the team
- **Quality**: Maintain clean, curated git history
- **Safety**: Prevent accidental commits to protected branches
- **Automation**: Run linters, tests, and custom checks automatically
- **Guidance**: Context-aware error messages with exact recovery steps

---

## ✨ Features

### 🔒 Branch Naming Enforcement
- ✅ Git Flow compliant branch patterns
- ✅ **Base branch validation** (prevents feat from main, hotfix from develop) ⭐ NEW
- ✅ Automatic JIRA ID extraction
- ✅ Context-aware validation
- ✅ Detailed error messages with examples

### 📝 Commit Message Standards
- ✅ Enforced format: `<type>: <JIRA-ID> <description>`
- ✅ Auto-population from branch name
- ✅ Support for special commits (merge, revert)
- ✅ Validation at commit and patch application

### 📚 Curated History
- ✅ Configurable commit count limits (default: 5)
- ✅ Linear history enforcement (no merge commits)
- ✅ Foxtrot merge detection
- ✅ Squash guidance and automation hints

### 🛡️ Protected Branches
- ✅ Prevent direct commits to main/develop
- ✅ Warnings on checkout
- ✅ Emergency bypass option
- ✅ Pull Request workflow enforcement

### 🔧 Custom Command Framework
- ✅ Priority-based execution
- ✅ Mandatory vs optional commands
- ✅ Timeout handling
- ✅ Parallel execution support
- ✅ Lint-staged integration
- ✅ Auto-fix and re-staging

### 💡 Smart Hints
- ✅ Lockfile change detection (all package managers)
- ✅ Infrastructure as Code (IaC) warnings
- ✅ CI/CD configuration alerts
- ✅ Post-rebase force-push reminders

### 📊 Logging & Debugging
- ✅ Comprehensive structured logging
- ✅ Stack traces on errors
- ✅ Daily log rotation
- ✅ Debug-friendly output

---

## 🚀 Installation

### Linux / macOS

```bash
cd /path/to/your/repo
./.githooks/install-hooks.sh
```

### Windows

**Option 1: Using Batch Script (Recommended)**
```cmd
cd \path\to\your\repo
.githooks\install-hooks.bat
```

**Option 2: Using Git Bash**
```bash
cd /path/to/your/repo
./.githooks/install-hooks.sh
```

### What Gets Installed?

1. **Git Configuration**
   - `core.hooksPath` → `.githooks`
   - `rebase.autosquash` → `true`
   - `fetch.prune` → `true`
   - `hooks.maxCommits` → `5`

2. **Active Hooks**
   - `pre-commit` - Protected branch & custom commands
   - `prepare-commit-msg` - Auto-populate JIRA ID
   - `commit-msg` - Validate message format
   - `post-commit` - Smart hints
   - `pre-push` - Branch naming & history validation
   - `post-checkout` - **Git Flow base branch enforcement** ⭐ NEW
   - `post-rewrite` - Force-push reminders
   - `applypatch-msg` - Patch message validation

3. **Infrastructure**
   - Logging directory: `.git/hooks-logs/`
   - Sample config: `.githooks/commands.conf`

---

## 🌳 Git Flow Branching Model

This hook suite enforces the [Git Flow](https://nvie.com/posts/a-successful-git-branching-model/) branching strategy.

### Branch Types

#### 🟢 Long-lived Branches

| Branch | Purpose | Lifetime | Protected |
|--------|---------|----------|-----------|
| `main` | Production-ready code | Permanent | ✅ Yes |
| `develop` | Integration branch | Permanent | ✅ Yes |
| `release/*` | Release preparation | Until merged | ⚠️ Partial |

#### 🔵 Short-lived Branches

| Type | Base Branch | Merge Target | Naming Pattern | Example |
|------|-------------|--------------|----------------|---------|
| Feature | `develop` ✅ | `develop` | `feat-JIRA-123-description` | `feat-AUTH-456-add-oauth` |
| Bugfix | `develop` ✅ | `develop` | `fix-JIRA-123-description` | `fix-API-789-null-pointer` |
| Hotfix | `main` ✅ | `main` + `develop` | `hotfix-JIRA-123-description` | `hotfix-SEC-101-xss-patch` |
| Support | `develop` ✅ | `develop` | `<type>-JIRA-123-description` | `docs-DOC-202-api-guide` |

**⭐ NEW:** Base branches are now **strictly enforced** at creation time!

- ❌ `git checkout -b feat-X-123 main` → **BLOCKED** (feature must be from develop)
- ❌ `git checkout -b hotfix-X-123 develop` → **BLOCKED** (hotfix must be from main)
- ✅ `git checkout -b feat-X-123 develop` → **ALLOWED**
- ✅ `git checkout -b hotfix-X-123 main` → **ALLOWED**

### Workflow Example

```bash
# Start new feature
git checkout develop
git pull origin develop
git checkout -b feat-PROJ-123-user-authentication develop
git config branch.feat-PROJ-123-user-authentication.base develop

# Work on feature
git add .
git commit -m "feat: PROJ-123 Add login endpoint"
git commit -m "feat: PROJ-123 Add JWT validation"

# Squash if needed (before push)
git rebase -i develop

# Push and create PR
git push origin feat-PROJ-123-user-authentication
# Create Pull Request: feat-PROJ-123-user-authentication → develop
```

---

## 🏷️ Branch Naming Conventions

### Format

```
<type>-<JIRA-ID>-<description>
```

### Components

- **Type**: Category of work (see table below)
- **JIRA-ID**: Project code (2-10 uppercase letters) + number
  - Format: `[A-Z]{2,10}-[0-9]+`
  - Example: `PROJ-123`, `AUTH-456`, `BACKEND-789`
- **Description**: Lowercase, hyphen-separated
  - Pattern: `[a-z0-9-]+`
  - Example: `add-user-auth`, `fix-memory-leak`

### Allowed Types

| Type | Purpose | Base Branch |
|------|---------|-------------|
| `feat` / `feature` | New feature | `develop` |
| `fix` / `bugfix` | Bug fix | `develop` |
| `hotfix` | Production fix | `main` |
| `docs` | Documentation | `develop` |
| `style` | Code style/formatting | `develop` |
| `refactor` | Code refactoring | `develop` |
| `perf` | Performance improvement | `develop` |
| `test` | Add/update tests | `develop` |
| `build` | Build system changes | `develop` |
| `ci` | CI/CD changes | `develop` |
| `chore` | Maintenance tasks | `develop` |
| `revert` | Revert previous commit | `develop` |
| `techdebt` | Technical debt | `develop` |

### Valid Examples

```bash
# Features
feat-PROJ-123-add-user-authentication
feature-API-456-implement-pagination

# Bug Fixes
fix-BUG-789-resolve-memory-leak
bugfix-UI-101-fix-button-alignment

# Hotfixes
hotfix-SEC-202-patch-xss-vulnerability

# Support Branches
docs-DOC-303-update-api-documentation
test-TEST-404-add-integration-tests
refactor-TECH-505-modernize-auth-layer
```

### Invalid Examples (Will Be Rejected)

```bash
❌ my-feature-branch          # Missing JIRA ID
❌ PROJ-123-feature           # Type not specified
❌ feat_PROJ_123_description  # Underscores not allowed
❌ feat-proj-123-description  # JIRA must be uppercase
❌ feat-PROJ-description      # Missing ticket number
❌ feat-P-123-description     # Project code too short
```

---

## � Git Flow Base Branch Enforcement (NEW!)

**Critical Feature:** Prevents branches from being created with wrong base branches.

### The Problem

Without enforcement, developers can accidentally:
- Create feature branches from `main` (bypassing develop)
- Create hotfix branches from `develop` (missing production code)
- Create release branches from wrong base

### The Solution

The `post-checkout` hook now validates base branches **immediately** upon branch creation:

```bash
# ❌ BLOCKED - Feature from main
$ git checkout -b feat-PROJ-123-new-feature main
❌ CRITICAL: Branch created from wrong base!

Branch:         feat-PROJ-123-new-feature
Branch type:    feature
Created from:   main (❌ WRONG)
Required base:  develop (✓ CORRECT)

🔧 FIX: Recreate from correct base
  git checkout develop
  git checkout -b feat-PROJ-123-new-feature
  git branch -D feat-PROJ-123-new-feature

⛔ This branch will be REJECTED on push!
```

```bash
# ✅ ALLOWED - Feature from develop
$ git checkout -b feat-PROJ-123-new-feature develop
✓ SUCCESS: Git Flow: Branch created from correct base 'develop'
```

### Validation Rules

| Branch Type | Required Base | ❌ Wrong Base | ✅ Correct Base |
|------------|---------------|--------------|----------------|
| `feat-*`, `feature-*` | `develop` | `main` | `develop` |
| `fix-*`, `bugfix-*` | `develop` | `main` | `develop` |
| `hotfix-*` | `main` | `develop` | `main` |
| `release-*` | `develop` | `main` | `develop` |
| `chore-*`, `docs-*`, etc. | `develop` | `main` | `develop` |

### Benefits

- ✅ **Immediate Feedback** - Catch errors before any work is done
- ✅ **Prevents Waste** - No time spent on wrongly-based branches
- ✅ **Enforces Git Flow** - 100% compliance with branching model
- ✅ **Educational** - Teaches proper workflow to new team members
- ✅ **Clean History** - Maintains proper branch lineage

### Detailed Documentation

See [GIT_FLOW_BASE_BRANCH_ENFORCEMENT.md](GIT_FLOW_BASE_BRANCH_ENFORCEMENT.md) for:
- Detailed error messages
- Fix instructions for each scenario
- Testing examples
- FAQ

---

## �📜 Commit Message Format

### Required Format

```
<type>: <JIRA-ID> <description>

[optional body]

[optional footer]
```

### Components

- **Type**: One of `feat`, `fix`, `chore`, `break`, `tests`
- **JIRA-ID**: Same format as branch naming
- **Description**: Clear, concise description starting with capital letter

### Types

| Type | Purpose | Example |
|------|---------|---------|
| `feat` | New feature | `feat: PROJ-123 Add OAuth2 authentication` |
| `fix` | Bug fix | `fix: BUG-456 Resolve null pointer in login` |
| `chore` | Maintenance | `chore: DEP-789 Update dependencies` |
| `break` | Breaking change | `break: API-101 Remove deprecated endpoints` |
| `tests` | Test changes | `tests: TEST-202 Add E2E test suite` |

### Special Cases

- **Merge commits**: Must start with "Merge"
- **Revert commits**: Must start with "Revert"

### Auto-population

The `prepare-commit-msg` hook automatically extracts the JIRA ID from your branch name and pre-fills the commit message template.

### Examples

```bash
# Good ✅
feat: PROJ-123 Add user profile page
fix: BUG-456 Resolve database connection timeout
chore: MAINT-789 Update Node.js to v20
break: API-101 Remove v1 endpoints
tests: TEST-202 Add authentication tests

# Bad ❌
Add user profile page              # Missing type and JIRA ID
feat: Add profile                  # Missing JIRA ID
feat: PROJ-123                     # Missing description
PROJ-123: Add profile              # Wrong format
feature: PROJ-123 Add profile      # Wrong type (use 'feat')
```

---

## 📚 Curated History Policy

### Why Curated History?

- **Easier code review**: Fewer, meaningful commits
- **Cleaner git history**: Understand changes at a glance
- **Simpler reverts**: Revert entire features easily
- **Better git bisect**: Find bugs faster

### Rules

1. **Maximum Commits**: 5 per branch (configurable)
2. **Linear History**: No merge commits in feature branches
3. **No Foxtrot Merges**: Proper merge direction enforcement
4. **Squashed Commits**: Combine related work before merge

### Commit Count Limit

**Default**: 5 commits per branch  
**Configurable**: `git config hooks.maxCommits <number>`

The limit applies to commits **unique to your branch** vs. the base branch.

```bash
# Check your commit count
git rev-list --count develop..HEAD

# Adjust limit if needed
git config hooks.maxCommits 10
```

### Squashing Commits

#### Method 1: Interactive Rebase (Recommended)

```bash
# Rebase against base branch
git rebase -i develop

# In the editor, mark commits to squash:
pick abc1234 feat: PROJ-123 Add login form
squash def5678 feat: PROJ-123 Add validation
squash ghi9012 feat: PROJ-123 Fix styling
# Save and close
```

#### Method 2: Soft Reset

```bash
# Reset to base branch
git reset --soft develop

# Recommit everything
git commit -m "feat: PROJ-123 Complete authentication feature"
```

#### Method 3: Merge Squash (During PR)

```bash
# When merging PR, use squash merge
git checkout develop
git merge --squash feat-PROJ-123-auth
git commit -m "feat: PROJ-123 Complete authentication feature"
```

### Linear History

**Requirement**: Feature branches must have linear history (no merge commits).

**How to maintain**:
```bash
# Instead of merge, use rebase
git fetch origin
git rebase origin/develop

# Configure git to rebase by default
git config pull.rebase true
```

**If you have merge commits**:
```bash
# Rebase to remove merges
git rebase origin/develop

# Force push with safety
git push --force-with-lease origin your-branch
```

---

## 🔧 Custom Commands

Extend hooks with custom commands in `.githooks/commands.conf`.

### Configuration Format

```
HOOK:PRIORITY:MANDATORY:TIMEOUT:COMMAND:DESCRIPTION
```

### Fields

| Field | Description | Example |
|-------|-------------|---------|
| `HOOK` | Hook name | `pre-commit`, `pre-push` |
| `PRIORITY` | Execution order (lower = first) | `1`, `2`, `3` |
| `MANDATORY` | Block on failure | `true`, `false` |
| `TIMEOUT` | Max execution time (seconds) | `30`, `60`, `300` |
| `COMMAND` | Shell command to execute | `npm test` |
| `DESCRIPTION` | Human-readable name | `Run Tests` |

### Variables

- `{staged}` - Expands to list of staged files (pre-commit only)

### Examples

#### JavaScript/TypeScript Project

```ini
# Format checking
pre-commit:1:true:30:npx prettier --check {staged}:Prettier Format Check

# Linting
pre-commit:2:true:60:npx eslint {staged}:ESLint

# Type checking (optional)
pre-commit:3:false:120:npx tsc --noEmit --skipLibCheck:TypeScript Check

# Tests before push
pre-push:1:true:300:npm test:Run Test Suite

# Build verification (optional)
pre-push:2:false:600:npm run build:Build Project
```

#### Python Project

```ini
# Format checking
pre-commit:1:true:30:black --check {staged}:Black Format Check

# Linting
pre-commit:2:true:60:flake8 {staged}:Flake8

# Type checking
pre-commit:3:false:60:mypy {staged}:MyPy Type Check

# Tests
pre-push:1:true:300:pytest:Run Tests

# Coverage (optional)
pre-push:2:false:180:pytest --cov:Coverage Report
```

#### Go Project

```ini
# Format checking
pre-commit:1:true:30:gofmt -l {staged}:Go Format

# Vetting
pre-commit:2:true:60:go vet ./...:Go Vet

# Tests
pre-push:1:true:300:go test ./...:Run Tests

# Build
pre-push:2:false:180:go build ./...:Build Project
```

### Lint-staged Integration

If you have `.lintstagedrc.json` or lint-staged in `package.json`, it will be automatically detected and integrated.

### Auto-fix and Re-staging

Enable automatic re-staging of files after auto-fixes:

```bash
git config hooks.autoAddAfterFix true
```

When enabled, files modified by commands (e.g., prettier --write) are automatically re-staged.

### Parallel Execution

Enable parallel execution for commands with the same priority:

```bash
git config hooks.parallelExecution true
```

**Note**: Commands with the same priority run in parallel. Output is buffered for clarity.

---

## ⚙️ Configuration

### Git Configuration Options

```bash
# Maximum commits per branch (default: 5)
git config hooks.maxCommits 10

# Auto-stage files after fix (default: false)
git config hooks.autoAddAfterFix true

# Parallel command execution (default: false)
git config hooks.parallelExecution true

# Set base branch for current branch
git config branch.$(git branch --show-current).base develop
```

### View Current Configuration

```bash
# View all hooks configuration
git config --get-regexp hooks

# View specific setting
git config hooks.maxCommits
```

### Per-Branch Configuration

Set the base branch for proper commit counting:

```bash
# When creating a branch
git checkout -b feat-PROJ-123-feature develop
git config branch.feat-PROJ-123-feature.base develop
```

---

## 🚪 Bypass Mechanisms

### Global Bypass

Skip **all** hook validations (use with extreme caution):

#### Linux / macOS / Git Bash
```bash
BYPASS_HOOKS=1 git commit -m "Emergency fix"
BYPASS_HOOKS=1 git push
```

#### Windows CMD
```cmd
set BYPASS_HOOKS=1 && git commit -m "Emergency fix"
set BYPASS_HOOKS=1 && git push
```

#### Windows PowerShell
```powershell
$env:BYPASS_HOOKS=1; git commit -m "Emergency fix"
$env:BYPASS_HOOKS=1; git push
```

### Protected Branch Bypass

Allow commits to protected branches:

#### Linux / macOS / Git Bash
```bash
ALLOW_DIRECT_PROTECTED=1 git commit -m "Hotfix"
```

#### Windows CMD
```cmd
set ALLOW_DIRECT_PROTECTED=1 && git commit -m "Hotfix"
```

### When to Use Bypass

✅ **Acceptable**:
- Emergency production hotfixes
- Automated bot commits
- Repository maintenance (with approval)

❌ **Not Acceptable**:
- Avoiding code review
- Skipping tests
- "I'll fix it later"
- Bypassing standards repeatedly

---

## 🐛 Troubleshooting

### Hook Fails to Execute

**Symptoms**: Hook doesn't run or immediate exit

**Solutions**:
```bash
# 1. Check hooks path
git config core.hooksPath
# Should output: .githooks

# 2. Verify executable permissions
ls -la .githooks/
# Should show: -rwxr-xr-x

# 3. Make executable if needed
chmod +x .githooks/*

# 4. Reinstall hooks
./.githooks/install-hooks.sh
```

### Branch Naming Errors

**Error**: "Branch name does not follow Git Flow conventions"

**Solutions**:
```bash
# Check current branch
git branch --show-current

# Option 1: Create new branch properly (recommended)
git checkout develop
git checkout -b feat-PROJ-123-add-authentication
git cherry-pick <your-commits>  # Move your work
git branch -D <old-branch>  # Delete old incorrectly named branch

# Option 2: Rename existing (if no commits yet)
git branch -m <current-name> <new-valid-name>
# Example:
git branch -m feat-PROJ-123-add-authentication
```

### Commit Count Exceeded

**Error**: "Branch has X commits, exceeding limit of Y"

**Solutions**:
```bash
# Option 1: Interactive rebase
git rebase -i develop
# Mark commits as 'squash' or 'fixup'

# Option 2: Soft reset
git reset --soft develop
git commit -m "feat: PROJ-123 Combined changes"

# Option 3: Increase limit (if justified)
git config hooks.maxCommits 10
```

### Merge Commits in History

**Error**: "Branch contains merge commits"

**Solutions**:
```bash
# Rebase to remove merge commits
git rebase origin/develop

# Resolve conflicts if any
git add <resolved-files>
git rebase --continue

# Force push with safety
git push --force-with-lease origin your-branch
```

### Windows-Specific Issues

**Issue**: Hooks not executing on Windows

**Solutions**:
```cmd
# 1. Verify Git Bash is installed
where bash

# 2. Check line endings
git config core.autocrlf input

# 3. Reinstall hooks
.githooks\install-hooks.bat

# 4. Test in Git Bash
bash -c "./.githooks/pre-commit"
```

### Custom Commands Timeout

**Error**: "Command TIMEOUT after Xs"

**Solutions**:
```bash
# Increase timeout in commands.conf
# Change: pre-commit:1:true:30:npm test:Tests
# To:     pre-commit:1:true:300:npm test:Tests

# Or skip slow optional commands
# Change: pre-commit:3:true:120:...
# To:     pre-commit:3:false:120:...
```

### Viewing Logs

```bash
# View today's log
cat .git/hooks-logs/hook-$(date +%Y-%m-%d).log

# Tail logs in real-time
tail -f .git/hooks-logs/hook-$(date +%Y-%m-%d).log

# Search for errors
grep ERROR .git/hooks-logs/*.log

# View stack traces
grep -A 10 TRACE .git/hooks-logs/*.log
```

---

## 📚 Examples

### Example 1: Standard Feature Branch Workflow

```bash
# 1. Start from develop
git checkout develop
git pull origin develop

# 2. Create feature branch
git checkout -b feat-AUTH-123-add-oauth develop
git config branch.feat-AUTH-123-add-oauth.base develop

# 3. Make changes
echo "OAuth implementation" > oauth.js
git add oauth.js
# Hook: pre-commit runs (protected branch check, custom commands)

git commit -m "feat: AUTH-123 Implement OAuth2 flow"
# Hook: prepare-commit-msg auto-fills JIRA ID
# Hook: commit-msg validates format
# Hook: post-commit shows hints

# 4. More changes
echo "Tests" > oauth.test.js
git add oauth.test.js
git commit -m "feat: AUTH-123 Add OAuth tests"

# 5. Keep in sync with develop
git fetch origin
git rebase origin/develop
# Hook: post-rewrite reminds about force-push

# 6. Push to remote
git push origin feat-AUTH-123-add-oauth
# Hook: pre-push validates:
#   - Branch naming ✓
#   - Commit count (2/5) ✓
#   - Linear history ✓
#   - Base branch (develop) ✓

# 7. Create Pull Request
# Target: develop
# Reviewers: Team
```

### Example 2: Hotfix for Production

```bash
# 1. Start from main
git checkout main
git pull origin main

# 2. Create hotfix branch
git checkout -b hotfix-SEC-456-xss-patch main
git config branch.hotfix-SEC-456-xss-patch.base main

# 3. Fix the issue
echo "Sanitize input" > fix.js
git add fix.js
git commit -m "fix: SEC-456 Sanitize user input to prevent XSS"

# 4. Push hotfix
git push origin hotfix-SEC-456-xss-patch

# 5. Create PRs
# PR 1: hotfix-SEC-456-xss-patch → main
# PR 2: hotfix-SEC-456-xss-patch → develop

# 6. After merge to main, tag release
git checkout main
git pull origin main
git tag -a v1.2.3 -m "Hotfix: XSS vulnerability patch"
git push origin v1.2.3
```

### Example 3: Squashing Commits

```bash
# Scenario: You have 8 commits, limit is 5

# 1. View commits
git log --oneline develop..HEAD
# abc123 feat: PROJ-789 Fix typo
# def456 feat: PROJ-789 Update tests
# ghi789 feat: PROJ-789 Add validation
# jkl012 feat: PROJ-789 Refactor logic
# mno345 feat: PROJ-789 Fix bug
# pqr678 feat: PROJ-789 Add feature
# stu901 feat: PROJ-789 Initial implementation
# vwx234 feat: PROJ-789 Setup files

# 2. Interactive rebase
git rebase -i develop

# 3. In editor, squash related commits:
pick vwx234 feat: PROJ-789 Setup files
squash stu901 feat: PROJ-789 Initial implementation
pick pqr678 feat: PROJ-789 Add feature
squash mno345 feat: PROJ-789 Fix bug
squash jkl012 feat: PROJ-789 Refactor logic
pick ghi789 feat: PROJ-789 Add validation
pick def456 feat: PROJ-789 Update tests
squash abc123 feat: PROJ-789 Fix typo

# 4. Result: 4 commits (under limit)
# - Setup and implementation
# - Feature with fixes
# - Add validation
# - Update tests

# 5. Force push
git push --force-with-lease origin feat-PROJ-789-feature
```

### Example 4: Emergency Bypass

```bash
# Scenario: Production is down, need immediate fix

# 1. Make critical fix
git checkout main
echo "Critical fix" > fix.js
git add fix.js

# 2. Bypass all hooks
BYPASS_HOOKS=1 git commit -m "fix: EMERGENCY-001 Critical production fix"

# 3. Push with bypass
BYPASS_HOOKS=1 git push origin main

# 4. IMPORTANT: Follow up
# - Create proper feature branch
# - Add tests
# - Document the fix
# - Create PR for review
```

---

## 🏗️ Architecture

### Directory Structure

```
.githooks/
├── lib/
│   ├── common.sh              # Shared utilities
│   └── command-runner.sh      # Custom command framework
├── pre-commit                 # Protected branch + custom commands
├── prepare-commit-msg         # Auto-populate JIRA ID
├── commit-msg                 # Validate commit message
├── post-commit                # Smart hints
├── pre-push                   # Branch naming + history validation
├── post-checkout              # Git Flow base branch enforcement + warnings ⭐
├── post-rewrite               # Force-push reminders
├── applypatch-msg             # Patch message validation
├── install-hooks.sh           # Linux/macOS installer
├── install-hooks.bat          # Windows installer
├── uninstall-hooks.sh         # Uninstaller
├── commands.conf              # Custom commands config
└── README.md                  # This file
```

### Hook Execution Flow

```
┌─────────────────────────────────────────────────────────────┐
│                     Developer Action                         │
└─────────────────────┬───────────────────────────────────────┘
                      │
                      v
              ┌───────────────┐
              │  Git Command  │
              └───────┬───────┘
                      │
        ┌─────────────┼─────────────┐
        │             │             │
        v             v             v
   [Checkout]    [Commit]      [Push]
        │             │             │
        v             v             v
  post-checkout  pre-commit    pre-push
        │             │             │
        │      ┌──────┴──────┐      │
        │      │             │      │
        │      v             v      │
        │  prepare-  ────→ commit-  │
        │  commit-msg      msg      │
        │                  │        │
        │                  v        │
        │            post-commit    │
        │                           │
        v                           v
  [Protected    [Custom      [Branch
   Branch       Commands     Naming
   Warning]     Execution]   Validation]
                             │
                             v
                        [Curated
                         History
                         Check]
```

### Key Components

#### 1. **common.sh**
- Logging infrastructure
- Error reporting framework
- Branch detection utilities
- Git Flow validation
- Configuration management
- Cross-platform compatibility

#### 2. **command-runner.sh**
- Command parsing from config
- Priority-based execution
- Timeout handling
- Parallel execution
- Lint-staged integration
- Auto-fix support

#### 3. **Individual Hooks**
- Specialized validation logic
- Context-aware error messages
- Recovery command generation
- Bypass mechanism support

---

## 📞 Support

### Documentation

- **📖 [Quick Reference Card](QUICK_REFERENCE.md)** - One-page cheat sheet (print & keep handy!)
- **🔧 [Troubleshooting Guide](TROUBLESHOOTING.md)** - Debug issues, find logs, recover from mistakes
- **🔄 [Undo Commands Reference](UNDO_COMMANDS_SUMMARY.md)** - Comprehensive undo/cleanup guide
- **🧪 [Testing Guide](TESTING.md)** - Complete testing procedures and validation
- **🐛 [Bug Fixes History](BUGFIXES.md)** - Git Flow violation fixes and technical details

### Getting Help

1. **Check logs**: `.git/hooks-logs/hook-YYYY-MM-DD.log`
2. **Debug mode**: `bash -x .githooks/<hook-name>`
3. **Quick reference**: See [QUICK_REFERENCE.md](QUICK_REFERENCE.md)
4. **Troubleshooting**: See [TROUBLESHOOTING.md](TROUBLESHOOTING.md)
5. **Reinstall**: `./.githooks/install-hooks.sh`

### Common Issues

| Issue | Solution | Documentation |
|-------|----------|---------------|
| Hooks not running | Check `git config core.hooksPath` | [TROUBLESHOOTING.md](TROUBLESHOOTING.md#hook-not-running) |
| Permission denied | Run `chmod +x .githooks/*` | [TROUBLESHOOTING.md](TROUBLESHOOTING.md#hook-not-running) |
| Need to undo commit | `git reset --soft HEAD~1` | [QUICK_REFERENCE.md](QUICK_REFERENCE.md#undo-last-commit) |
| Need to undo rebase | `git reset --hard ORIG_HEAD` | [QUICK_REFERENCE.md](QUICK_REFERENCE.md#undo-rebase) |
| Windows issues | Use Git Bash, check line endings | [TROUBLESHOOTING.md](TROUBLESHOOTING.md#issue-1-command-not-found) |
| Bypass not working | Check environment variable syntax | [TROUBLESHOOTING.md](TROUBLESHOOTING.md#bypass-hooks-emergency-only) |
| Custom commands fail | Verify `commands.conf` syntax | [README.md](README.md#custom-commands) |

### Emergency Recovery

All error messages now include:
- ✅ **Fix commands** - How to resolve the issue
- ✅ **Undo commands** - How to reverse if fix goes wrong
- ✅ **Troubleshooting info** - Log file path and debug command
- ✅ **Bypass option** - Emergency override mechanism

Example error message:
```
❌ [commit-msg] Invalid Commit Message

  Suggestions:
    git commit --amend -m "feat: PROJ-123 correct message"

  🔄 Undo if needed:
    git reset --soft HEAD~1

  ⚙️  Troubleshooting:
    📋 Log: .git/hooks-logs/hook-2024-01-15.log
    🔍 Debug: bash -x .githooks/commit-msg
    🚫 Bypass: BYPASS_HOOKS=1 git commit
```

---

## 📄 License

MIT License - Feel free to use and modify for your organization.

---

## 🙏 Credits

Based on the [Git Flow](https://nvie.com/posts/a-successful-git-branching-model/) branching model by Vincent Driessen.

---

**Version**: 1.0.0  
**Last Updated**: 2025  
**Maintained by**: Enterprise Development Team
