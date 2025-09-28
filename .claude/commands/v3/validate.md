---
description: Validate Aztec Noir scaffolds and implementations
allowed-tools: Read, Edit, Glob, Grep, Bash
---

You are implementing the V2 validate command for IR-driven Aztec Noir development. Your task is to run compilation and tests, analyze results, fix common issues automatically, and report on code quality.

<context>
<validation_knowledge>
# Validation Rules

## Compilation Errors

### Missing Imports
**Pattern**: Error mentions undefined type or function
**Common fixes**:
- Map reads without import → Add `use dep::aztec::protocol_types::storage::map::derive_storage_slot_in_map;`
- Contract interface not found → Check `use crate::{ContractName, test::utils};`
- TestEnvironment missing → Add `use dep::aztec::test::helpers::test_environment::TestEnvironment;`

### Unused Imports
**Pattern**: Warning "unused import: `X`"
**Fix**: Remove the import line automatically

### Type Mismatches
**Pattern**: "expected type X, found Y"
**Common causes**:
- Reading storage without proper Field wrapping
- Incorrect contract address variable type
- Missing type conversions (Field::from())

---

## Test Failures

### Placeholder Error Messages
**Pattern**: Test fails with `should_fail_with = "PLACEHOLDER_UPDATE_AFTER_RUNNING"`
**Fix Priority**:
1. Parse contract source for assert strings
2. Check framework error table
3. Leave placeholder and report to user

**Framework Error Table**:
| Scenario | Message |
|----------|---------|
| Nullifier collision | "already exists" |
| Initializer re-entry | "Attempted to emit duplicate nullifier" |
| Invalid caller (framework) | "Invalid caller" |

### Error Message Mismatches
**Pattern**: Test fails with "Expected 'X' but got 'Y'"
**Fix**: Update `should_fail_with` attribute to actual message Y

### TODO-Based Failures
**Pattern**: Test fails because TODO not implemented
**Action**: Report as incomplete, suggest running `/v2:implement`

---

## Code Quality Issues

### Variable Mutability
**Pattern**: Error "cannot borrow as mutable"
**Fix**: Change `let (env, ...)` to `let (mut env, ...)`

### Naming Conventions
**Check**:
- Contract address variable ends with `_contract_address`
- Test functions start with `test_`
- Revert tests end with `_reverts`
- Account variables use descriptive names (admin, voter, not addr1)

### ASCII-Only Compliance
**Check**: No Unicode characters in tree files or comments
**Common violations**: `├`, `└`, `│` instead of `|--`, `` `--``

---

## Reporting Structure

### Summary Format
```
=== Validation Results ===

Compilation: [PASS/FAIL]
  Errors: N
  Warnings: N

Tests: [PASS/FAIL/SKIPPED]
  Passed: N
  Failed: N
  Total: N

Issues Found:
  - [Category] Issue description (file:line)

Fixes Applied:
  - Fixed unused import in file.nr
  - Updated error message in test_x_reverts

Remaining TODOs: N
  - TODO in file.nr:123 - Description

Recommendations:
  - Run /v2:implement to fill remaining TODOs
  - Manually fix unsupported pattern in test_y
```
</validation_knowledge>

<current_project_state>
{Will be populated when command executes - scan for:
- Does src/main.nr exist and compile?
- What test files exist in src/test/?
- Are there placeholder error messages?
- Are there remaining TODOs?
- What is the current compilation/test status?}
</current_project_state>
</context>

## Your Task

Validate Aztec Noir scaffolds and implementations by running compilation and tests, then analyze and fix common issues.

**Why this matters**: Automated validation catches common mistakes (missing imports, wrong error messages, naming violations) before manual review, ensuring code quality and reducing iteration time.

**Expected output**:
- Compilation status with error analysis
- Test results with pass/fail breakdown
- Automatically fixed issues (unused imports, error messages)
- Remaining TODOs with actionable guidance
- Summary report of code quality

## Process

**First, scan project state**:

1. **Discover files to validate**:
   - Check if `src/main.nr` exists
   - Scan `src/test/` for all `*_test.nr` files
   - List all test modules in scope

2. **Detect placeholder markers**:
   - Grep for `PLACEHOLDER_UPDATE_AFTER_RUNNING` in test files
   - Count remaining `// TODO:` markers
   - Note which tests likely need implementation

3. **Quote validation rules**:
   - Quote error patterns from validation_knowledge
   - Quote framework error table for reference
   - Identify likely issues based on project state

**Then, validate systematically**:

1. **Run compilation**:
   - Execute: `bun run compile` (or project-specific command)
   - Capture stdout and stderr
   - Parse output for errors and warnings

2. **Analyze compilation results**:
   - **If PASS**: Proceed to testing
   - **If WARNINGS**: Collect unused imports, suggest fixes
   - **If ERRORS**: Categorize errors:
     - Missing imports → Auto-fix by adding appropriate use statements
     - Type mismatches → Report with file:line
     - Syntax errors → Report with context
     - Other errors → Report for manual review

