# Git Hooks Testing Guide

This document provides comprehensive testing procedures to validate all hook functionality.

## Prerequisites

Before testing, ensure hooks are installed:

```bash
# Install hooks
./.githooks/install-hooks.sh   # Linux/macOS/Git Bash
./.githooks/install-hooks.bat  # Windows

# Verify installation
git config core.hooksPath       # Should output: .githooks
```

---

## Test Suite

### Test 1: Branch Naming Validation

#### Test 1.1: Valid Branch Names (Should Succeed)

```bash
# Test feature branch
git checkout -b feat-TEST-123-valid-feature develop
# Expected: ✓ Branch created successfully

# Test bugfix branch
git checkout -b fix-BUG-456-memory-leak develop
# Expected: ✓ Branch created successfully

# Test hotfix branch
git checkout main
git checkout -b hotfix-SEC-789-security-patch main
# Expected: ✓ Branch created successfully

# Cleanup
git checkout develop
git branch -D feat-TEST-123-valid-feature fix-BUG-456-memory-leak hotfix-SEC-789-security-patch
```

#### Test 1.2: Invalid Branch Names (Should Fail on Push)

```bash
# Test invalid branch (no JIRA ID)
git checkout -b my-feature-branch develop
echo "test" > test.txt
git add test.txt
git commit -m "feat: TEST-123 Test commit"
git push origin my-feature-branch
# Expected: ✗ Branch naming violation

# Cleanup
git checkout develop
git branch -D my-feature-branch
```

### Test 2: Commit Message Validation

#### Test 2.1: Valid Commit Messages (Should Succeed)

```bash
# Create test branch
git checkout -b feat-TEST-123-commit-test develop

# Valid commit
git commit --allow-empty -m "feat: TEST-123 Add authentication"
# Expected: ✓ Commit successful

# Valid fix commit
git commit --allow-empty -m "fix: TEST-123 Resolve null pointer"
# Expected: ✓ Commit successful

# Cleanup
git checkout develop
git branch -D feat-TEST-123-commit-test
```

#### Test 2.2: Invalid Commit Messages (Should Fail)

```bash
# Create test branch
git checkout -b feat-TEST-456-invalid-msg develop

# Missing JIRA ID
git commit --allow-empty -m "Add feature"
# Expected: ✗ Invalid commit message format

# Wrong format
git commit --allow-empty -m "Added feature for TEST-456"
# Expected: ✗ Invalid commit message format

# Invalid type
git commit --allow-empty -m "feature: TEST-456 Add feature"
# Expected: ✗ Invalid commit message format

# Cleanup
git checkout develop
git branch -D feat-TEST-456-invalid-msg
```

### Test 3: Auto-population of JIRA ID

```bash
# Create branch with JIRA ID
git checkout -b feat-AUTO-789-test-autopop develop

# Start commit (JIRA ID should be auto-filled)
git commit --allow-empty
# Expected: Commit message pre-filled with "feat: AUTO-789 "

# Complete the message and save
# Enter: "feat: AUTO-789 Test auto-population"

# Verify
git log -1 --pretty=%B
# Expected: "feat: AUTO-789 Test auto-population"

# Cleanup
git checkout develop
git branch -D feat-AUTO-789-test-autopop
```

### Test 4: Protected Branch Commits

#### Test 4.1: Block Direct Commits (Should Fail)

```bash
# Try to commit to main
git checkout main
git commit --allow-empty -m "feat: TEST-123 Direct commit"
# Expected: ✗ Protected branch commit blocked

# Try to commit to develop
git checkout develop
git commit --allow-empty -m "feat: TEST-456 Direct commit"
# Expected: ✗ Protected branch commit blocked
```

#### Test 4.2: Bypass Protected Branch (Should Succeed)

```bash
# Commit with bypass
git checkout main
ALLOW_DIRECT_PROTECTED=1 git commit --allow-empty -m "feat: TEST-123 Emergency fix"
# Expected: ⚠ Warning but commit succeeds

# Reset
git reset --hard HEAD~1
```

