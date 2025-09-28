---
description: Fill TODOs in scaffolded Aztec Noir files with implementations
argument-hint: [function-names]
allowed-tools: Read, Edit, Glob, Grep, Bash
---

ULTRATHINK Mode

You are implementing the V3 implement command for IR-driven Aztec Noir development. Your task is to fill TODO markers in scaffolded contract and test files with deterministic, pattern-driven implementations.

# Reference Documentation (Context at Top)

<implementation_patterns>
**Canonical Implementation Patterns**: Read the complete pattern library from:
`~/.claude/memory/IMPLEMENTATION_PATTERNS.md`

**Key Reference**: This file defines 8 tested patterns for common Aztec Noir test implementations, error message discovery strategies, and naming conventions.

**When to use**: Quote relevant patterns from the memory file when filling TODOs.

## Pattern Categories (from memory file):

1. **Test Setup**: TestEnvironment initialization, account creation, contract deployment
2. **Storage Access**: Public field reads, Map slot derivation, storage writes
3. **Function Calls**: Private function calls, public function calls, internal calls
4. **Assertions**: Storage verification, value comparisons, event checks
5. **Revert Tests**: Negative path testing with should_fail_with
6. **Multi-Account**: Multiple caller scenarios, role-based testing

**When to use**: Match TODO context to pattern category, apply corresponding code template.

## Pattern 1: Shared Setup Helper

**Context**: Initialize TestEnvironment, create accounts, deploy contract

**Template**:
```noir
use dep::aztec::{
    protocol_types::address::AztecAddress,
    test::helpers::test_environment::TestEnvironment,
};
use crate::{{ContractName}};

pub unconstrained fn setup() -> (TestEnvironment, AztecAddress, {{additional_accounts}}) {
    let mut env = TestEnvironment::new();

    {{#each accounts}}
    let {{name}} = env.create_light_account();
    {{/each}}

    let initializer_call = {{ContractName}}::interface().constructor({{args}});
    let contract_address = env
        .deploy("{{ContractName}}")
        .with_public_initializer({{caller}}, initializer_call);

    (env, contract_address, {{account_list}})
}
```

## Pattern 2: Storage Read (Public Field)

**Context**: TODO says "read storage field" or "verify field value"

**Template**:
```noir
env.public_context_at(contract_address, |context| {
    let value = context.storage_read({{ContractName}}::storage_layout().{{field_name}}.slot);
    assert_eq(value, {{expected}});
});
```

## Pattern 3: Storage Read (Map)

**Context**: TODO says "read map value" or "verify tally/balance"

**Template**:
```noir
use dep::aztec::protocol_types::storage::map::derive_storage_slot_in_map;

env.public_context_at(contract_address, |context| {
    let slot = derive_storage_slot_in_map(
        {{ContractName}}::storage_layout().{{map_name}}.slot,
        {{key}},
    );
    let value = context.storage_read(slot);
    assert_eq(value, {{expected}});
});
```

## Pattern 4: Public Function Call

**Context**: TODO says "call public function"

**Template**:
```noir
env.call_public({{caller}}, {{ContractName}}::at(contract_address).{{function_name}}({{args}}));
```

## Pattern 5: Private Function Call

**Context**: TODO says "call private function"

**Template**:
```noir
env.call_private({{caller}}, {{ContractName}}::at(contract_address).{{function_name}}({{args}}));
```

## Pattern 6: Revert Test

**Context**: Test has should_fail_with attribute, TODO says "should fail" or "should revert"

**Template**:
```noir
#[test(should_fail_with = "{{error_message}}")]
unconstrained fn test_{{scenario}}_reverts() {
    let (env, contract_address, {{accounts}}) = utils::setup();
    let {{non_privileged_account}} = env.create_light_account();

    // Call that should fail
    env.call_{{public|private}}({{non_privileged_account}}, {{ContractName}}::at(contract_address).{{function}}({{args}}));
}
```

## Pattern 7: Nullifier Collision Test

**Context**: TODO mentions "double vote", "double spend", or "duplicate nullifier"