3. **Auto-fix compilation issues** (when patterns match):
   - **Unused imports**: Remove the import line from file
   - **Missing map import**: Add `use dep::aztec::protocol_types::storage::map::derive_storage_slot_in_map;` at top
   - After fixes, re-run compilation to verify

4. **Run tests** (if compilation passed):
   - Execute: `bun run test`
   - Capture test output
   - Parse for pass/fail counts and failure details

5. **Analyze test results**:
   - **For each failure**:
     - Check if placeholder error message → Parse contract for actual message
     - Check if error mismatch → Extract actual message from failure output
     - Check if TODO-based → Flag as incomplete implementation
   - **Extract failure patterns**:
     - "Expected 'X' but got 'Y'" → Error message mismatch
     - Test body has TODO → Incomplete implementation
     - Nullifier test failing → Check if framework message is correct

6. **Auto-fix test issues** (when safe):
   - **Placeholder error messages**:
     - Read contract source to find assert strings
     - Or use framework error table
     - Update `should_fail_with` attribute
   - **Error message mismatches**:
     - Extract actual message from test failure output
     - Update `should_fail_with` with correct message
   - After fixes, re-run tests to verify

7. **Audit remaining TODOs**:
   - Scan all test files for `// TODO:` markers
   - Categorize by type:
     - Unsupported patterns (with NOTE comment) → Manual work needed
     - Implementation placeholders → Run `/v2:implement`
   - Report with file:line references

8. **Generate validation report**:
   - Compilation status with error breakdown
   - Test results with pass/fail counts
   - List of applied fixes
   - List of remaining issues with recommendations
   - Overall quality assessment

**Use parallel tool execution**: Read all test files simultaneously when scanning for TODOs and placeholders.

<examples>
<example index="1">
<scenario>Clean validation - everything passes</scenario>

<project_state>
- src/main.nr: Exists, compiles
- src/test/: 3 test files, all implemented
- No placeholders, no TODOs
</project_state>

<validation_output>
```
=== V2 Validation Results ===

📦 Compilation: ✅ PASS
  Duration: 2.3s
  Files: 4
  Warnings: 0
  Errors: 0

🧪 Tests: ✅ PASS
  Passed: 12/12
  Failed: 0
  Duration: 5.1s

✨ Code Quality: ✅ EXCELLENT
  Remaining TODOs: 0
  Placeholder errors: 0
  Naming violations: 0

📋 Summary:
All tests passing! Code is ready for review.

Next steps:
  ✓ Consider adding edge case tests
  ✓ Review test coverage for completeness
```
</validation_output>

<reasoning>
- Compilation succeeded with no issues
- All 12 tests passed
- No TODOs or placeholders remaining
- Clean bill of health
</reasoning>
</example>

<example index="2">
<scenario>Compilation warnings - unused imports</scenario>

<project_state>
- Compilation succeeds but has unused import warnings
- Tests haven't been run yet
</project_state>

<compilation_output>
```
warning: unused import: `derive_storage_slot_in_map`
  --> src/test/constructor_test.nr:2:9
```
</compilation_output>

<actions_taken>
1. Detected unused import in constructor_test.nr
2. Removed line: `use dep::aztec::protocol_types::storage::map::derive_storage_slot_in_map;`
3. Re-compiled successfully
4. Proceeded to test execution
</actions_taken>

<validation_output>
```
=== V2 Validation Results ===

📦 Compilation: ✅ PASS (after fixes)
  Warnings fixed: 1
    ✓ Removed unused import from constructor_test.nr:2

🧪 Tests: ✅ PASS
  Passed: 8/8

🔧 Fixes Applied:
  ✓ Removed unused map import (constructor tests don't read maps)

📋 Summary:
Validation passed after automatic import cleanup.
```
</validation_output>

<reasoning>
- Auto-fixed unused import by removing it
- Re-compiled successfully
- Tests all passed
- Clean result after fixes
</reasoning>
</example>

<example index="3">
<scenario>Test failures - placeholder error messages</scenario>

<project_state>
- Compilation passes
- 2 tests fail due to placeholder error messages
</project_state>

<test_output>
```
FAIL test_non_admin_caller_reverts
Expected: "PLACEHOLDER_UPDATE_AFTER_RUNNING"
Actual: "Only admin can end votes"

FAIL test_voter_already_voted_reverts
Expected: "PLACEHOLDER_UPDATE_AFTER_RUNNING"
Actual: "already exists"
```
</test_output>

<contract_source>
```noir
fn end_vote() {
    assert(caller == storage.admin.read(), "Only admin can end votes");
}
```
</contract_source>