### Test 5: Commit Count Validation

```bash
# Create test branch
git checkout -b feat-COUNT-123-test-limit develop
git config branch.feat-COUNT-123-test-limit.base develop

# Make 6 commits (exceeds default limit of 5)
for i in {1..6}; do
  git commit --allow-empty -m "feat: COUNT-123 Commit $i"
done

# Try to push
git push origin feat-COUNT-123-test-limit
# Expected: ✗ Commit count exceeded (6/5)

# Fix by squashing
git rebase -i develop
# Squash to 3 commits

# Try push again
git push origin feat-COUNT-123-test-limit
# Expected: ✓ Push successful (3/5)

# Cleanup
git checkout develop
git push origin --delete feat-COUNT-123-test-limit
git branch -D feat-COUNT-123-test-limit
```

### Test 6: Linear History Enforcement

```bash
# Create test branch
git checkout -b feat-LINEAR-456-test-history develop
git config branch.feat-LINEAR-456-test-history.base develop

# Make a commit
git commit --allow-empty -m "feat: LINEAR-456 First commit"

# Create a merge commit (violates linear history)
git checkout develop
git commit --allow-empty -m "feat: OTHER-789 Other work"
git checkout feat-LINEAR-456-test-history
git merge develop --no-ff

# Try to push
git push origin feat-LINEAR-456-test-history
# Expected: ✗ Non-linear history detected

# Fix with rebase
git rebase develop

# Try push again
git push origin feat-LINEAR-456-test-history
# Expected: ✓ Push successful

# Cleanup
git checkout develop
git push origin --delete feat-LINEAR-456-test-history
git branch -D feat-LINEAR-456-test-history
git reset --hard HEAD~1
```

### Test 7: Branch Base Validation

```bash
# Create feature from wrong base (main instead of develop)
git checkout main
git checkout -b feat-BASE-789-wrong-base main
git config branch.feat-BASE-789-wrong-base.base main

git commit --allow-empty -m "feat: BASE-789 Test commit"

# Try to push
git push origin feat-BASE-789-wrong-base
# Expected: ✗ Invalid branch base (main, expected: develop)

# Cleanup
git checkout develop
git branch -D feat-BASE-789-wrong-base
```

### Test 8: Custom Commands

#### Setup Test Commands

Edit `.githooks/commands.conf`:

```ini
pre-commit:1:true:10:echo "Running test command":Test Command
pre-commit:2:false:5:sleep 2 && echo "Optional check":Optional Check
pre-push:1:true:10:echo "Pre-push validation":Pre-push Check
```

#### Test Command Execution

```bash
# Create test branch
git checkout -b feat-CMD-101-test-commands develop

# Test pre-commit commands
echo "test" > test.txt
git add test.txt
git commit -m "feat: CMD-101 Test commands"
# Expected: 
#   ⋯ Test Command
#   ✓ Test Command (0s)
#   ⋯ Optional Check
#   ✓ Optional Check (2s)

# Test pre-push commands
git push origin feat-CMD-101-test-commands
# Expected:
#   ✓ Pre-push Check (0s)

# Cleanup
git checkout develop
git push origin --delete feat-CMD-101-test-commands
git branch -D feat-CMD-101-test-commands
```

### Test 9: Command Timeout

Edit `.githooks/commands.conf`:

```ini
pre-commit:1:true:5:sleep 10:Timeout Test
```

```bash
# Create test branch
git checkout -b feat-TIME-202-test-timeout develop

# Test timeout
git commit --allow-empty -m "feat: TIME-202 Test timeout"
# Expected: ✗ Timeout Test (TIMEOUT after 5s)

# Cleanup
git checkout develop
git branch -D feat-TIME-202-test-timeout
```

### Test 10: Bypass Hooks

