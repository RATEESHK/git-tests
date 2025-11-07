# Undo Commands & Troubleshooting Enhancement Summary

## Overview

Enhanced all Git hooks with undo commands, cleanup instructions, and comprehensive troubleshooting guidance to help users recover from mistakes and debug issues.

---

## Changes Made

### 1. Enhanced Error Reporting (common.sh)

**File:** `.githooks/lib/common.sh`

**Added to `report_error()` function:**
- Log file path display
- Debug command suggestion
- Consistent troubleshooting section in all error messages

**Example output:**
```
⚙️  Troubleshooting:
  📋 Log: .git/hooks-logs/hook-2024-01-15.log
  🔍 Debug: bash -x .githooks/pre-commit
  🚫 Bypass: BYPASS_HOOKS=1 git commit
```

---

### 2. Pre-Commit Hook

**File:** `.githooks/pre-commit`

**Added undo commands for:**
- Stash operations
  ```bash
  git stash list              # View all stashes
  git stash show -p stash@{0} # Preview stash contents
  git stash drop stash@{0}    # Delete specific stash
  ```
- Branch deletion
  ```bash
  git branch -D <branch-name>  # Delete wrong branch
  ```

**Context:** Protects main/develop branches from direct commits

---

### 3. Post-Checkout Hook

**File:** `.githooks/post-checkout`

**Enhanced with cleaner branch fix approach:**
- Create new branch from correct base (recommended)
  ```bash
  git checkout develop
  git checkout -b feat-PROJ-123-new-branch
  git branch -D <old-branch>  # Delete incorrectly named branch
  ```
- Rename existing (if no commits yet)
  ```bash
  git branch -m <old-name> <new-name>
  ```

