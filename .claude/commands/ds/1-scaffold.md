---
allowed-tools: Bash, Read, Write, MultiEdit, Glob, Grep
argument-hint: [--tree <tree-file>] [--output-dir <test-dir>] [--contract|--library] [--dry-run]
description: Scaffold Noir test skeletons from tree specification with contract-aware output
---

# Noir Test Scaffold Generator

Generate test skeleton files from BTT `.tree` specifications, adapting output for Aztec contracts or pure Noir libraries.

## Arguments
- `--tree <tree-file>`: Path to `.tree` file containing BTT specification
- `--output-dir <test-dir>`: Directory where test files will be generated (default: next to tree file)
- `--contract` / `--library`: Optional overrides to force template selection (auto-detects when omitted)
- `--dry-run`: Preview generated tests without writing files

## Overview

This command generates **test boilerplate only** - scaffolding that includes all auto-generable structure but requires another agent to implement test logic. It creates:

1. **BTT tree comment block** - Function name and description (NO tree diagrams with non-ASCII characters)
2. **Test function stubs** - Organized by branches with TODO comments
3. **Section headers** - Clear organization matching tree structure
4. **Context-specific harness** - Contract tests include Aztec `TestEnvironment` setup; library tests remain pure-Noir

**Critical**: Generate scaffolding, NOT implementations. Actual test logic (assertions, contract calls, expected values) must be implemented by developers.

## Contract Prerequisites

Before generating tests, ensure your Aztec contract has:

1. **`#[aztec]` macro** at the top:
```noir
use dep::aztec::macros::aztec;

#[aztec]
pub contract ContractName {
    // ...
}
```

2. **Constructor named `constructor`** (not `init`):
```noir
#[public]
#[initializer]
fn constructor(admin: AztecAddress) {
    // initialization
}
```

3. **Shared test utilities in `src/test/utils.nr`**:
```noir
use dep::aztec::{
    protocol_types::address::AztecAddress,
    test::helpers::test_environment::TestEnvironment,
};
use crate::ContractName;

pub unconstrained fn deploy_contract() -> (TestEnvironment, AztecAddress, AztecAddress) {
    let mut env = TestEnvironment::new();
    let admin = env.create_light_account();
    let initializer_call_interface = ContractName::interface().constructor(admin);
    let contract_address =
        env.deploy("ContractName").with_public_initializer(admin, initializer_call_interface);
    (env, contract_address, admin)
}
```

## CRITICAL: Common Errors That Break Test Discovery

**Tests will NOT be discovered if:**
1. Missing `unconstrained` keyword after `#[test]` attribute (Aztec contracts REQUIRE this)
2. Using `contract` as a variable name (reserved keyword - use `contract_address`)
3. Non-ASCII characters in comments (tree diagrams with `├──`, `│`, `└──` will cause compiler errors)
4. Missing `#[aztec]` macro on contract (needed for `interface()` method)
5. Constructor not named `constructor` (must be `constructor`, not `init`)

**Key Learning:** Aztec contract tests REQUIRE `unconstrained` on ALL test functions, but library tests don't. This is the #1 reason tests aren't discovered.

## Tasks

1. Parse command arguments: $ARGUMENTS
2. Determine template context (contract or library)
   - Respect `--contract` / `--library` overrides
   - Otherwise auto-detect using heuristics in "Context Detection"
3. Read and parse the `.tree` file to extract BTT structure
4. **DO NOT** generate local helpers for contract tests—rely on shared `test::utils`
5. Generate test file(s) with the appropriate template (`unconstrained` for contracts)
6. Ensure comment block uses only ASCII characters (no box-drawing glyphs)
7. If `--dry-run`, display preview; otherwise write files
8. If not in `--dry-run`, run validation commands (capture exit codes; test command is expected to fail while placeholders remain):
    - `bun run compile`
    - appropriate test command (default `bun run test`)
9. Capture command results and prepare a concise status report (note expected failures vs. unexpected ones)
10. Report summary of generated tests, validation outcomes, and next steps


## Context Detection Heuristics

When no explicit override is provided, decide whether the target is an Aztec contract:

- If a sibling spec YAML exists (`src/<name>.aztec-spec.yaml` or `specs/<name>.aztec-spec.yaml`), inspect `contract.aztec_kind`. Values `public_contract`, `private_contract`, or `hybrid` imply contract template; `library` implies library template.
- Look for `#[aztec]` contracts in `src/` whose names match the root identifiers in the tree file.
- Check for shared helpers such as `src/test/utils.nr` exporting `setup()` or `deploy_contract()`; existence suggests contract context.
- If heuristics conflict, warn the user and default to library template unless `--contract` or `--library` is supplied.

 Generated tests must match this structure:

### AZTEC CONTRACT TEST (EXACT FORMAT TO GENERATE):