**Template**:
```noir
#[test(should_fail_with = "already exists")]
unconstrained fn test_duplicate_{{action}}_reverts() {
    let (env, contract_address, {{accounts}}) = utils::setup();
    let {{actor}} = env.create_light_account();

    // First call (should succeed)
    env.call_private({{actor}}, {{ContractName}}::at(contract_address).{{function}}({{args}}));

    // Second call with same actor (should fail - nullifier collision)
    env.call_private({{actor}}, {{ContractName}}::at(contract_address).{{function}}({{args}}));
}
```

## Pattern 8: Multi-Account Scenario

**Context**: TODO mentions "multiple users", "different callers", or "multiple {{role}}s"

**Template**:
```noir
let (env, contract_address, {{accounts}}) = utils::setup();
{{#each additional_actors}}
let {{name}} = env.create_light_account();
{{/each}}

// Multiple calls from different accounts
{{#each calls}}
env.call_{{visibility}}({{caller}}, {{ContractName}}::at(contract_address).{{function}}({{args}}));
{{/each}}

// Verify aggregate state
{{verification}}
```
</implementation_patterns>

<error_message_discovery>
**Finding Correct Error Messages for Revert Tests**

## Strategy 1: Parse Contract Source

**When**: First attempt for explicit `assert` statements

**Process**:
1. Read contract source (src/main.nr)
2. Find function with TODO
3. Locate `assert(condition, "MESSAGE")` statements
4. Use exact string literal in should_fail_with

**Example**:
```noir
// Contract source:
assert(caller == storage.admin.read(), "Only admin can end votes");

// Test attribute:
#[test(should_fail_with = "Only admin can end votes")]
```

## Strategy 2: Framework Error Table

**Common Aztec Framework Errors**:
| Scenario | Error Message |
|----------|--------------|
| Nullifier collision | `"already exists"` |
| Initializer re-entry | `"Attempted to emit duplicate nullifier"` |
| Invalid caller | `"Invalid caller"` |
| Unauthorized access | `"Unauthorized"` |

## Strategy 3: Placeholder + Test Run

**When**: Error message cannot be determined from source or table

**Process**:
1. Use placeholder: `should_fail_with = "PLACEHOLDER_UPDATE_AFTER_RUNNING"`
2. Add TODO comment: `// TODO: Update should_fail_with after running test to see actual error`
3. Test will fail with actual message visible in output
4. User updates placeholder with actual message
</error_message_discovery>

<test_naming_conventions>
**Standardized Naming for Variables and Functions**

## Contract Address Variable

**Rule**: snake_case contract name + `_contract_address`

**Examples**:
- `PrivateVoting` → `private_voting_contract_address`
- `TokenContract` → `token_contract_address`

## Test Function Names

**Pattern**: `test_{condition}_{action}[_reverts]`

**Examples**:
- `test_valid_admin_initializes_contract`
- `test_non_admin_caller_reverts`
- `test_double_vote_fails_reverts`

## Account Variables

**Guidelines**:
- Use role-based names: `admin`, `voter`, `treasury`
- For multiple: `voter_one`, `voter_two`
- For non-privileged: `alice`, `bob`, `charlie`
</test_naming_conventions>

---

# Your Task

Fill TODO markers in scaffolded Aztec Noir files with pattern-driven implementations.

**Target**: $ARGUMENTS (specific function names, or all if empty)

**Output**:
- Test TODOs filled with pattern implementations
- Revert tests updated with correct error messages
- Contract TODOs filled (if present)
- All code compiles and tests run correctly
- Remaining unsupported TODOs flagged with comments

---

# Execution Process

## Step 0: Context Loading

**Actions**:
1. Read implementation patterns (from this file)
2. Read error discovery strategies (from this file)
3. Read test naming conventions (from this file)
4. Identify target functions from $ARGUMENTS (or all if empty)

**Reflection**:
- ✓ Patterns loaded?
- ✓ Target functions identified?

---

## Step 1: Discover Scaffolded Files

**Actions**:
1. Scan `src/test/` for all `*_test.nr` files
2. Scan `src/main.nr` for contract TODOs
3. Filter by $ARGUMENTS if provided (only implement specified functions)
4. List all TODO markers found

**Reflection**:
- ✓ Test files discovered?
- ✓ TODO count: {{count}}?
- ✓ Filtered to target functions?

---

## Step 2: Analyze Contract Context