**Undo commands:**
- If you created new branch (you're on the new branch)
  ```bash
  git checkout <old-branch>   # Switch back first
  git branch -D <new-branch>  # Then delete new branch
  ```
- If you renamed
  ```bash
  git branch -m <new-name> <old-name>  # Rename back
  ```

**Context:** Warns about invalid branch names after checkout

---

### 4. Commit-Msg Hook

**File:** `.githooks/commit-msg`

**Added undo commands for:**
- Soft reset (keep changes)
  ```bash
  git reset --soft HEAD~1  # Undo commit, keep staged
  ```
- Mixed reset (unstage changes)
  ```bash
  git reset --mixed HEAD~1  # Undo commit, unstage
  ```
- Hard reset (discard everything)
  ```bash
  git reset --hard HEAD~1  # Undo commit, discard all
  ```
- Recovery via reflog
  ```bash
  git reflog  # Find and recover lost commits
  ```

**Context:** Validates commit message format

---

### 5. Pre-Push Hook

**File:** `.githooks/pre-push`

**Enhanced with cleaner branch fix approach:**
- Create new branch from correct base (recommended)
  ```bash
  git checkout develop
  git checkout -b feat-PROJ-123-new-branch
  git cherry-pick <commits>  # Move your work
  git branch -D <old-branch>  # Delete old branch
  ```
- Rename existing (if no commits yet)
  ```bash
  git branch -m <old-name> <new-name>
  ```

**Undo commands:**
- If you created new branch (you're on the new branch)
  ```bash
  git checkout develop        # Go back to base branch first
  git branch -D <new-branch>  # Then delete new branch
  # Note: Your original branch '<old-branch>' still exists
  ```
- If you renamed
  ```bash
  git branch -m <new-name> <old-name>  # Rename back
  ```

**Context:** Validates branch names before push

---

### 6. Applypatch-Msg Hook

**File:** `.githooks/applypatch-msg`

**Added undo commands for:**
- Abort patch application
  ```bash
  git am --abort  # Before patch applied
  ```
- Reset after patch
  ```bash
  git reset --hard HEAD~1  # After patch applied
  ```
- Reflog recovery
  ```bash
  git reflog  # Recover if needed
  ```

**Context:** Validates commit messages when applying patches

---

### 7. Post-Commit Hook

**File:** `.githooks/post-commit`

**Added undo commands for:**
- Lockfile changes
  ```bash
  git reset --soft HEAD~1          # Undo commit
  git restore --staged <lockfile>  # Unstage
  git restore <lockfile>           # Revert file
  ```
- Infrastructure as Code changes
  ```bash
  git reset --soft HEAD~1        # Undo commit
  git restore --staged <iac-files>  # Unstage
  git restore <iac-files>        # Revert files
  ```
- CI/CD configuration changes
  ```bash
  git reset --soft HEAD~1           # Undo commit
  git restore --staged <cicd-files> # Unstage
  git restore <cicd-files>          # Revert files
  ```

**Context:** Provides hints about critical file changes

---

### 8. Post-Rewrite Hook

**File:** `.githooks/post-rewrite`

**Added undo commands for:**
- Rebase operations
  ```bash
  git reflog                    # Find pre-rebase state
  git reset --hard HEAD@{N}     # Go back to commit N
  git reset --hard ORIG_HEAD    # Quick undo
  ```
- Commit amend operations
  ```bash
  git reset --soft HEAD@{1}  # Undo amend, keep changes
  git reset --hard HEAD@{1}  # Undo amend, discard changes
  ```

**Context:** Runs after rebase or commit --amend

---

## New Documentation

### TROUBLESHOOTING.md

**File:** `.githooks/TROUBLESHOOTING.md`

**Contents:**
1. **Quick Troubleshooting** - Verify hook setup, permissions, Git config
2. **Hook Logs and Debug Mode** - Find logs, enable debug output
3. **Common Issues** - Solutions for 6 common problems
4. **Undo Commands Reference** - Comprehensive undo guide
5. **Emergency Recovery** - Recover lost commits, branches, stashes
6. **Bypass Hooks** - Emergency bypass procedures
7. **Quick Reference Card** - One-page command cheat sheet

**Key Sections:**

#### Debug Mode
```bash
# Debug specific hook
bash -x .githooks/pre-commit

# Debug Git operations
GIT_TRACE=1 git commit -m "test"
```

#### Log Files
```bash
# View today's log
cat .git/hooks-logs/hook-$(date +%Y-%m-%d).log

# Search for errors
grep "ERROR" .git/hooks-logs/hook-*.log
```

#### Emergency Recovery
- Recover lost commits via reflog
- Recover deleted branches
- Recover lost stashes
- Complete reset (nuclear option)

---

## Testing Checklist

### ✅ Completed
- [x] Enhanced report_error() function
- [x] Added undo commands to all 8 hooks
- [x] Created comprehensive troubleshooting guide
- [x] Verified Git Flow compliance

### ⚠️ Recommended Testing

Test each hook's undo commands:

1. **Pre-commit**
   ```bash
   # Try to commit to main
   git checkout main
   git commit -m "test"
   # Follow undo commands for stash
   ```

2. **Post-checkout**
   ```bash
   # Create invalid branch
   git checkout -b invalid-branch-name
   # Follow undo commands to rename
   ```

3. **Commit-msg**
   ```bash
   # Commit with invalid message
   git commit -m "invalid message"
   # Follow undo commands to reset
   ```

4. **Pre-push**
   ```bash
   # Try to push invalid branch
   git push origin invalid-branch
   # Follow undo commands to rename
   ```

5. **Post-rewrite**
   ```bash
   # Amend a commit
   git commit --amend
   # Follow undo commands to revert
   ```

---

## Benefits

### User Experience
- ✅ **Clear recovery path** - Users know how to undo mistakes
- ✅ **Reduced anxiety** - Safety net for experimentation
- ✅ **Faster debugging** - Log files and debug mode clearly documented
- ✅ **Self-service** - Users can troubleshoot without admin help

### Operational
- ✅ **Fewer support tickets** - Comprehensive troubleshooting guide
- ✅ **Better error reports** - Users know what info to provide
- ✅ **Consistent formatting** - All hooks follow same pattern
- ✅ **Git Flow compliance** - Undo commands respect branching model

---

## Message Length Analysis

### Before Enhancement
- Average: 15-20 lines per error message
- No undo commands
- No troubleshooting guidance

### After Enhancement
- Average: 20-30 lines per error message (33% increase)
- **Includes:** Fix commands + Undo commands + Troubleshooting info
- **Still concise:** Far below original 100+ line messages
- **Trade-off:** Slightly longer but much more useful

---

## Example: Complete Error Message

```
❌ [commit-msg] Invalid Commit Message

  Message must follow: <type>: <JIRA-ID> <description>
  Your message: "added new feature"

Suggestions:
  Valid types: feat, fix, docs, style, refactor, test, chore, hotfix
  
  Examples:
    feat: PROJ-123 add user authentication
    fix: PROJ-123 resolve memory leak in cache
    docs: PROJ-123 update API documentation

  Fix the message:
    git commit --amend -m "feat: PROJ-123 add user authentication"

🔄 Undo commit if needed:
  git reset --soft HEAD~1    # Keep changes, undo commit
  git reset --mixed HEAD~1   # Unstage and undo commit
  git reset --hard HEAD~1    # Discard everything (CAREFUL!)
  git reflog                 # Find and recover lost commits

⚙️  Troubleshooting:
  📋 Log: .git/hooks-logs/hook-2024-01-15.log
  🔍 Debug: bash -x .githooks/commit-msg
  🚫 Bypass: BYPASS_HOOKS=1 git commit
```

---

## Documentation Files

1. **TROUBLESHOOTING.md** - User-facing troubleshooting guide
2. **UNDO_COMMANDS_SUMMARY.md** - This file (developer reference)
3. **BUGFIXES.md** - Previous Git Flow bug fix documentation
4. **GIT_FLOW_FIXES_SUMMARY.md** - Previous bug fix summary

---

## Maintenance Notes

### Adding New Hooks
When adding new hooks, ensure:
1. Error messages include undo commands
2. Use `report_error()` for consistent formatting
3. Document in TROUBLESHOOTING.md
4. Test undo commands work correctly

### Updating Undo Commands
- Keep commands concise (1-2 lines max)
- Explain dangerous operations (--force, --hard)
- Use examples with placeholders: `<branch-name>`
- Include safety warnings: ⚠️ CAREFUL!

---

*Enhancement completed: 2024*
*All hooks now include undo commands and troubleshooting guidance*