```noir
// BTT Tree Specification for ContractName::function_name
// =======================================================
// ContractName::function_name
// Brief description of what the function does

use crate::{ContractName, test::utils};
use dep::aztec::{
    protocol_types::address::AztecAddress,
    test::helpers::test_environment::TestEnvironment,
};

// ============ When condition A ============

#[test]
unconstrained fn test_condition_a_outcome_1() {
    // Branch: ContractName::function_name -> When condition A -> It should outcome 1
    let (env, contract_address, caller) = utils::setup();

    // TODO: Implement test logic
    // - Call contract.function(...)
    // - Assert expected outcome

    assert(false, "TODO: implement outcome 1");
}

#[test]
unconstrained fn test_condition_a_outcome_2() {
    // Branch: ContractName::function_name -> When condition A -> It should outcome 2
    let (env, contract_address, caller) = utils::setup();

    // TODO: Implement test logic

    assert(false, "TODO: implement outcome 2");
}

// ============ When condition B ============

#[test(should_fail_with = "error message")]
unconstrained fn test_condition_b_outcome_3_reverts() {
    // Branch: ContractName::function_name -> When condition B -> It should revert with "error message"
    let (env, contract_address, caller) = utils::setup();

    // TODO: Call function that should revert

    assert(false, "TODO: implement revert branch");
}
```

### LIBRARY TEST (for non-contract code):

```noir
// BTT Tree Specification for Math::add
// =====================================
// Math::add
// Adds signed integer to unsigned integer

use crate::add;
use crate::test::utils::i64_min_abs;

// ============ When y is positive ============

#[test]
fn test_add_positive_no_overflow() {
    // Branch: Math::add -> When y is positive -> It should return x + y
    let x = 100u128;
    let y = 50i64;

    let result = add(x, y);

    assert_eq(result, 150);
}

#[test(should_fail_with = "overflow")]
fn test_add_positive_overflow() {
    // Branch: Math::add -> When y is positive -> It should revert
    let x = u128::MAX;
    let y = 1i64;

    let _result = add(x, y);
}
```

## Generation Rules

