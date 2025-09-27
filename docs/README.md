# BTT Scaffolding Documentation

**Status:** ✅ Complete Golden Reference with 16/16 Tests Passing
**Date:** 2025-09-27
**Contract:** PrivateVoting (Aztec Hybrid Contract)

---

## Overview

This directory contains comprehensive documentation for the Branching Tree Technique (BTT) test scaffolding workflow for Aztec Noir contracts. The documentation captures lessons learned, working patterns, and command improvements needed from the first successful implementation.

---

## Documents

### 1. [BTT_SCAFFOLD_LESSONS_LEARNED.md](./BTT_SCAFFOLD_LESSONS_LEARNED.md)
**Purpose:** Root cause analysis of what went wrong and what went right

**Contents:**
- 6 critical issues identified (with severity ratings)
- Detailed explanations of each issue
- What worked well (patterns to preserve)
- Priority-ranked fixes needed
- Quick reference for correct vs incorrect patterns

**Read this if:** You want to understand WHY the commands needed fixing

---

### 2. [GOLDEN_TEST_REFERENCE.md](./GOLDEN_TEST_REFERENCE.md)
**Purpose:** Complete reference of working test patterns

**Contents:**
- Full file structure breakdown
- 8 core test patterns with examples
- Pattern-by-pattern guide (setup, storage, calls, reverts, etc.)
- Complete test examples showing AAA pattern
- Test coverage matrix
- Generic application rules for any contract
- Validation checklist

**Read this if:** You're implementing tests or need to understand correct patterns

---

### 3. [COMMAND_UPDATE_CHECKLIST.md](./COMMAND_UPDATE_CHECKLIST.md)
**Purpose:** Exact line-by-line changes needed in slash commands

**Contents:**
- Specific updates for `/ds:2-scaffold` command
- Line numbers and locations for each change
- Before/after code comparisons
- Common errors and solutions
- Validation process
- Rollout plan (3 phases)

**Read this if:** You're updating the slash command specs

---

## Quick Start Guide

### For Understanding What Happened
1. Read **BTT_SCAFFOLD_LESSONS_LEARNED.md** (30 min)
2. Review Issue #1 (TestEnvironment API) - the critical blocker
3. Skim other issues to understand full context

### For Implementing Tests
1. Read **GOLDEN_TEST_REFERENCE.md** Pattern 1 (setup)
2. Read Patterns 3-7 for your specific needs
3. Use validation checklist to verify your code

### For Updating Commands
1. Read **COMMAND_UPDATE_CHECKLIST.md** Priority 1 section
2. Apply fixes in order (Priority 1 → 2 → 3)
3. Run validation process after each priority level
4. Compare output to golden reference

---

## The Story

### What We Tried to Do
Generate test scaffolds automatically from BTT tree files using `/ds:2-scaffold` command for the PrivateVoting Aztec contract.

### What Went Wrong
- Generated code had incorrect TestEnvironment API method names
- Used `env.create_account()` instead of `env.create_light_account()`
- Used `env.deploy_self()` instead of `env.deploy()`
- Result: Compilation errors, 0 tests passing

### What We Fixed
- Manually corrected API method names in `utils.nr`
- Implemented full test bodies using correct Aztec patterns
- Fixed error message in failing revert test
- Result: 16/16 tests passing, compilable golden reference

### What We Learned
- Command examples had correct API but lacked emphasis
- No explicit "DO NOT MODIFY" warnings for critical methods
- Missing comprehensive Aztec test pattern documentation
- Ambiguity between "scaffolds" (TODOs) vs "implementations" (working code)

### What We're Documenting
- Exact correct patterns that work (golden reference)
- Specific command fixes needed (checklist)
- Root causes for future prevention (lessons learned)

---

## Key Files in This Repository