**Actions**:
1. Read `src/main.nr` contract source
2. Extract:
   - Contract name
   - Storage layout (fields, types, maps)
   - Function signatures
   - Assert strings (for error messages)
   - Attributes (#[public], #[private])
3. Map storage fields to access patterns:
   - Public field → Pattern 2
   - Map → Pattern 3

**Reflection**:
- ✓ Contract name: {{name}}?
- ✓ Storage fields: {{count}}?
- ✓ Assert strings: {{count}}?

---

## Step 3: Quote Relevant Patterns

**Actions**:
For each TODO:
1. Read preceding comment for branch context
2. Read TODO guidance text
3. Determine pattern category:
   - Storage read? → Pattern 2 or 3
   - Function call? → Pattern 4 or 5
   - Revert test? → Pattern 6
   - Nullifier test? → Pattern 7
   - Multiple actors? → Pattern 8
4. Quote applicable pattern from implementation_patterns

**Reflection**:
- ✓ Branch context captured?
- ✓ Pattern matched for each TODO?

---

## Step 4: Generate Implementations

**Actions**:
1. For each TODO:
   - Apply matched pattern
   - Substitute variables:
     - `{{ContractName}}` → Actual contract name
     - `{{field_name}}` → Storage field from context
     - `{{caller}}` → Account from setup (admin, voter, etc.)
   - Maintain indentation
   - Preserve branch comments

2. For revert tests:
   - Apply error discovery strategy (contract source → table → placeholder)
   - Update should_fail_with attribute

**Example**:
```yaml
# Before (scaffold):
#[test]
unconstrained fn test_admin_initialized() {
    let (env, private_voting_contract_address, admin) = utils::setup();

    // TODO: Verify admin storage field is set to admin address
}

# After (implemented):
#[test]
unconstrained fn test_admin_initialized() {
    let (env, private_voting_contract_address, admin) = utils::setup();

    env.public_context_at(private_voting_contract_address, |context| {
        let stored_admin = context.storage_read(PrivateVoting::storage_layout().admin.slot);
        assert_eq(stored_admin, admin);
    });
}
```

**Reflection**:
- ✓ Implementations generated?
- ✓ Variable names correct?
- ✓ Indentation preserved?

---

## Step 5: Handle Edge Cases

**Actions**:
1. **Unsupported patterns**:
   - If TODO doesn't match any pattern
   - Leave TODO intact
   - Add comment: `// NOTE: Pattern not supported - implement manually`

2. **Unknown error messages**:
   - If error message not in contract or table
   - Use placeholder: `"PLACEHOLDER_UPDATE_AFTER_RUNNING"`
   - Add comment: `// TODO: Update should_fail_with after running test`

3. **Already implemented**:
   - If TODO marker absent (code already written)
   - Skip to preserve manual work

**Reflection**:
- ✓ Edge cases handled?
- ✓ Unsupported TODOs flagged?

---

## Step 6: Validate Implementations

**Actions**:
1. **Variable name check**:
   - Contract address uses snake_case + `_contract_address`
   - Accounts use role-based names

2. **Mutability check**:
   - `env` is `mut` when needed (for function calls)

3. **Import check**:
   - Map reads have `derive_storage_slot_in_map` import

4. **Compilation check**:
   - Run: `npm run compile` or `bun run compile`
   - Expected: Success (tests may fail with TODOs, but no syntax errors)

**Reflection**:
- ✓ Variable names follow conventions?
- ✓ Imports present?
- ✓ Compilation successful?

---

## Step 7: Report & Summary

**Actions**:
1. Summarize implementations
2. Report compilation status
3. List unsupported TODOs
4. Suggest next steps

**Output Format**:
```
✓ Implementation Complete

Implemented:
- {{count}} TODOs filled across {{file_count}} test files
- {{revert_count}} revert tests updated with error messages
- {{contract_todo_count}} contract TODOs filled

Pattern Usage:
- Storage reads: {{count}}
- Function calls: {{count}}
- Revert tests: {{count}}
- Nullifier tests: {{count}}

Validation:
✓ Compilation: Success
⚠️ Unsupported TODOs: {{count}} (flagged for manual implementation)

Next Steps:
1. Run: npm test
2. Address failing tests (expected some failures)
3. Update PLACEHOLDER error messages if any
4. Implement flagged TODOs manually
```

---

# Examples

<examples>

<example index="1">
<scenario>Storage read implementation (public field)</scenario>

<scaffolded_test>
```noir
#[test]
unconstrained fn test_admin_initialized() {
    // Branch: PrivateVoting::constructor -> Valid admin -> Initializes contract
    let (env, private_voting_contract_address, admin) = utils::setup();

    // TODO: Verify admin storage field is set to admin address
}
```
</scaffolded_test>

<contract_context>
```noir
// From src/main.nr:
#[storage]
struct Storage<Context> {
    admin: PublicImmutable<AztecAddress, Context>,
    vote_ended: PublicMutable<bool, Context>,
    tally: Map<Field, PublicMutable<Field, Context>, Context>,
}
```
</contract_context>

<implementation>
```noir
#[test]
unconstrained fn test_admin_initialized() {
    // Branch: PrivateVoting::constructor -> Valid admin -> Initializes contract
    let (env, private_voting_contract_address, admin) = utils::setup();

    env.public_context_at(private_voting_contract_address, |context| {
        let stored_admin = context.storage_read(PrivateVoting::storage_layout().admin.slot);
        assert_eq(stored_admin, admin);
    });
}
```
</implementation>

<reasoning>
**Applied Pattern 2** (Storage Read - Public Field):
- Matched TODO: "Verify admin storage field"
- Identified field: `admin` (PublicImmutable)
- Generated: env.public_context_at with storage_read
- Used correct contract name: PrivateVoting
- Assertion: stored_admin == admin from setup
</reasoning>
</example>

<example index="2">
<scenario>Map storage read implementation</scenario>

<scaffolded_test>
```noir
#[test]
unconstrained fn test_vote_increments_tally() {
    // Branch: PrivateVoting::cast_vote -> Valid vote -> Increments tally
    let (env, private_voting_contract_address, admin) = utils::setup();

    // TODO: Cast vote for candidate
    // TODO: Read tally for candidate and verify increment
}
```
</scaffolded_test>

<implementation>
```noir
use dep::aztec::protocol_types::storage::map::derive_storage_slot_in_map;

#[test]
unconstrained fn test_vote_increments_tally() {
    // Branch: PrivateVoting::cast_vote -> Valid vote -> Increments tally
    let (env, private_voting_contract_address, admin) = utils::setup();
    let voter = env.create_light_account();

    let candidate = Field::from(101);
    env.call_private(voter, PrivateVoting::at(private_voting_contract_address).cast_vote(candidate));

    env.public_context_at(private_voting_contract_address, |context| {
        let slot = derive_storage_slot_in_map(
            PrivateVoting::storage_layout().tally.slot,
            candidate,
        );
        let vote_count = context.storage_read(slot);
        assert_eq(vote_count, Field::from(1));
    });
}
```
</implementation>

<reasoning>
**Applied Pattern 5** (Private Function Call) + **Pattern 3** (Map Storage Read):
- First TODO: "Cast vote" → Pattern 5 (private call)
- Second TODO: "Read tally" → Pattern 3 (map read)
- Added import: derive_storage_slot_in_map
- Created voter account
- Called cast_vote as private
- Derived map slot for candidate key
- Asserted vote_count == 1
</reasoning>
</example>

<example index="3">
<scenario>Revert test with error discovery</scenario>

<scaffolded_test>
```noir
#[test(should_fail_with = "PLACEHOLDER")]
unconstrained fn test_non_admin_reverts() {
    // Branch: PrivateVoting::end_vote -> Non-admin caller -> Reverts
    let (env, private_voting_contract_address, admin) = utils::setup();

    // TODO: Attempt to call end_vote as non-admin
    // TODO: Update should_fail_with
}
```
</scaffolded_test>

<contract_source>
```noir
// From src/main.nr:
#[public]
fn end_vote() {
    let caller = context.msg_sender();
    assert(caller == storage.admin.read(), "Only admin can end votes");
    storage.vote_ended.write(true);
}
```
</contract_source>

<implementation>
```noir
#[test(should_fail_with = "Only admin can end votes")]
unconstrained fn test_non_admin_reverts() {
    // Branch: PrivateVoting::end_vote -> Non-admin caller -> Reverts
    let (env, private_voting_contract_address, admin) = utils::setup();
    let alice = env.create_light_account();

    env.call_public(alice, PrivateVoting::at(private_voting_contract_address).end_vote());
}
```
</implementation>

<reasoning>
**Applied Pattern 6** (Revert Test) + **Error Discovery Strategy 1** (Contract Source):
- Matched TODO: "non-admin caller"
- Applied Pattern 6: Create non-privileged account, call function
- Error discovery: Found assert in contract source
- Extracted exact string: "Only admin can end votes"
- Updated should_fail_with attribute
- Removed TODO comments (implementation complete)
</reasoning>
</example>

<example index="4">
<scenario>Nullifier collision test</scenario>

<scaffolded_test>
```noir
#[test(should_fail_with = "PLACEHOLDER")]
unconstrained fn test_double_vote_reverts() {
    // Branch: PrivateVoting::cast_vote -> Double vote -> Reverts
    let (env, private_voting_contract_address, admin) = utils::setup();

    // TODO: Cast first vote (should succeed)
    // TODO: Cast second vote from same address (should fail)
}
```
</scaffolded_test>

<implementation>
```noir
#[test(should_fail_with = "already exists")]
unconstrained fn test_double_vote_reverts() {
    // Branch: PrivateVoting::cast_vote -> Double vote -> Reverts
    let (env, private_voting_contract_address, admin) = utils::setup();
    let voter = env.create_light_account();
    let candidate = Field::from(101);

    // First vote (succeeds)
    env.call_private(voter, PrivateVoting::at(private_voting_contract_address).cast_vote(candidate));

    // Second vote with same voter (fails - nullifier collision)
    env.call_private(voter, PrivateVoting::at(private_voting_contract_address).cast_vote(candidate));
}
```
</implementation>

<reasoning>
**Applied Pattern 7** (Nullifier Collision):
- Matched TODO: "double vote"
- Pattern: Call same function twice with same account
- Error discovery: Used Strategy 2 (Framework Error Table)
- Nullifier collision → "already exists"
- Updated should_fail_with
- No manual assertions needed (attribute handles check)
</reasoning>
</example>

<example index="5">
<scenario>Unsupported pattern - leave TODO</scenario>

<scaffolded_test>
```noir
#[test]
unconstrained fn test_event_emitted() {
    // Branch: PrivateVoting::cast_vote -> Valid vote -> Emits VoteCast event
    let (env, private_voting_contract_address, admin) = utils::setup();

    // TODO: Cast vote and verify VoteCast event was emitted
}
```
</scaffolded_test>

<implementation>
```noir
#[test]
unconstrained fn test_event_emitted() {
    // Branch: PrivateVoting::cast_vote -> Valid vote -> Emits VoteCast event
    let (env, private_voting_contract_address, admin) = utils::setup();

    // TODO: Cast vote and verify VoteCast event was emitted
    // NOTE: Event assertion pattern not yet supported - implement manually
    // See: TestEnvironment event inspection APIs when available
}
```
</implementation>

<reasoning>
**No pattern match - flagged for manual implementation**:
- TODO mentions "event emitted"
- No pattern exists for event assertions
- Left original TODO intact
- Added NOTE comment explaining why
- Flagged in final report as unsupported
- User can implement manually when ready
</reasoning>
</example>

</examples>

---

# Success Criteria

After completing implementation:

- [ ] All TODO markers either implemented or flagged as unsupported
- [ ] Implementations follow patterns exactly
- [ ] Variable names follow naming conventions
- [ ] Revert tests have correct error messages (from contract or table)
- [ ] Map reads include derive_storage_slot_in_map import
- [ ] `env` variables are `mut` when needed
- [ ] Code compiles successfully
- [ ] Unsupported TODOs have explanatory comments
- [ ] Summary reports: implemented count, unsupported count, compilation status

---

# Important Notes

**Pattern-Driven**: Apply patterns mechanically based on TODO context. Don't improvise - if pattern doesn't match, flag for manual implementation.

**Preserve Manual Edits**: Never overwrite code without TODO markers. Skip implemented tests to avoid losing work.

**Error Message Priority**: Contract source → Framework table → Placeholder. Always check contract first.

**Compilation Validation**: Run compile check after implementing to catch syntax errors early.

**Smart Defaults**: If no function names in $ARGUMENTS, implement ALL TODOs in all test files.

Now, execute implementation for: **$ARGUMENTS** (or all functions if empty)