```bash
# Create test branch with invalid name
git checkout -b invalid-branch-name develop

# Try normal commit
git commit --allow-empty -m "Invalid message"
# Expected: ✗ Invalid commit message format

# Bypass hooks
BYPASS_HOOKS=1 git commit --allow-empty -m "Invalid message"
# Expected: ✓ Commit successful (bypassed)

# Bypass push
BYPASS_HOOKS=1 git push origin invalid-branch-name
# Expected: ✓ Push successful (bypassed)

# Cleanup
git checkout develop
git push origin --delete invalid-branch-name
git branch -D invalid-branch-name
```

### Test 11: Smart Hints - Lockfile Detection

```bash
# Create test branch
git checkout -b feat-LOCK-303-test-hints develop

# Modify package.json (simulates lockfile change)
echo "{}" > package-lock.json
git add package-lock.json
git commit -m "feat: LOCK-303 Update dependencies"
# Expected: Post-commit hint about lockfile changes

# Cleanup
git checkout develop
git branch -D feat-LOCK-303-test-hints
git reset --hard HEAD
```

### Test 12: Post-Rewrite Hook (Rebase Reminder)

```bash
# Create test branch
git checkout -b feat-REBASE-404-test-rewrite develop

# Make commits
git commit --allow-empty -m "feat: REBASE-404 First commit"
git commit --allow-empty -m "feat: REBASE-404 Second commit"

# Push to remote
git push origin feat-REBASE-404-test-rewrite

# Rebase
git rebase -i HEAD~2
# Squash commits

# Expected: Post-rewrite reminder to force-push
# Reminder should show: git push --force-with-lease origin feat-REBASE-404-test-rewrite

# Cleanup
git checkout develop
git push origin --delete feat-REBASE-404-test-rewrite
git branch -D feat-REBASE-404-test-rewrite
```

### Test 13: Protected Branch Warning (Post-Checkout)

```bash
# Checkout protected branch
git checkout main
# Expected: 
#   ========================================
#   Protected Branch: main
#   ========================================
#   ⚠ WARNING: You are now on a protected branch!
#   [... helpful reminders ...]

# Checkout develop
git checkout develop
# Expected: Similar warning

# Checkout feature branch (no warning)
git checkout -b feat-TEST-505-no-warning develop
# Expected: No protected branch warning

# Cleanup
git checkout develop
git branch -D feat-TEST-505-no-warning
```

### Test 14: Parallel Command Execution

Enable parallel execution:

```bash
git config hooks.parallelExecution true
```

Edit `.githooks/commands.conf`:

```ini
pre-commit:1:true:10:sleep 2 && echo "Command A":Command A
pre-commit:1:true:10:sleep 2 && echo "Command B":Command B
pre-commit:1:true:10:sleep 2 && echo "Command C":Command C
```

Test:

```bash
git checkout -b feat-PAR-606-parallel develop
time git commit --allow-empty -m "feat: PAR-606 Test parallel"
# Expected: Total time ~2s (not 6s), commands run in parallel

# Disable parallel execution
git config hooks.parallelExecution false

# Cleanup
git checkout develop
git branch -D feat-PAR-606-parallel
```

### Test 15: Auto-Add After Fix

Enable auto-add:

```bash
git config hooks.autoAddAfterFix true
```

Edit `.githooks/commands.conf` (if using prettier):

```ini
pre-commit:1:true:30:npx prettier --write {staged}:Auto-fix Format
```

Test:

```bash
git checkout -b feat-FIX-707-auto-add develop
echo "const x=1;" > test.js
git add test.js
git commit -m "feat: FIX-707 Test auto-add"
# Expected: File formatted and re-staged automatically

# Cleanup
git checkout develop
git branch -D feat-FIX-707-auto-add
git config hooks.autoAddAfterFix false
```

---

## Verification Checklist

After running all tests, verify:

