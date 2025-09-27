# Command Update Checklist

**Purpose:** Exact changes needed in `/ds:1-treegen` and `/ds:2-scaffold` slash commands
**Reference:** Based on BTT_SCAFFOLD_LESSONS_LEARNED.md and GOLDEN_TEST_REFERENCE.md
**Status:** Ready for implementation

---

## Overview

This checklist provides line-by-line updates needed to fix the slash commands so they generate correct, compilable test scaffolds on the first attempt.

**Validation Criteria:**
After updates, running commands on PrivateVoting should produce output matching `docs/GOLDEN_TEST_REFERENCE.md` with 16/16 tests passing.

---

## `/ds:2-scaffold` Updates

### 🔴 Priority 1: Fix Compilation Blockers

#### ✅ Update #1.1: Add "EXACT API" Warning

**Location:** Lines ~23-36 (before `deploy_contract` example)

**Current Text:**
```markdown
## Example

Single function (mirrors bulloak README):
```

**INSERT BEFORE:**
```markdown
## ⚠️ CRITICAL: TestEnvironment API - DO NOT MODIFY METHOD NAMES

**READ THIS FIRST:** The code below shows the EXACT API you MUST use for Aztec contract testing. These are the ONLY valid method names. Changing ANY method name will cause compilation errors.

**If you see errors like:**
```
error: No method named 'create_account' found for type 'TestEnvironment'
error: No method named 'deploy_self' found for type 'TestEnvironment'
```
You used a forbidden method name. Use the exact API shown in the next section.

---

## Shared Test Utilities Template (EXACT API)
```

---

#### ✅ Update #1.2: Fix Example Code

**Location:** Lines ~23-36 (the `deploy_contract` example)

**REPLACE:**
```noir
pub unconstrained fn deploy_contract() -> (TestEnvironment, AztecAddress, AztecAddress) {
    let mut env = TestEnvironment::new();
    let admin = env.create_light_account();
    let initializer_call_interface = ContractName::interface().constructor(admin);
    let contract_address =
        env.deploy("ContractName").with_public_initializer(admin, initializer_call_interface);
    (env, contract_address, admin)
}
```

**WITH:**
```noir
pub unconstrained fn setup() -> (TestEnvironment, AztecAddress, AztecAddress) {
    let mut env = TestEnvironment::new();

    let admin = env.create_light_account();

    let initializer_call_interface = ContractName::interface().constructor(admin);
    let contract_address =
        env.deploy("ContractName").with_public_initializer(admin, initializer_call_interface);

    (env, contract_address, admin)
}
```

**Changes:**
- Function name: `deploy_contract` → `setup` (consistency with golden reference)
- Added blank lines for readability

---

#### ✅ Update #1.3: Add Forbidden Methods List

**Location:** Immediately after the example code (after line ~36)

**ADD NEW SECTION:**
```markdown
### ❌ FORBIDDEN METHOD NAMES (These Do NOT Exist)

**DO NOT USE:**
- `env.create_account()` - Use `env.create_light_account()` instead
- `env.create_user()` - Use `env.create_light_account()` instead
- `env.create_test_account()` - Use `env.create_light_account()` instead
- `env.deploy_self(name)` - Use `env.deploy(name)` instead
- `env.deploy_contract(name)` - Use `env.deploy(name)` instead

**IF YOU USE ANY OF THESE, COMPILATION WILL FAIL.**

---

### ✅ CORRECT METHOD NAMES (Must Use These)

- `env.create_light_account()` - Creates test account
- `env.deploy("ContractName")` - Deploys contract
- `env.call_public(caller, interface)` - Calls public function
- `env.call_private(caller, interface)` - Calls private function
- `env.public_context_at(address, |context|)` - Reads storage
- `ContractName::interface().function_name(args)` - Builds call interface
- `ContractName::storage_layout().field.slot` - Gets storage slot
- `.with_public_initializer(caller, interface)` - Attaches initializer to deployment

**THESE ARE THE ONLY VALID METHODS. DO NOT INVENT NEW ONES.**
```

---

#### ✅ Update #1.4: Add Variable Naming Section

**Location:** After "Contract Prerequisites" section (after line ~55)