### Source Files (Working Implementation)
```
src/
├── main.nr                                         # Contract (unchanged)
├── test.nr                                         # Test module declarations
├── test/
│   ├── utils.nr                                    # ⭐ Shared setup (corrected API)
│   ├── private_voting_constructor_test.nr          # ✅ 4/4 tests passing
│   ├── private_voting_cast_vote_test.nr            # ✅ 5/5 tests passing
│   ├── private_voting_add_to_tally_public_test.nr  # ✅ 3/3 tests passing
│   ├── private_voting_end_vote_test.nr             # ✅ 2/2 tests passing
│   └── private_voting_get_vote_test.nr             # ✅ 2/2 tests passing
├── PrivateVoting.tree                              # BTT tree spec (generated)
└── PrivateVoting.aztec-spec.yaml                   # Contract spec (manual)
```

### Documentation Files
```
docs/
├── README.md                                       # ← You are here
├── BTT_SCAFFOLD_LESSONS_LEARNED.md                # Root cause analysis
├── GOLDEN_TEST_REFERENCE.md                       # Working patterns reference
└── COMMAND_UPDATE_CHECKLIST.md                    # Exact command fixes
```

---

## Success Metrics

### Current Status
| Metric | Value |
|--------|-------|
| Tests Generated | 16 |
| Tests Passing | 16 (100%) |
| Compilation Errors | 0 |
| Functions Covered | 5/5 (100%) |
| Tree Outcomes Covered | 16/16 (100%) |

### Command Quality
| Before Fixes | After Fixes (Target) |
|--------------|----------------------|
| 2 compilation errors | 0 errors |
| 0 tests passing | 16 tests passing (if implemented) |
| ~5 manual corrections needed | 0 corrections needed |
| Unclear patterns | Clear, documented patterns |

---

## Workflow

### Current Validated Workflow

```
1. Write Contract
   └── src/main.nr (PrivateVoting)

2. Create Spec (Manual)
   └── src/PrivateVoting.aztec-spec.yaml

3. Generate Tree
   └── /ds:1-treegen --input src/PrivateVoting.aztec-spec.yaml
   └── Creates: src/PrivateVoting.tree ✅

4. Generate Test Scaffolds
   └── /ds:2-scaffold --tree src/PrivateVoting.tree
   └── Creates: src/test/utils.nr + 5 test files
   └── ⚠️ Requires manual API fixes currently

5. Fix API (Manual - to be automated)
   └── Update utils.nr with correct methods
   └── See: BTT_SCAFFOLD_LESSONS_LEARNED.md Issue #1

6. Implement Tests (or Keep as TODOs)
   └── Fill in test bodies
   └── Use patterns from GOLDEN_TEST_REFERENCE.md

7. Validate
   └── bun run compile (should pass)
   └── bun run test (16/16 passing)
```

### Target Workflow (After Command Updates)

```
1-3. [Same as above]

4. Generate Test Scaffolds
   └── /ds:2-scaffold --tree src/PrivateVoting.tree
   └── Creates: src/test/utils.nr + 5 test files
   └── ✅ Compiles immediately, no manual fixes

5. Implement Tests
   └── Fill in TODO sections
   └── Run tests as you implement

6. Validate
   └── bun run compile (passes)
   └── bun run test (passes as implemented)
```

**Improvement:** Eliminates manual API fix step (Step 5 in current workflow)

---

## How to Use This Documentation

### Scenario 1: "I want to generate tests for a new contract"