- [ ] Valid branch names are accepted
- [ ] Invalid branch names are rejected with helpful messages
- [ ] Valid commit messages are accepted
- [ ] Invalid commit messages are rejected with examples
- [ ] JIRA IDs are auto-populated from branch name
- [ ] Direct commits to protected branches are blocked
- [ ] Commit count validation works correctly
- [ ] Linear history is enforced
- [ ] Branch base validation works (Git Flow)
- [ ] Custom commands execute successfully
- [ ] Command timeouts are enforced
- [ ] Bypass mechanisms work (BYPASS_HOOKS, ALLOW_DIRECT_PROTECTED)
- [ ] Smart hints appear for lockfile/IaC/CI changes
- [ ] Post-rewrite hook shows force-push reminder
- [ ] Protected branch warnings appear on checkout
- [ ] Parallel execution works when enabled
- [ ] Auto-add after fix works when enabled
- [ ] Logs are created in .git/hooks-logs/
- [ ] Error messages are clear and actionable
- [ ] Recovery commands are accurate and work

---

## Log Inspection

Check logs for all test executions:

```bash
# View today's log
cat .git/hooks-logs/hook-$(date +%Y-%m-%d).log

# Search for errors
grep ERROR .git/hooks-logs/*.log

# Search for warnings
grep WARNING .git/hooks-logs/*.log

# View stack traces
grep -A 10 TRACE .git/hooks-logs/*.log
```

---

## Performance Testing

Test hook performance with realistic scenarios:

```bash
# Time pre-commit hook
time git commit --allow-empty -m "feat: PERF-808 Test"

# Time pre-push hook
time git push origin feat-PERF-808-test

# Measure with custom commands
# (Add actual linting/testing commands to commands.conf)
```

---

## Cleanup

After testing, clean up test branches and configuration:

```bash
# Remove all test branches
git branch | grep -E "TEST-|AUTO-|COUNT-|LINEAR-|BASE-|CMD-|TIME-|LOCK-|REBASE-|PAR-|FIX-|PERF-" | xargs git branch -D

# Reset configuration
git config --unset hooks.parallelExecution
git config --unset hooks.autoAddAfterFix

# Reset commands.conf to defaults
# (Remove or comment out test commands)
```

---

## Troubleshooting Tests

If tests fail unexpectedly:

1. **Check hook installation**:
   ```bash
   git config core.hooksPath  # Should be .githooks
   ```

2. **Verify executability**:
   ```bash
   ls -la .githooks/
   # Should show -rwxr-xr-x permissions
   ```

3. **Check logs**:
   ```bash
   tail -50 .git/hooks-logs/hook-$(date +%Y-%m-%d).log
   ```

4. **Test individual hooks**:
   ```bash
   bash -x ./.githooks/pre-commit
   bash -x ./.githooks/commit-msg .git/COMMIT_EDITMSG
   ```

5. **Verify Git Flow setup**:
   ```bash
   git branch -a  # Ensure main and develop exist
   ```

---

## Automated Testing

For CI/CD integration, create an automated test script:

```bash
#!/bin/bash
# test-hooks.sh

set -e

echo "Running automated hook tests..."

# Test 1: Valid branch name
git checkout -b feat-TEST-999-automated develop
echo "✓ Test 1 passed"

# Test 2: Valid commit
git commit --allow-empty -m "feat: TEST-999 Automated test"
echo "✓ Test 2 passed"

# Test 3: Invalid commit (should fail)
if git commit --allow-empty -m "Invalid message" 2>/dev/null; then
    echo "✗ Test 3 failed: Invalid commit should be rejected"
    exit 1
fi
echo "✓ Test 3 passed"

# Cleanup
git checkout develop
git branch -D feat-TEST-999-automated

echo "All automated tests passed!"
```

Run with:

```bash
chmod +x test-hooks.sh
./test-hooks.sh
```

---

**Testing Complete!** 

All hooks should now be verified and ready for production use.