**ADD NEW SECTION:**
```markdown
## Variable Naming Conventions

### Contract Address Variable Naming

**Rule:** Convert contract name to snake_case and append `_contract_address`

**Examples:**
| Contract Name (PascalCase) | Variable Name (snake_case) |
|---------------------------|----------------------------|
| `PrivateVoting` | `voting_contract_address` |
| `TokenContract` | `token_contract_address` |
| `MyCustomDAO` | `my_custom_dao_contract_address` |
| `Vault` | `vault_contract_address` |

**Conversion Algorithm:**
1. Split PascalCase into words: `PrivateVoting` → `["Private", "Voting"]`
2. Convert to lowercase: `["private", "voting"]`
3. Join with underscores: `"private_voting"`
4. Append `_contract_address`: `"private_voting_contract_address"`

**Implementation:**
```noir
use crate::{{CONTRACT_NAME}};

pub unconstrained fn setup() -> (TestEnvironment, AztecAddress, AztecAddress) {
    let mut env = TestEnvironment::new();
    let admin = env.create_light_account();
    let initializer_call_interface = {{CONTRACT_NAME}}::interface().constructor(admin);
    let {{contract_address_var}} =  // ← Variable name from table above
        env.deploy("{{CONTRACT_NAME}}").with_public_initializer(admin, initializer_call_interface);
    (env, {{contract_address_var}}, admin)
}
```

**DO NOT use generic names like `contract_address` or `contract` (reserved keyword).**
```

---

### 🟡 Priority 2: Clarify Scaffolding Philosophy

#### ✅ Update #2.1: Add Philosophy Section

**Location:** Before "Tasks" section (insert at line ~100)

**ADD NEW SECTION:**
```markdown
## Scaffolding Philosophy

### Current Implementation: Minimal Scaffolds

Generate test stubs with placeholder failures that require implementation:

```noir
#[test]
unconstrained fn test_name() {
    // Branch: Path -> from -> tree
    let (mut env, contract_address, admin) = utils::setup();

    // TODO: Implement test logic
    // - Call contract function
    // - Assert expected behavior

    assert(false, "TODO: implement this test");
}
```

**Result:** All generated tests fail with "TODO: implement" until developer adds logic.

**Why:** Ensures developers understand what each test should verify. Forces intentional implementation.

---

### Future Enhancement: Smart Scaffolds (Not Yet Implemented)

Could generate working tests by recognizing patterns in tree descriptions:

- "It should set X to Y" → Generate storage read + assertion
- "It should revert with ERROR" → Generate call with `should_fail_with`
- "It should emit EVENT" → Generate event assertion
- "It should return X" → Generate call + return value check

**Not implemented because:**
- Pattern recognition is error-prone
- May not match developer's intent
- Requires deep contract understanding
- Can generate incorrect tests that pass

**Decision:** Start with minimal scaffolds. Add smart scaffolds later if valuable.
```

---

#### ✅ Update #2.2: Update Test Generation Section

**Location:** "Test Function Generation" section (lines ~139-180)

**FIND:**
```markdown
**Placeholder implementation MUST fail deterministically using `assert(false, ...)` so developers see red tests until logic is added.
  - Success-path stubs should use `assert(false, "TODO: ...")`.
  - Revert-path stubs should keep the `#[test(should_fail_with = "...")]` attribute but deliberately revert with a **different** message via `assert(false, "TODO: ...")` so the runner reports a mismatch.
```

**REPLACE WITH:**
```markdown
**Placeholder implementation MUST fail deterministically using `assert(false, ...)` so developers see red tests until logic is added.**

**For Success-Path Tests:**
```noir
#[test]
unconstrained fn test_name() {
    let (mut env, contract_address, admin) = utils::setup();

    // TODO: Implement test logic
    // - Call contract.function(args)
    // - Read storage or verify behavior
    // - Assert expected outcome

    assert(false, "TODO: implement this test");
}
```

**For Revert-Path Tests:**

Use placeholder error message and document discovery process:

```noir
#[test(should_fail_with = "PLACEHOLDER_UPDATE_AFTER_RUNNING")]
unconstrained fn test_name_reverts() {
    let (mut env, contract_address, _) = utils::setup();

    // TODO: Update should_fail_with after running test once
    // 1. Run test to see actual error message
    // 2. Update attribute with exact error
    // 3. Implement test logic if needed

    // Call function that should revert
    assert(false, "TODO: implement revert test");
}
```

**Error Message Discovery:**
1. Check contract source for `assert(condition, "message")`
2. Check Aztec framework docs for common errors
3. Run test with placeholder, observe actual error, update attribute
```

---

### 🟢 Priority 3: Add Aztec Test Patterns

#### ✅ Update #3.1: Add Patterns Reference Section

**Location:** After "Test Function Generation" section (after line ~250)

**ADD NEW SECTION:**
```markdown
## Aztec Contract Test Patterns Reference