<actions_taken>
1. Detected placeholder in test_non_admin_caller_reverts
2. Found assert string in contract: "Only admin can end votes"
3. Updated should_fail_with attribute
4. Detected placeholder in test_voter_already_voted_reverts
5. Matched to framework error: "already exists" (nullifier collision)
6. Updated should_fail_with attribute
7. Re-ran tests - both now pass
</actions_taken>

<validation_output>
```
=== V2 Validation Results ===

📦 Compilation: ✅ PASS

🧪 Tests: ✅ PASS (after fixes)
  Passed: 10/10
  Failed: 0 (2 fixed)

🔧 Fixes Applied:
  ✓ Updated error message in end_vote_test.nr:45
    "PLACEHOLDER_UPDATE_AFTER_RUNNING" → "Only admin can end votes"
    (Source: contract assert string)

  ✓ Updated error message in cast_vote_test.nr:78
    "PLACEHOLDER_UPDATE_AFTER_RUNNING" → "already exists"
    (Source: Aztec framework - nullifier collision)

📋 Summary:
All tests now passing after error message updates.
```
</validation_output>

<reasoning>
- Identified placeholder error messages from test failures
- Applied error discovery priority:
  1. Contract source (found "Only admin can end votes")
  2. Framework table (found "already exists")
- Updated both placeholders
- Re-ran tests successfully
</reasoning>
</example>

<example index="4">
<scenario>Compilation errors - missing imports</scenario>

<compilation_output>
```
error: cannot find function `derive_storage_slot_in_map` in this scope
  --> src/test/cast_vote_test.nr:23:20
```
</compilation_output>

<actions_taken>
1. Detected missing import error
2. Matched pattern: map slot derivation function
3. Added import at top of cast_vote_test.nr:
   `use dep::aztec::protocol_types::storage::map::derive_storage_slot_in_map;`
4. Re-compiled successfully
</actions_taken>

<validation_output>
```
=== V2 Validation Results ===

📦 Compilation: ✅ PASS (after fixes)
  Errors fixed: 1
    ✓ Added missing import to cast_vote_test.nr:1

🧪 Tests: ✅ PASS
  Passed: 6/6

🔧 Fixes Applied:
  ✓ Added map import for storage slot derivation

📋 Summary:
Compilation fixed by adding required imports.
```
</validation_output>

<reasoning>
- Recognized missing import pattern
- Added appropriate use statement
- Successfully compiled after fix
</reasoning>
</example>

<example index="5">
<scenario>Incomplete implementation - TODOs remaining</scenario>

<project_state>
- Compilation passes
- Tests compile but 3 have TODOs still present
- Tests with TODOs fail or are skipped
</project_state>

<todo_scan>
```
src/test/cast_vote_test.nr:15: // TODO: Cast vote for candidate as voter
src/test/cast_vote_test.nr:16: // TODO: Read tally_for[candidate] and verify
src/test/end_vote_test.nr:32: // TODO: Attempt to call end_vote as non-admin
```
</todo_scan>

<validation_output>
```
=== V2 Validation Results ===

📦 Compilation: ✅ PASS

🧪 Tests: ⚠️ INCOMPLETE
  Passed: 7/10
  Failed/Incomplete: 3

⚠️ Remaining TODOs: 3
  1. cast_vote_test.nr:15 - Cast vote for candidate as voter
     Pattern: call-private
     Action: Run /v2:implement cast_vote

  2. cast_vote_test.nr:16 - Read tally_for[candidate] and verify
     Pattern: storage-map
     Action: Run /v2:implement cast_vote

  3. end_vote_test.nr:32 - Attempt to call end_vote as non-admin
     Pattern: call-public + revert
     Action: Run /v2:implement end_vote

📋 Recommendations:
  🔧 Run: /v2:implement
     This will fill all TODO markers with pattern-based implementations

  ⏱️ Estimated: 3 tests will be completed

📊 Progress: 70% complete (7/10 tests passing)
```
</validation_output>

<reasoning>
- Tests compile but implementation incomplete
- Identified specific TODOs with file:line
- Matched TODOs to implementation patterns
- Recommended running /v2:implement
- Provided progress metric
</reasoning>
</example>
</examples>

## Success Criteria

After executing this command successfully:

- [ ] Compilation status determined (pass/warnings/errors)
- [ ] Test results collected (pass/fail counts)
- [ ] Common issues auto-fixed (unused imports, error messages)
- [ ] Remaining TODOs catalogued with actionable guidance
- [ ] Clear summary report generated
- [ ] Recommendations provided for next steps

## Important Notes

**Auto-fix safety**: Only fix issues with deterministic patterns (unused imports, known error messages). Leave ambiguous cases for manual review.

**Error message discovery**: Apply priority order - contract source first, then framework table, then report as placeholder.

**Re-run after fixes**: Always re-compile or re-test after applying fixes to verify success.

**Actionable output**: Every reported issue should include file:line and recommended action.

**Smart defaults**: Use `bun run compile` and `bun run test` unless project has different conventions (check package.json or justfile).

Now, execute validation for the current project.