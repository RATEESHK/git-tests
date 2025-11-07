# Git Hooks Quick Reference Card

## 🚨 When Things Go Wrong

### Find Error Logs
```bash
cat .git/hooks-logs/hook-$(date +%Y-%m-%d).log
```

### Debug a Hook
```bash
bash -x .githooks/<hook-name>
```

### Bypass Hooks (Emergency)
```bash
BYPASS_HOOKS=1 git commit -m "emergency fix"
git commit --no-verify -m "emergency fix"
```

---

## 🔄 Common Undo Commands

### Undo Last Commit
```bash
git reset --soft HEAD~1    # Keep changes, undo commit
git reset --mixed HEAD~1   # Unstage and undo commit
git reset --hard HEAD~1    # Discard everything ⚠️
```

### Undo Branch Rename
```bash
# If you created new branch (recommended)
git checkout <old-branch>   # Switch back first
git branch -D <new-branch>  # Then delete new branch

# If you renamed with git branch -m
git branch -m <new-name> <old-name>
```

### Undo Rebase
```bash
git reflog                    # Find pre-rebase commit
git reset --hard HEAD@{N}     # Go back to commit N
git reset --hard ORIG_HEAD    # Quick undo
```

### Undo Commit Amend
```bash
git reset --soft HEAD@{1}   # Keep changes
git reset --hard HEAD@{1}   # Discard changes ⚠️
```

### Undo Stash
```bash
git stash list                # View all stashes
git stash show -p stash@{0}   # Preview contents
git stash drop stash@{0}      # Delete stash
```

### Undo Push
```bash
git push origin --delete <branch>     # Delete remote branch
git reset --hard <good-commit>        # Reset local
git push --force-with-lease origin <branch>  # Re-push
```

---

## 🛠️ Common Fixes

### Fix Commit Message
```bash
git commit --amend -m "feat: PROJ-123 correct message"
```

### Fix Branch Name
```bash
# Option 1: Create new branch (recommended, cleaner)
git checkout develop
git checkout -b feat-PROJ-123-correct-name
git branch -D <old-branch>  # Delete old branch

# Option 2: Rename existing (if no commits/pushes yet)
git branch -m feat-PROJ-123-correct-name
```

### Move Commit to New Branch
```bash
git branch feat-PROJ-123-temp       # Create branch
git reset --hard HEAD~1             # Undo commit on current
git checkout feat-PROJ-123-temp     # Switch to new branch
```

---

## 📋 Troubleshooting Checklist

- [ ] Check hook is executable: `ls -la .githooks/`
- [ ] Verify hooks path: `git config core.hooksPath` (should show `.githooks`)
- [ ] Check Bash version: `bash --version` (need 4.0+)
- [ ] View error log: `.git/hooks-logs/hook-$(date +%Y-%m-%d).log`
- [ ] Run debug mode: `bash -x .githooks/<hook-name>`

---

## 🎯 Git Flow Quick Guide

### Branch Naming
```
main              # Production releases only
develop           # Integration branch
feat-XXX-###-desc # Features from develop
fix-XXX-###-desc  # Bug fixes from develop
hotfix-XXX-###-desc # Critical fixes from main
release-#.#.#     # Release preparation from develop
```

### Commit Message Format
```
<type>: <JIRA-ID> <description>

Types: feat, fix, docs, style, refactor, test, chore, hotfix
Example: feat: PROJ-123 add user authentication
```

---

## 💡 Pro Tips

### Use Safe Force-Push
```bash
# Safer than --force (checks remote hasn't changed)
git push --force-with-lease origin <branch>
```

### View Reflog
```bash
# Find lost commits, branches, etc.
git reflog

# Restore lost commit
git cherry-pick <commit-hash>
```

### Named Stashes
```bash
# Save with description
git stash push -m "WIP: feature in progress"

# List all stashes with messages
git stash list
```

---

## 📖 Full Documentation

- **Troubleshooting:** `.githooks/TROUBLESHOOTING.md`
- **Undo Commands:** `.githooks/UNDO_COMMANDS_SUMMARY.md`
- **Bug Fixes:** `.githooks/BUGFIXES.md`

---

*Print this card and keep it handy!*