Use these patterns when implementing tests (or in smart scaffolds if implemented):

### Pattern 1: Reading Public Storage

```noir
env.public_context_at(contract_address, |context| {
    let value = context.storage_read(ContractName::storage_layout().field_name.slot);
    assert_eq(value, expected_value);
});
```

**When to use:** Verifying a public field was set correctly

---

### Pattern 2: Reading Map Storage

```noir
use dep::aztec::protocol_types::storage::map::derive_storage_slot_in_map;

env.public_context_at(contract_address, |context| {
    let slot = derive_storage_slot_in_map(
        ContractName::storage_layout().map_name.slot,
        key
    );
    let value = context.storage_read(slot);
    assert_eq(value, expected);
});
```

**When to use:** Verifying map values (balances, tallies, mappings)

**Required import:** Must add to test file:
```noir
use dep::aztec::protocol_types::storage::map::derive_storage_slot_in_map;
```

---

### Pattern 3: Calling Public Functions

```noir
env.call_public(caller, ContractName::at(contract_address).function_name(args));
```

**When to use:** Executing public functions to test state changes

---

### Pattern 4: Calling Private Functions

```noir
let alice = env.create_light_account();
env.call_private(alice, ContractName::at(contract_address).function_name(args));
```

**When to use:** Executing private functions (may enqueue public calls)

---

### Pattern 5: Creating Test Accounts

```noir
let alice = env.create_light_account();
let bob = env.create_light_account();
```

**When to use:** Multi-user scenarios, access control tests

---

### Pattern 6: Variable Mutability

```noir
let (mut env, contract_address, admin) = utils::setup();  // ← MUST be mut
```

**Rule:** ALWAYS make `env` mutable when calling:
- `env.call_public()`
- `env.call_private()`
- `env.public_context_at()`
- `env.create_light_account()`

**Exception:** Immutable only for simple revert tests with no env method calls.

---

### Pattern 7: Revert Tests

```noir
#[test(should_fail_with = "Only admin can end votes")]
unconstrained fn test_name_reverts() {
    let (mut env, contract_address, _) = utils::setup();
    let alice = env.create_light_account();

    env.call_public(alice, ContractName::at(contract_address).protected_function());
}
```

**Critical:** Error message must match EXACTLY what contract asserts.

---

### Finding Error Messages

**Strategy 1: Parse Contract Source**
```noir
assert(condition, "This is the error message");
                  ^^^^^^^^^^^^^^^^^^^^^^^^^^^^
                  Use this exact string
```

**Strategy 2: Common Aztec Errors**
| Feature | Error Pattern |
|---------|---------------|
| `#[initializer]` | `"Attempted to emit duplicate nullifier"` |
| Nullifier collision | `"already exists"` |
| Custom assert | Message from contract source |

**Strategy 3: Discovery Process**
1. Use placeholder: `#[test(should_fail_with = "PLACEHOLDER")]`
2. Run test
3. Test fails with: `Expected: "PLACEHOLDER", Got: "Actual message"`
4. Update attribute with actual message
5. Re-run test

---

### Complete Test Example (AAA Pattern)

```noir
#[test]
unconstrained fn test_admin_sets_vote_ended() {
    // Arrange: Setup test environment
    let (mut env, voting_contract_address, admin) = utils::setup();

    // Act: Call function being tested
    env.call_public(admin, PrivateVoting::at(voting_contract_address).end_vote());

    // Assert: Verify expected behavior
    env.public_context_at(voting_contract_address, |context| {
        let vote_ended = context.storage_read(PrivateVoting::storage_layout().vote_ended.slot);
        assert_eq(vote_ended, true);
    });
}
```

**Pattern:** Arrange → Act → Assert
```

---

#### ✅ Update #3.2: Update Import Section

**Location:** "Imports Section" (lines ~115-130)

**FIND:**
```markdown
**For Contract Tests (REQUIRED FORMAT):**
```noir
use crate::{ContractName, test::utils};
use dep::aztec::{
    protocol_types::address::AztecAddress,
    test::helpers::test_environment::TestEnvironment,
};
```
```

**REPLACE WITH:**
```markdown
**For Contract Tests (BASE IMPORTS):**
```noir
use crate::{ContractName, test::utils};
```

**Note:** Avoid importing `AztecAddress` and `TestEnvironment` unless directly used in test file. They're used implicitly through `utils::setup()` return types.

**Additional imports may be needed:**