**Steps:**
1. Create your contract and spec YAML
2. Run `/ds:1-treegen` to get `.tree` file
3. Run `/ds:2-scaffold` to get test files
4. **Currently:** Manually fix `utils.nr` (see Lessons Learned Issue #1)
5. **Future:** Command generates correct code immediately
6. Implement test bodies using Golden Reference patterns
7. Validate with `bun run compile && bun run test`

**References:**
- Golden Reference: Pattern 1 (setup), Pattern 3-7 (test patterns)
- Lessons Learned: Issue #1 (what to fix manually)

---

### Scenario 2: "I need to update the slash commands"

**Steps:**
1. Read Command Update Checklist fully
2. Start with Priority 1 fixes (compilation blockers)
3. Apply each update with line numbers provided
4. Test on PrivateVoting contract
5. Verify output matches Golden Reference
6. Move to Priority 2, then Priority 3
7. Test on additional contracts

**References:**
- Command Update Checklist: All sections
- Golden Reference: For validation comparison
- Lessons Learned: For understanding why changes matter

---

### Scenario 3: "Tests are failing with weird errors"

**Steps:**
1. Check error message against common errors in Checklist
2. Compare your code to Golden Reference patterns
3. Use validation checklist to find missing elements
4. Check Lessons Learned for known issues

**Common Issues:**
- "No method named 'X' found" → See Lessons Learned Issue #1
- "Tests not discovered" → Missing `unconstrained` keyword
- "Wrong error message" → See Golden Reference Pattern 6

**References:**
- Command Update Checklist: Common Errors section
- Golden Reference: Validation Checklist
- Lessons Learned: Issues #1, #4, #6

---

### Scenario 4: "I want to understand the BTT workflow"

**Reading Order:**
1. This README (Overview and Workflow sections)
2. Look at `src/PrivateVoting.tree` (see BTT structure)
3. Look at `src/test/private_voting_end_vote_test.nr` (simple example)
4. Read Golden Reference Pattern 1 and Pattern 4
5. Skim Lessons Learned "What Worked" section

**Key Concepts:**
- Tree files describe test scenarios hierarchically
- Branches map to test conditions and outcomes
- Commands generate test file structure automatically
- Developers fill in test logic (or use smart scaffolds)

---

## Important Patterns

### ⭐ Critical: Correct TestEnvironment API

```noir
// ✅ CORRECT
let admin = env.create_light_account();
let contract_address = env.deploy("ContractName")
    .with_public_initializer(admin, initializer_call_interface);

// ❌ WRONG
let admin = env.create_account();  // No such method!
let contract_address = env.deploy_self("ContractName")  // No such method!
    .with_public_initializer(initializer_call_interface);
```

**See:** Lessons Learned Issue #1, Golden Reference Pattern 1

---

### ⭐ Critical: Test Function Structure

```noir
#[test]
unconstrained fn test_name() {  // ← Must have "unconstrained"
    // Branch: Full::path -> from -> tree
    let (mut env, contract_address, admin) = utils::setup();  // ← Must be "mut"

    // Test implementation
}
```

**See:** Golden Reference Pattern 2, Lessons Learned Issue #2

---

### ⭐ Critical: Variable Naming

```noir
// ✅ CORRECT
let voting_contract_address = env.deploy("PrivateVoting")...;

// ❌ WRONG
let contract_address = ...;  // Too generic
let contract = ...;          // Reserved keyword!
```

**See:** Golden Reference Pattern 1, Lessons Learned Issue #5

---

## Next Steps

### For This Repository
1. ✅ Working tests documented (done)
2. ✅ Lessons learned captured (done)
3. ✅ Golden reference created (done)
4. ✅ Command updates specified (done)
5. ⏳ Apply command updates
6. ⏳ Validate on additional contracts
7. ⏳ Create more examples

### For Command Development
1. ⏳ Implement Priority 1 fixes (critical)
2. ⏳ Validate with PrivateVoting
3. ⏳ Implement Priority 2 fixes (usability)
4. ⏳ Test on diverse contracts
5. ⏳ Implement Priority 3 fixes (polish)

### For Future Work
- Consider "smart scaffolds" mode (pattern recognition)
- Error message extraction from contract source
- Support for more complex contract types
- Library vs contract detection improvements

---

## Contact & Contributions

This documentation represents the first successful BTT scaffolding implementation for Aztec contracts. It's a living reference that should be updated as:
- New patterns are discovered
- Additional contracts are tested
- Command improvements are made
- Edge cases are found

---

## Appendix: Quick Command Reference

### Generate Tree from Spec
```bash
/ds:1-treegen --input src/ContractName.aztec-spec.yaml
```

### Generate Test Scaffolds from Tree
```bash
/ds:2-scaffold --tree src/ContractName.tree
```

### Compile Contract
```bash
bun run compile
```

### Run Tests
```bash
bun run test
```

### Run Specific Test
```bash
bun run test -- test_name
```

---

**End of README**

For detailed information, see the specific documentation files listed above.