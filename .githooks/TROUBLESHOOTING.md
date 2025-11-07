# Git Hooks Troubleshooting Guide

This guide helps you troubleshoot issues with Git hooks, understand error messages, and recover from mistakes.

## Table of Contents

1. [Quick Troubleshooting](#quick-troubleshooting)
2. [Hook Logs and Debug Mode](#hook-logs-and-debug-mode)
3. [Common Issues](#common-issues)
4. [Undo Commands Reference](#undo-commands-reference)
5. [Emergency Recovery](#emergency-recovery)

---

## Quick Troubleshooting

### Hook Not Running?

**Check 1: Executable permissions**
```bash
# Windows (Git Bash)
chmod +x .githooks/*

# Verify
ls -la .githooks/
```

**Check 2: Git config**
```bash
# Verify hooks path
git config core.hooksPath

# Should show: .githooks
# If not, run:
git config core.hooksPath .githooks
```

**Check 3: Bash version**
```bash
bash --version
# Requires: GNU bash, version 4.0 or higher
```

---

## Hook Logs and Debug Mode

### Find Log Files

All hook executions are logged:
```bash
# Log location
.git/hooks-logs/hook-YYYY-MM-DD.log

# View today's log
cat .git/hooks-logs/hook-$(date +%Y-%m-%d).log

# View last 50 lines
tail -50 .git/hooks-logs/hook-$(date +%Y-%m-%d).log

# Search for errors
grep "ERROR" .git/hooks-logs/hook-*.log
```

### Enable Debug Mode

Run any hook in debug mode to see detailed execution:

```bash
# Debug a specific hook
bash -x .githooks/pre-commit

# Debug all Git operations
GIT_TRACE=1 git commit -m "test"

# Debug hook environment
BASH_XTRACEFD=2 bash -x .githooks/pre-commit
```

### Error Message Components

Every error message shows:
```
❌ [Hook Name] Error: Problem Description

  Details about what went wrong

Suggestions:
  Commands to fix the issue

🔄 Undo if needed:
  Commands to reverse the fix

⚙️  Troubleshooting:
  📋 Log: .git/hooks-logs/hook-YYYY-MM-DD.log
  🔍 Debug: bash -x .githooks/hook-name
  🚫 Bypass: BYPASS_HOOKS=1 git commit
```

---

## Common Issues

### Issue 1: "Command not found"

**Symptom:**
```
bash: line 42: command: not found
```

**Cause:** Required Git command or tool not in PATH

**Solution:**
```bash
# Check Git installation
which git

# Check required tools
which jq bash grep sed awk

# Windows: Ensure Git Bash is used
# Not: cmd.exe or PowerShell
```

---

### Issue 2: Hook Fails on Valid Branch

**Symptom:**
```
Branch 'feat-PROJ-123-add-auth' is valid but hook rejects it
```

**Cause:** Cached branch info or stale configuration

**Solution:**
```bash
# Option 1: Create new branch properly (recommended)
git checkout develop
git checkout -b feat-PROJ-123-add-auth
git branch -D <old-branch>  # Delete incorrectly named branch

# Option 2: Clear branch base config (if branch is correct)
git config --unset branch.<branch-name>.base

# Re-checkout branch
git checkout develop
git checkout feat-PROJ-123-add-auth

# Verify branch config (optional)
git config --get branch.feat-PROJ-123-add-auth.base
```

---

### Issue 3: Commit Message Validation Fails

**Symptom:**
```
Commit message "feat: add feature" rejected
```

**Cause:** Missing JIRA ID or wrong format

**Solution:**
```bash
# Extract JIRA ID from branch
git branch --show-current
# Example: feat-PROJ-123-add-auth

# Correct format
git commit -m "feat: PROJ-123 add authentication"

# Types: feat, fix, docs, style, refactor, test, chore, hotfix
```

---

### Issue 4: Protected Branch Commit

**Symptom:**
```
Cannot commit directly to 'main' or 'develop'
```

**Cause:** You're on a protected branch

**Solution:**
```bash
# Option 1: Create feature branch
git checkout -b feat-PROJ-123-your-feature
git commit -m "feat: PROJ-123 your changes"

# Option 2: Move commit to new branch
git branch feat-PROJ-123-temp
git reset --hard HEAD~1
git checkout feat-PROJ-123-temp
```

---

### Issue 5: Force-Push Warnings

**Symptom:**
```
Force-push required after rebase
```

**Cause:** Rebase rewrites history

**Solution:**
```bash
# Safe force-push (recommended)
git push --force-with-lease origin <branch>

# Only use if you're sure
git push --force origin <branch>

# Undo if pushed wrong branch
git reflog
git reset --hard HEAD@{N}
git push --force-with-lease origin <branch>
```

---

### Issue 6: Stash Operations Confusion

**Symptom:**
```
Stash created but can't find changes
```

**Cause:** Multiple stashes or wrong stash applied

**Solution:**
```bash
# List all stashes
git stash list

# Show stash contents
git stash show -p stash@{0}

# Apply specific stash
git stash apply stash@{0}

# Drop stash after applying
git stash drop stash@{0}

# Clear all stashes (careful!)
git stash clear
```

---

## Undo Commands Reference

### Undo Last Commit

```bash
# Keep changes, undo commit
git reset --soft HEAD~1

# Keep changes, unstage everything
git reset --mixed HEAD~1

# Discard everything (DANGEROUS)
git reset --hard HEAD~1

# Undo multiple commits
git reset --soft HEAD~3
```

### Undo Branch Rename

```bash
# Option 1: If you created new branch (recommended approach)
git checkout <old-branch>   # Switch back first
git branch -D <new-branch>  # Then delete new branch

# Option 2: If you used git branch -m (rename)
git branch -m <new-name> <old-name>  # Rename back
```

### Undo Rebase

```bash
# Find pre-rebase commit
git reflog

# Reset to before rebase
git reset --hard HEAD@{5}  # Replace 5 with correct number

# Quick undo (if available)
git reset --hard ORIG_HEAD
```

### Undo Commit Amend

```bash
# Undo amend, keep changes
git reset --soft HEAD@{1}

# Undo amend, discard changes
git reset --hard HEAD@{1}
```

### Undo Stash

```bash
# If stash was wrong
git stash drop stash@{0}

# If stash applied incorrectly
git reset --hard HEAD
git clean -fd  # Remove untracked files
```

### Undo Push

```bash
# If you pushed wrong branch
git push origin --delete <wrong-branch>

# If you force-pushed and broke things
git reflog
git reset --hard <good-commit>
git push --force-with-lease origin <branch>
```

### Undo Cherry-Pick

```bash
# Undo last cherry-pick
git reset --hard HEAD~1

# Or if you need the changes
git reset --soft HEAD~1
```

### Undo Patch Application

```bash
# Before patch applied
git am --abort

# After patch applied
git reset --hard HEAD~1
```

---

## Emergency Recovery

### Recover Lost Commits

```bash
# Find lost commits
git reflog

# Restore lost commit
git cherry-pick <commit-hash>

# Or reset to lost commit
git reset --hard <commit-hash>
```

### Recover Deleted Branch

```bash
# Find branch in reflog
git reflog show --all

# Recreate branch
git branch <branch-name> <commit-hash>
```

### Recover Lost Stash

```bash
# Find stash in reflog
git fsck --unreachable | grep commit

# Create branch from stash commit
git branch recover-stash <stash-commit-hash>
```

### Complete Reset (Nuclear Option)

**WARNING: This discards ALL local changes**

```bash
# Save current state first
git branch backup-$(date +%Y%m%d)

# Reset to remote
git fetch origin
git reset --hard origin/$(git branch --show-current)
git clean -fdx  # Removes all untracked files!
```

---

## Bypass Hooks (Emergency Only)

### Bypass Single Commit

```bash
# Skip all hooks for this commit
BYPASS_HOOKS=1 git commit -m "emergency fix"

# Or use --no-verify
git commit --no-verify -m "emergency fix"
```

### Bypass Push

```bash
git push --no-verify origin <branch>
```

### Disable Hooks Temporarily

```bash
# Disable hooks
git config core.hooksPath /dev/null

# Re-enable hooks
git config core.hooksPath .githooks
```

---

## Getting Help

### Check Hook Version

```bash
# Run any hook directly
.githooks/pre-commit

# Check for version info
grep -r "Version:" .githooks/
```

### Report Issues

When reporting issues, include:

1. **Error message** (full output)
2. **Log file** (`.git/hooks-logs/hook-YYYY-MM-DD.log`)
3. **Debug output** (`bash -x .githooks/<hook-name>`)
4. **Git version** (`git --version`)
5. **Bash version** (`bash --version`)
6. **Current branch** (`git branch --show-current`)
7. **Recent commands** (`history | tail -20`)

### Additional Resources

- [Git Flow Model](https://nvie.com/posts/a-successful-git-branching-model/)
- [Git Hooks Documentation](https://git-scm.com/docs/githooks)
- [Git Reflog Guide](https://git-scm.com/docs/git-reflog)

---

## Quick Reference Card

| Scenario | Command |
|----------|---------|
| **View logs** | `cat .git/hooks-logs/hook-$(date +%Y-%m-%d).log` |
| **Debug hook** | `bash -x .githooks/<hook-name>` |
| **Undo commit** | `git reset --soft HEAD~1` |
| **Undo rebase** | `git reset --hard ORIG_HEAD` |
| **Undo amend** | `git reset --soft HEAD@{1}` |
| **Find lost commit** | `git reflog` |
| **Bypass hooks** | `BYPASS_HOOKS=1 git commit` |
| **Undo branch creation** | `git branch -D <new-branch>` |
| **Safe force-push** | `git push --force-with-lease origin <branch>` |
| **Undo branch rename** | `git branch -m <new-name> <old-name>` |
| **Drop stash** | `git stash drop stash@{0}` |

---

*Last updated: 2024*