For map storage tests, add:
```noir
use dep::aztec::protocol_types::storage::map::derive_storage_slot_in_map;
```

For custom types (if contract uses them):
```noir
use crate::{ContractName, test::utils, CustomType};
```

**Imports will generate warnings if unused - this is acceptable.** The compiler warning is harmless and makes dependencies explicit.
```

---

### 🔵 Priority 4: Polish & Quality

#### ✅ Update #4.1: Update Before/After Comparison

**Location:** "Before/After Comparison" section (lines ~420-450)

**FIND SECTION:** "❌ INCORRECT (Old Format - Tests Won't Be Discovered):"

**UPDATE TO:**
```markdown
### ❌ INCORRECT (Common Mistakes)

```noir
// ├── Tree with Unicode box characters  ← BREAKS COMPILATION

mod helpers {  ← DON'T GENERATE LOCAL HELPERS FOR CONTRACTS
    use super::*;  ← UNNECESSARY IMPORT

    fn deploy_contract() {  ← WRONG FUNCTION NAME
        let admin = env.create_account();  ← WRONG METHOD NAME
        env.deploy_self("Contract")  ← WRONG METHOD NAME
    }
}

#[test]  ← MISSING unconstrained!
fn test_name() {
    let (env, contract, admin) = helpers::setup();  ← Wrong: not mut, "contract" is keyword
}
```

**Why These Are Wrong:**
1. Unicode box characters (`├`, `│`, `└`) cause Noir compilation errors
2. Local helper modules duplicate shared setup (use `test::utils` instead)
3. `create_account()` and `deploy_self()` do not exist (correct: `create_light_account()`, `deploy()`)
4. Missing `unconstrained` means test won't be discovered by runner
5. `env` should be `mut` when calling methods
6. `contract` is a reserved keyword (use `contract_address` or `{name}_contract_address`)

---

### ✅ CORRECT (Golden Reference Format)

```noir
// PrivateVoting::constructor
// |-- When admin is set  ← ASCII only: pipe and dash
//     `-- It should initialize admin

use crate::{PrivateVoting, test::utils};  ← Import contract and shared utils

#[test]
unconstrained fn test_admin_is_set_initializes_admin() {  ← Has unconstrained
    let (mut env, voting_contract_address, admin) = utils::setup();  ← mut, specific var name

    env.public_context_at(voting_contract_address, |context| {
        let current_admin = context.storage_read(PrivateVoting::storage_layout().admin.slot);
        assert_eq(current_admin, admin);
    });
}
```

**Why This Is Correct:**
1. ✅ ASCII-only tree comments
2. ✅ Imports shared `test::utils`
3. ✅ Has `unconstrained` keyword
4. ✅ Uses `mut env` for method calls
5. ✅ Descriptive variable name (`voting_contract_address`)
6. ✅ Correct API (`storage_layout()`, `storage_read()`)
```

---

#### ✅ Update #4.2: Add Common Errors Section

**Location:** After "Quality Checklist" (after line ~400)

**ADD NEW SECTION:**
```markdown
## Common Errors and Solutions

### Error: "No method named 'create_account' found"

**Cause:** Used `env.create_account()` instead of correct method

**Solution:** Use `env.create_light_account()`

**Fix:**
```diff
- let admin = env.create_account();
+ let admin = env.create_light_account();
```

---

### Error: "No method named 'deploy_self' found"

**Cause:** Used `env.deploy_self()` instead of correct method

**Solution:** Use `env.deploy()`

**Fix:**
```diff
- env.deploy_self("ContractName")
+ env.deploy("ContractName")
```

---

### Error: "Tests not discovered" / "0 tests run"

**Cause:** Missing `unconstrained` keyword on test functions

**Solution:** Add `unconstrained` to every test function

**Fix:**
```diff
  #[test]