### 1. BTT Tree Comment Block
- Include the function name header, optional summary line, **and** the FULL ASCII tree extracted from the `.tree` file using plain ASCII characters only (`|`, `` ` ``, `-`, spaces).
- Do not drop intermediate nodes—copy every line from the `.tree` branch for this function.
- Example format:
```
// BTT Tree Specification for ContractName::function_name
// =======================================================
// ContractName::function_name
// Brief description of what the function does
// |-- When condition A
// |   `-- It should outcome 1
// `-- When condition B
//     `-- It should revert with "error"
```

### 2. Imports Section
**For Contract Tests (REQUIRED FORMAT):**
```noir
use crate::{ContractName, test::utils};
use dep::aztec::{
    protocol_types::address::AztecAddress,
    test::helpers::test_environment::TestEnvironment,
};
```
**Notes:**
- MUST import `test::utils` (or crate-specific setup module) for shared deployment helpers such as `setup()` or `deploy_contract()`
- Auto-detect helper function name by scanning `src/test/utils.nr` for `fn setup` or `fn deploy_contract`; fall back to `deploy_contract` if no match found
- Do NOT add `use super::*;` - it's unnecessary and discouraged

**For Library Tests (like math):**
```noir
use crate::function_under_test;
use crate::test::utils::{helper_functions};
```

### 3. Helper Functions (DO NOT GENERATE FOR CONTRACT TESTS)

**CRITICAL FOR AZTEC CONTRACTS**:
- **DO NOT** generate local `helpers` modules
- **DO NOT** generate `deploy_contract()` in test files
- **ALWAYS** use shared helper discovered in `test::utils` (`setup()` or `deploy_contract()`)
- This ensures consistency and avoids code duplication

**For Library Tests ONLY** (non-contract code like ds-math):
- May include test constants and helper functions
- Follow math library patterns with `mod helpers { ... }`

### 4. Test Function Generation

**Naming Convention:**
- Format: `test_{condition}_{outcome}`
- Convert tree path to snake_case
- Add `_reverts` suffix for failure cases
- Examples: `test_authorized_caller_should_succeed`, `test_unauthorized_caller_reverts`

**Function Signature (EXACT FORMAT for contracts):**
```noir
#[test]
unconstrained fn test_name() {
    // Branch: Full::path -> from -> tree

    let (env, contract_address, caller) = utils::setup();

    // TODO: Replace placeholder failure with real assertions
    assert(false, "TODO: implement branch logic");
}
```

**For Revert Tests (EXACT FORMAT):**
```noir
#[test(should_fail_with = "error message")]
unconstrained fn test_name_reverts() {
    // Branch: Full::path -> It should revert with "error"

    let (env, contract_address, caller) = utils::setup();

    // TODO: Replace placeholder failure with real revert trigger
    // Intentionally fail by reverting with a mismatched message so the
    // test runner reports this stub as failing until implemented.
    assert(false, "TODO: implement revert path");
}
```

**CRITICAL REQUIREMENTS:**
- **MUST** include `unconstrained` keyword inline with `fn` declaration (as shown)
- **MUST** use `contract_address` variable name (NOT `contract` - reserved keyword!)
- **MUST** call the shared helper discovered in `test::utils` (usually `utils::setup()`; fall back to `utils::deploy_contract()` if only that exists)
- Placeholder implementation MUST fail deterministically using `assert(false, ...)` so developers see red tests until logic is added.
  - Success-path stubs should use `assert(false, "TODO: ...")`.
  - Revert-path stubs should keep the `#[test(should_fail_with = "...")]` attribute but deliberately revert with a **different** message via `assert(false, "TODO: ...")` so the runner reports a mismatch.
- Tests will NOT be discovered without `unconstrained`

**Branch Path Comment:**
- First comment in function body
- Full path from tree: `// Branch: Contract::function -> When X -> When Y -> It should Z`
- Extracted from tree structure

**TODO Comments:**
- Always include `// TODO: Implement test logic`
- Add specific step hints based on tree node type:
  - Success cases: `// - Call function`, `// - Assert outcome`
  - Revert cases: `// - Call function that should revert`
  - Event checks: `// - Assert event emitted`
  - State checks: `// - Assert state changed correctly`

### 5. Section Organization

Group tests by top-level "When" conditions with headers:

```noir
// ============ When condition A ============

#[test]
fn test_condition_a_case_1() { ... }

#[test]
fn test_condition_a_case_2() { ... }

// ============ When condition B ============

#[test]
fn test_condition_b_case_1() { ... }
```

Order sections to match tree file order exactly.

### 6. Branch Condition Extraction Algorithm

1. Parse tree file to build AST of conditions and outcomes
2. For each "When" or "Given" node, create a condition identifier
3. Combine nested conditions with parent paths
4. Deduplicate conditions (same condition can lead to multiple outcomes)
5. Generate one setup function per unique condition path
6. For each "It should" leaf node, generate test stub that calls appropriate setup

**Example Tree Parsing:**
```
CircutBreakerAuth::stop
├── When caller is authorized          <- Condition 1
│   ├── When system is live            <- Condition 1.1
│   │   └── It should set live=false  <- Test using setup_authorized_system_live()
│   └── When system is stopped         <- Condition 1.2
│       └── It should revert           <- Test using setup_authorized_system_stopped()
└── When caller is not authorized      <- Condition 2
    └── It should revert               <- Test using setup_caller_not_authorized()
```

Generate:
- `setup_caller_is_authorized()` - base for conditions 1.1 and 1.2
- `setup_authorized_system_live()` - for 1.1
- `setup_authorized_system_stopped()` - for 1.2
- `setup_caller_not_authorized()` - for condition 2

### 7. File Naming and Organization

**One file per function:**
- `{contract_name}_{function_name}_test.nr`
- Examples: `circutbreaker_auth_stop_test.nr`, `circutbreaker_auth_grant_auth_test.nr`

**Directory structure:**
```
test/
├── mod.nr                                    # Module declarations
├── utils.nr                                  # Shared utilities
└── unit/
    ├── mod.nr
    ├── circutbreaker_auth_stop_test.nr      # Generated
    ├── circutbreaker_auth_restart_test.nr   # Generated
    └── ...
```

**Module file updates:**
Update `test/unit/mod.nr` to include new test modules:
```noir
mod circutbreaker_auth_stop_test;
mod circutbreaker_auth_restart_test;
```

## Handling Different Function Types

### Initializer Functions
- Generate basic deployment smoke test
- Or skip if deployment is covered in helpers

### Internal Functions
- Add as comment reference only
- Note: "Tested indirectly through public functions"

### View Functions
- Simpler setup (no state mutation)
- Focus on return value verification
- Use `unconstrained` if appropriate

### State-Mutating Functions
- Full setup with deployment
- Include TODO for state verification
- Include TODO for event checks

## Tree File Parsing

Read `.tree` file and parse structure:

1. Extract function roots (lines like `ContractName::function`)
2. Parse tree structure using indentation and ASCII characters
3. Build condition hierarchy
4. Identify leaf nodes (actions starting with "It")
5. Extract revert messages from tree
6. Preserve comments for inclusion in generated file

**Handle ASCII Art:**
- `├──` = intermediate branch
- `└──` = final branch
- `│` = continuation
- Lines starting with `//` are comments to preserve

## Idempotence & Merging

**If test file already exists:**
- Parse existing file to identify implemented tests
- Only generate stubs for NEW branches not in existing file
- Preserve all existing test implementations
- Add new helpers to helpers module without overwriting
- Append new tests to appropriate sections
- Report what was added vs. skipped

**Merge Strategy:**
- Use marker comments: `// --- GENERATED: DO NOT EDIT ABOVE ---`
- Or intelligently detect implemented tests (any test with non-TODO assertions)
- When in doubt, generate with different name and let developer merge

## Output & Reporting

**Dry-run mode:**
```
Preview of changes:

CREATE: test/unit/circutbreaker_auth_stop_test.nr
  - 1 helpers module with 3 setup functions
  - 5 test stubs for CircutBreakerAuth::stop

CREATE: test/unit/circutbreaker_auth_restart_test.nr
  - 1 helpers module with 2 setup functions
  - 3 test stubs for CircutBreakerAuth::restart

Total: 2 files, 8 test stubs
```

**After generation:**
```
✓ Generated test/unit/circutbreaker_auth_stop_test.nr
  - Added 5 contract test stubs with TODO markers

✓ Generated test/unit/circutbreaker_auth_restart_test.nr
  - Added 3 contract test stubs with TODO markers

Validation:
  - bun run compile .............. ✅
  - bun run test ................. ❌ (expected: placeholder assertions fire because tests are unimplemented)

Next steps:
  1. Review generated test stubs in test/unit/
  2. Implement TODO sections with actual test logic
  3. Re-run `bun run compile` and `bun run test`
  4. Verify all branches covered

Always surface a short report to the user summarizing:
- Files generated or updated
- Results of `bun run compile` and the chosen test command (highlight expected vs unexpected failures and explain placeholder assertions)
- Suggested follow-up actions (e.g., implement TODOs, re-run validation)
```

## Error Handling & Validation

**Validation Checks:**
- Tree file exists and is readable
- Tree has valid syntax (proper indentation, ASCII art)
- Each function has at least one "It should" leaf
- Revert branches have error messages
- Output directory exists or can be created

**Warnings:**
- Missing contract source file
- Duplicate test names (auto-disambiguate)
- Deeply nested conditions (suggest simplification)
- Missing setup parameters in tree

**Errors (stop generation):**
- Malformed tree syntax
- Invalid output directory
- File write permissions

## Quality Checklist

Generated tests must have:
- [ ] Function name, description, and ASCII tree comment (plain ASCII only)
- [ ] Imports follow chosen template (`use crate::{ContractName, test::utils};` for contracts)
- [ ] Contract tests use `#[test]` with `unconstrained fn` format
- [ ] Variable named `contract_address` (NOT `contract`)
- [ ] Call to shared helper (`utils::setup()` or `utils::deploy_contract()`)
- [ ] Placeholder failure `assert(false, ...)` present so tests fail until implemented
- [ ] Section headers organizing tests by conditions
- [ ] Each test has branch path comment
- [ ] Each test has TODO with specific hints
- [ ] Revert tests use `#[test(should_fail_with = "error")]`
- [ ] All functions have snake_case names
- [ ] NO `use super::*;` (unnecessary)
- [ ] NO local `mod helpers { }` for contracts (library tests may keep helpers)
- [ ] NO non-ASCII characters anywhere

## Before/After Comparison

### ❌ INCORRECT (Old Format - Tests Won't Be Discovered):
```noir
// ├── Tree diagrams with non-ASCII  <- BREAKS COMPILATION

mod helpers {  <- DON'T GENERATE THIS
    use super::*;  <- UNNECESSARY
}

#[test]  <- MISSING unconstrained!
fn test_name() {
    let (env, contract, admin) = helpers::setup();  <- Wrong var name & helper
}
```

### ✅ CORRECT (New Format - Tests Will Work):
```noir
// ContractName::function_name  <- ASCII only
// Description

use crate::{ContractName, test::utils};  <- Import utils

#[test]
unconstrained fn test_name() {
    let (env, contract_address, admin) = utils::setup();  <- Uses shared helper
}
```

## Example: Complete Flow

Given tree file `CircutBreakerAuth.tree` with content:
```
CircutBreakerAuth::stop
├── When caller is authorized
│   └── It should set live to false
└── When caller is not authorized
    └── It should revert with "not authorized"
```

Generate `circutbreaker_auth_stop_test.nr`:
- BTT tree block (copy from tree)
- Imports (Aztec contract imports + utils)
- No local helper modules; rely on `utils::setup()`
- Test section "When caller is authorized":
  - `test_authorized_caller_sets_live_to_false()` with TODOs
- Test section "When caller is not authorized":
  - `test_unauthorized_caller_reverts()` with `should_fail_with`

Total: scaffolding only; ready for branch implementations.