- fn test_name() {
+ unconstrained fn test_name() {
```

---

### Error: "cannot borrow `env` as mutable"

**Cause:** `env` not declared as mutable but methods called on it

**Solution:** Add `mut` to binding

**Fix:**
```diff
- let (env, contract_address, admin) = utils::setup();
+ let (mut env, contract_address, admin) = utils::setup();
```

---

### Error: Compilation errors with tree comments

**Cause:** Used Unicode box-drawing characters in comments

**Solution:** Use ASCII-only characters

**Fix:**
```diff
- // ├── When condition
- // │   └── It should outcome
+ // |-- When condition
+ //     `-- It should outcome
```

---

### Error: Test fails with wrong error message

**Cause:** `should_fail_with` doesn't match actual contract error

**Solution:** Run test to discover actual error, then update

**Process:**
1. Note what test expects: `should_fail_with = "cannot reinitialize"`
2. Run test, see actual error: `Got: "Attempted to emit duplicate nullifier"`
3. Update test:
```diff
- #[test(should_fail_with = "cannot reinitialize")]
+ #[test(should_fail_with = "Attempted to emit duplicate nullifier")]
```
```

---

## `/ds:1-treegen` Updates

### No Critical Changes Needed

The tree generator worked correctly - it produced valid `.tree` files with ASCII-only characters.

### Optional Enhancement: Add Error Message Hints

**Location:** After "Tree Construction Rules" section

**ADD OPTIONAL SECTION:**
```markdown
## Error Message Extraction (Optional Enhancement)

When generating trees, optionally extract error messages from contract source to help scaffold generation:

**Pattern to detect:**
```noir
assert(condition, "Error message here");
```

**Store in tree metadata (future):**
```tree
Contract::function
└── When condition fails
    └── It should revert with "Error message here"  // ← Message extracted from source
```

**Benefit:** Scaffold generator can use exact error messages instead of placeholders.

**Not critical:** Can be added later if useful.
```

---

## Validation Process

### After Implementing Updates

1. **Run on PrivateVoting contract:**
   ```bash
   /ds:1-treegen --input src/PrivateVoting.aztec-spec.yaml
   /ds:2-scaffold --tree src/PrivateVoting.tree
   ```

2. **Expected output:**
   - `src/test/utils.nr` with correct API
   - 5 test files: `private_voting_{function}_test.nr`
   - `src/test.nr` with module declarations

3. **Compile:**
   ```bash
   bun run compile
   ```
   **Expected:** No errors (warnings OK)

4. **Run tests:**
   ```bash
   bun run test
   ```
   **Expected:** All tests fail with "TODO: implement" (minimal scaffolds)
   **OR** 16/16 tests pass (if smart scaffolds implemented)

5. **Compare to golden reference:**
   ```bash
   diff -u src/test/utils.nr docs/reference_files/utils.nr
   ```
   **Expected:** Minimal differences (only TODO placeholders vs implementation)

---

## Testing on Other Contracts

After validating with PrivateVoting, test on:

1. **Simple contract** (1-2 functions, no private functions)
   - Verify basic patterns work
   - Check variable naming for short names

2. **Complex contract** (5+ functions, mixed visibility)
   - Verify module organization
   - Check test file naming

3. **Library code** (non-contract Noir code)
   - Verify library template is used
   - No TestEnvironment or contract-specific code

---

## Rollout Plan

### Phase 1: Critical Fixes (Do First)
- Update #1.1: Add "EXACT API" warning
- Update #1.2: Fix example code
- Update #1.3: Add forbidden methods list
- Update #1.4: Add variable naming rules

**Validation:** Commands generate compilable code

---

### Phase 2: Clarity Improvements (Do Second)
- Update #2.1: Add philosophy section
- Update #2.2: Update test generation section
- Update #3.1: Add Aztec patterns reference
- Update #3.2: Update import section

**Validation:** Commands generate idiomatic code matching patterns

---

### Phase 3: Polish (Do Third)
- Update #4.1: Update before/after comparison
- Update #4.2: Add common errors section

**Validation:** Documentation is comprehensive and helpful

---

## Success Metrics

**After all updates:**
- ✅ Commands generate compilable code on first run
- ✅ No "No method named 'X' found" errors
- ✅ Tests use correct TestEnvironment API
- ✅ Variable names follow conventions
- ✅ Tests are discoverable (`unconstrained` present)
- ✅ Output matches golden reference structure

**User experience:**
- ⚡ Reduced from 2 compilation errors → 0 errors
- ⚡ Reduced manual corrections from ~5 → 0
- ⚡ Increased confidence in generated code

---

## Maintenance

### When to Update This Checklist

- **Aztec API changes:** Update patterns if TestEnvironment API evolves
- **New patterns discovered:** Add to reference section
- **Edge cases found:** Document in common errors
- **Additional contracts tested:** Add to validation examples

### Version Control

Track which version of commands corresponds to this checklist:
- Checklist version: 1.0
- Target command version: `/ds:2-scaffold` v2.0 (after updates)
- Last validated: 2025-09-27

---

**End of Checklist**

This checklist provides exact changes needed to make `/ds:2-scaffold` generate correct, compilable test scaffolds that match the golden reference on first attempt.