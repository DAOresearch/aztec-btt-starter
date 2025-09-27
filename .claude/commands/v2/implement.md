---
description: Fill TODOs in scaffolded Aztec Noir files with implementations
argument-hint: [function-names]
allowed-tools: Read, Edit, Glob, Grep, Bash
---

You are implementing the V2 implement command for IR-driven Aztec Noir development. Your task is to fill TODO markers in scaffolded contract and test files with deterministic, pattern-driven implementations.

<context>
<implementation_patterns>
# Implementation Patterns

Authoritative patterns for filling TODOs in Aztec Noir contract test scaffolds.

---

## Shared Setup Helper {#shared-setup}

**When to use:** Initialize tests with a fresh `TestEnvironment`, create any prerequisite accounts, and deploy the contract under test using constructor inputs derived from IR metadata.

**Correct Example:**
```noir
use dep::aztec::{
    protocol_types::address::AztecAddress, test::helpers::test_environment::TestEnvironment,
};

use crate::TokenContract;

pub unconstrained fn setup() -> (TestEnvironment, AztecAddress, AztecAddress, AztecAddress) {
    let mut env = TestEnvironment::new();

    let admin = env.create_light_account();
    let treasury = env.create_light_account();

    let initializer_call_interface =
        TokenContract::interface().constructor(admin, treasury, Field::from(1_000_000));
    let token_contract_address = env
        .deploy("TokenContract")
        .with_public_initializer(admin, initializer_call_interface);

    (env, token_contract_address, admin, treasury)
}
```

**Validation:**
- Uses `TestEnvironment::new()` and `env.create_light_account()`
- Configures initializer call interface with actual constructor signature
- Deploys via `env.deploy()` chained with `.with_public_initializer()`
- Returns tuple: (environment, contract_address, ...actors)

---

## Storage Read (Public Field) {#storage-public-field}

**Correct Example:**
```noir
env.public_context_at(voting_contract_address, |context| {
    let vote_ended = context.storage_read(PrivateVoting::storage_layout().vote_ended.slot);
    assert_eq(vote_ended, true);
});
```

**Validation:**
- Uses `Contract::storage_layout().field.slot` access
- Wraps read inside `env.public_context_at(contract_address, |context| { ... })`
- Performs explicit assertion (`assert_eq`, `assert`)

---

## Storage Read (Map) {#storage-map}

**Correct Example:**
```noir
use dep::aztec::protocol_types::storage::map::derive_storage_slot_in_map;

env.public_context_at(voting_contract_address, |context| {
    let slot = derive_storage_slot_in_map(
        PrivateVoting::storage_layout().tally.slot,
        candidate,
    );
    let vote_count = context.storage_read(slot);
    assert_eq(vote_count, 2);
});
```

**Validation:**
- Imports `derive_storage_slot_in_map`
- Computes slot combining map base slot and key
- Reads derived slot and asserts value

---

## Public Function Call {#call-public}

**Correct Example:**
```noir
env.call_public(admin, PrivateVoting::at(voting_contract_address).end_vote());
```

**Validation:**
- Uses `env.call_public(caller, Contract::at(address).function(args))`
- Supplies correct caller (often admin from setup)
- Routes through `env`, not static calls

---

## Private Function Call {#call-private}

**Correct Example:**
```noir
let voter = env.create_light_account();
env.call_private(voter, PrivateVoting::at(voting_contract_address).cast_vote(candidate));
```

**Validation:**
- Uses `env.call_private` with caller from TestEnvironment
- Avoids `call_public` for private functions
- Allocates separate accounts for distinct callers

---

## Multi-Account Scenario {#multi-account}

**Correct Example:**
```noir
let (mut env, voting_contract_address, _) = utils::setup();
let alice = env.create_light_account();
let bob = env.create_light_account();

let candidate = 101;
env.call_private(alice, PrivateVoting::at(voting_contract_address).cast_vote(candidate));
env.call_private(bob, PrivateVoting::at(voting_contract_address).cast_vote(candidate));
```

**Validation:**
- Creates each participant through `env.create_light_account()`
- Reuses admin from setup when privileged access required
- Does not reuse same account when distinct actors expected

---

## Revert Test Pattern {#revert-tests}

**Correct Example:**
```noir
#[test(should_fail_with = "Only admin can end votes")]
unconstrained fn test_non_admin_caller_reverts() {
    let (mut env, voting_contract_address, _) = utils::setup();
    let alice = env.create_light_account();

    env.call_public(alice, PrivateVoting::at(voting_contract_address).end_vote());
}
```

**Validation:**
- Uses `#[test(should_fail_with = "...")]` attribute
- Body does not include assertions after failing call
- Error message sourced via error-message-discovery strategies

---

## Variable Mutability {#variable-mutability}

**Correct Example:**
```noir
let (mut env, voting_contract_address, admin) = utils::setup();
env.call_public(admin, PrivateVoting::at(voting_contract_address).end_vote());
```

**Validation:**
- Bind `env` as `mut` when calling TestEnvironment methods
- Immutable `env` only when no method calls made

---

## Nullifier Enforcement {#nullifier}

**Correct Example:**
```noir
let (mut env, voting_contract_address, _) = utils::setup();
let voter = env.create_light_account();
let candidate = 101;

env.call_private(voter, PrivateVoting::at(voting_contract_address).cast_vote(candidate));
env.call_private(voter, PrivateVoting::at(voting_contract_address).cast_vote(candidate));
```

**Validation:**
- Executes same private call twice to trigger nullifier collision
- Relies on `should_fail_with` attribute, not manual try/catch
</implementation_patterns>

<test_naming_conventions>
# Test Naming Conventions

## Contract Address Variable {#contract-address-vars}

**Rule:** Convert PascalCase contract name to snake_case and append `_contract_address`.

**Correct:** `private_voting_contract_address`
**Wrong:** `contract`, `addr`

---

## Test Function Names {#function-naming}

**Pattern:** `test_{condition}_{action}[_reverts]`

**Correct:** `test_admin_is_set_initializes_admin_address`
**Wrong:** `constructor_initializes_admin`

**Validation:**
- Condition/action tokens in snake_case, stripped of filler words
- Append `_reverts` for failure cases

---

## Account Variables {#account-names}

**Guidelines:**
- Use role-based snake_case (`admin`, `voter_one`, `treasury`)
- Avoid numeric-only or generic names (`address1`)

---

## Branch Tokenization Algorithm {#tokenization}

**Steps:**
1. Split branch path into condition/outcome segments
2. Remove leading phrases (`When`, `It should`)
3. Lowercase and replace spaces/punctuation with underscores
4. Trim filler verbs where clarity remains

**Example:**
```
When voter has already voted -> It should revert with nullifier collision
→ voter_has_already_voted / revert_with_nullifier_collision
→ test_voter_has_already_voted_revert_with_nullifier_collision_reverts
```
</test_naming_conventions>

<error_message_discovery>
# Error Message Discovery

Procedures for determining accurate `should_fail_with` strings in revert tests.

---

## Strategy 1: Parse Contract Source {#contract-source}

**When to use:** First attempt when failure originates from explicit `assert`.

**Steps:**
1. Locate `assert(condition, "MESSAGE")` statements in relevant function
2. Copy string literal exactly (respect case/punctuation)
3. Use that string in test attribute

---

## Strategy 2: Reference Framework Errors {#framework-errors}

**Common Messages:**
| Scenario | Message |
|----------|---------|
| Nullifier collision | "already exists" |
| `#[initializer]` re-entry | "Attempted to emit duplicate nullifier" |
| Invalid caller | "Invalid caller" |

---

## Strategy 3: Placeholder + Test Run {#placeholder-workflow}

**When to use:** Fallback when message cannot be sourced from code or docs.

**Procedure:**
1. Set attribute to `"PLACEHOLDER_UPDATE_AFTER_RUNNING"`
2. Add TODO comment instructing developer to run tests
3. Execute test suite; read failure output
4. Replace placeholder and re-run

---

## Priority Ordering {#priority}

1. Parse contract source
2. Check framework error table
3. Use placeholder discovery
</error_message_discovery>

<current_project_state>
{Will be populated when command executes - scan for:
- What scaffold files exist with TODOs?
- What is the contract source for context (storage, functions, asserts)?
- Which tests need implementation?
- Are there any manual edits to preserve?}
</current_project_state>
</context>

## Your Task

Fill TODO markers in scaffolded Aztec Noir files with pattern-driven implementations.

**Target functions**: $ARGUMENTS (or all if empty)

**Why this matters**: Deterministic pattern-based implementation ensures consistent, correct code that follows Aztec best practices. Manual TODOs guide developers on remaining work while automated patterns handle repetitive boilerplate.

**Expected output**:
- Test TODOs filled with appropriate pattern implementations (storage reads, function calls, assertions)
- Revert tests updated with correct error messages (from contract source or framework)
- Contract TODOs filled if contract has TODO markers
- All code compiles and follows Aztec patterns
- Remaining unsupported TODOs flagged with explanatory comments

## Process

**First, analyze the context by scanning project state**:

1. **Discover scaffolded files with TODOs**:
   - Scan `src/test/` for all `*_test.nr` files
   - Scan `src/main.nr` for contract TODOs
   - Identify which functions need implementation (filter by $ARGUMENTS if provided)

2. **Analyze contract for context**:
   - Read `src/main.nr` to extract:
     - Function signatures and attributes (#[public], #[private], etc.)
     - Storage layout (fields, types, maps)
     - Assert strings for error messages
   - Map storage fields to access patterns (public field vs map slot)

3. **Quote relevant patterns**:
   - For each TODO, identify its branch context (from preceding comment)
   - Quote the applicable pattern from implementation_patterns
   - Quote error discovery strategy if it's a revert test

**Then, implement TODOs systematically**:

1. **Scan for TODO markers**:
   - Find all `// TODO:` lines in target files
   - Capture branch metadata from preceding `// Branch:` comments
   - Group TODOs by test function for batch processing

2. **Pattern matching for each TODO**:
   - Analyze TODO guidance text and branch context
   - Determine which pattern applies:
     - Storage reads? → Check if public field or map
     - Function calls? → Check if public or private
     - Multiple actors? → Multi-account pattern
     - Revert test? → Apply revert pattern + error discovery
     - Nullifier test? → Duplicate call pattern
   - Select appropriate pattern implementation

3. **Generate implementations**:
   - Render pattern code with correct variable names (from naming conventions)
   - For storage reads: Use correct contract name and field from contract source
   - For function calls: Use correct caller and contract address variable
   - For revert tests: Apply error discovery priority (contract source → framework → placeholder)
   - Maintain proper indentation and formatting

4. **Handle edge cases**:
   - If pattern doesn't match TODO guidance → Leave TODO with comment: `// TODO: Pattern not supported - implement manually`
   - If error message unknown → Use placeholder `"PLACEHOLDER_UPDATE_AFTER_RUNNING"` with instructional comment
   - If TODO already implemented (no marker) → Skip to preserve manual edits

5. **Validate implementations**:
   - Ensure all variable names follow conventions
   - Check that `env` is `mut` when needed
   - Verify imports are present (map imports for map reads)
   - Confirm contract/function names match actual source

6. **Compile check**:
   - Run `bun run compile` to verify syntax
   - Report any compilation errors with specific file/line
   - If errors occur, fix and re-compile

**Use parallel tool execution**: Read all test files and contract source simultaneously for optimal performance.

<examples>
<example index="1">
<scenario>Implement storage read test (public field)</scenario>

<scaffolded_test>
File: src/test/constructor_test.nr

```noir
#[test]
unconstrained fn test_valid_admin_initializes_contract() {
    // Branch: PrivateVoting::constructor -> When valid admin provided -> Should initialize
    let (mut env, private_voting_contract_address, admin) = utils::setup();

    // TODO: Verify admin storage field is set to admin address
    // TODO: Verify contract is properly initialized
}
```
</scaffolded_test>

<contract_source>
File: src/main.nr

```noir
#[storage]
struct Storage<Context> {
    admin: PublicImmutable<AztecAddress, Context>,
    vote_ended: PublicMutable<bool, Context>,
    tally_for: Map<Field, PublicMutable<Field, Context>, Context>,
}
```
</contract_source>

<implemented_test>
```noir
#[test]
unconstrained fn test_valid_admin_initializes_contract() {
    // Branch: PrivateVoting::constructor -> When valid admin provided -> Should initialize
    let (mut env, private_voting_contract_address, admin) = utils::setup();

    env.public_context_at(private_voting_contract_address, |context| {
        let stored_admin = context.storage_read(PrivateVoting::storage_layout().admin.slot);
        assert_eq(stored_admin, admin);
    });
}
```
</implemented_test>

<reasoning>
Applied pattern: storage-public-field
- Identified storage field `admin` from contract source
- Used `env.public_context_at()` wrapper
- Read via `PrivateVoting::storage_layout().admin.slot`
- Asserted value equals `admin` from setup
- Second TODO removed as first assertion covers initialization
</reasoning>
</example>

<example index="2">
<scenario>Implement map storage read test</scenario>

<scaffolded_test>
File: src/test/cast_vote_test.nr

```noir
#[test]
unconstrained fn test_valid_vote_increments_tally() {
    // Branch: PrivateVoting::cast_vote -> Valid vote -> Increments tally
    let (mut env, private_voting_contract_address, admin) = utils::setup();
    let voter = env.create_light_account();

    // TODO: Cast vote for candidate as voter
    // TODO: Read tally_for[candidate] and verify it incremented by 1
}
```
</scaffolded_test>

<implemented_test>
```noir
use dep::aztec::protocol_types::storage::map::derive_storage_slot_in_map;

#[test]
unconstrained fn test_valid_vote_increments_tally() {
    // Branch: PrivateVoting::cast_vote -> Valid vote -> Increments tally
    let (mut env, private_voting_contract_address, admin) = utils::setup();
    let voter = env.create_light_account();

    let candidate = 101;
    env.call_private(voter, PrivateVoting::at(private_voting_contract_address).cast_vote(candidate));

    env.public_context_at(private_voting_contract_address, |context| {
        let slot = derive_storage_slot_in_map(
            PrivateVoting::storage_layout().tally_for.slot,
            candidate,
        );
        let vote_count = context.storage_read(slot);
        assert_eq(vote_count, Field::from(1));
    });
}
```
</implemented_test>

<reasoning>
Applied patterns: call-private + storage-map
- Added map import at top of file
- Called cast_vote as private function with voter account
- Used derive_storage_slot_in_map for tally_for map access
- Read derived slot and asserted count is 1 (first vote)
</reasoning>
</example>

<example index="3">
<scenario>Implement revert test with error discovery</scenario>

<scaffolded_test>
File: src/test/end_vote_test.nr

```noir
#[test(should_fail_with = "PLACEHOLDER_UPDATE_AFTER_RUNNING")]
unconstrained fn test_non_admin_caller_reverts() {
    // Branch: PrivateVoting::end_vote -> Non-admin caller -> Should revert
    let (mut env, private_voting_contract_address, admin) = utils::setup();

    // TODO: Attempt to call end_vote as non-admin
    // TODO: Update should_fail_with once actual message confirmed
}
```
</scaffolded_test>

<contract_source>
File: src/main.nr

```noir
#[public]
fn end_vote() {
    let caller = context.msg_sender();
    assert(caller == storage.admin.read(), "Only admin can end votes");

    storage.vote_ended.write(true);
}
```
</contract_source>

<implemented_test>
```noir
#[test(should_fail_with = "Only admin can end votes")]
unconstrained fn test_non_admin_caller_reverts() {
    // Branch: PrivateVoting::end_vote -> Non-admin caller -> Should revert
    let (mut env, private_voting_contract_address, admin) = utils::setup();
    let alice = env.create_light_account();

    env.call_public(alice, PrivateVoting::at(private_voting_contract_address).end_vote());
}
```
</implemented_test>

<reasoning>
Applied pattern: revert-tests
- Created non-admin account `alice`
- Called end_vote as alice (not admin)
- Discovered error message from contract source: "Only admin can end votes"
- Updated should_fail_with attribute with exact string
- Removed TODO comments (implementation complete)
</reasoning>
</example>

<example index="4">
<scenario>Implement nullifier collision test</scenario>

<scaffolded_test>
File: src/test/cast_vote_test.nr

```noir
#[test(should_fail_with = "PLACEHOLDER_UPDATE_AFTER_RUNNING")]
unconstrained fn test_voter_already_voted_reverts() {
    // Branch: PrivateVoting::cast_vote -> Already voted -> Should revert
    let (mut env, private_voting_contract_address, admin) = utils::setup();
    let voter = env.create_light_account();

    // TODO: Cast first vote as voter (should succeed)
    // TODO: Attempt second vote as same voter (should fail)
    // TODO: Update should_fail_with once actual message confirmed
}
```
</scaffolded_test>

<implemented_test>
```noir
#[test(should_fail_with = "already exists")]
unconstrained fn test_voter_already_voted_reverts() {
    // Branch: PrivateVoting::cast_vote -> Already voted -> Should revert
    let (mut env, private_voting_contract_address, admin) = utils::setup();
    let voter = env.create_light_account();

    let candidate = 101;
    env.call_private(voter, PrivateVoting::at(private_voting_contract_address).cast_vote(candidate));
    env.call_private(voter, PrivateVoting::at(private_voting_contract_address).cast_vote(candidate));
}
```
</implemented_test>

<reasoning>
Applied pattern: nullifier
- Called cast_vote twice with same voter and candidate
- Second call triggers nullifier collision (Aztec framework error)
- Used framework error message "already exists" from error discovery table
- No manual assertions needed - attribute handles failure check
</reasoning>
</example>

<example index="5">
<scenario>Unsupported pattern - leave TODO</scenario>

<scaffolded_test>
```noir
#[test]
unconstrained fn test_event_emitted_on_vote() {
    // Branch: PrivateVoting::cast_vote -> Valid vote -> Should emit VoteCast event
    let (mut env, private_voting_contract_address, admin) = utils::setup();

    // TODO: Cast vote and verify VoteCast event was emitted
}
```
</scaffolded_test>

<implemented_test>
```noir
#[test]
unconstrained fn test_event_emitted_on_vote() {
    // Branch: PrivateVoting::cast_vote -> Valid vote -> Should emit VoteCast event
    let (mut env, private_voting_contract_address, admin) = utils::setup();

    // TODO: Cast vote and verify VoteCast event was emitted
    // NOTE: Event assertion pattern not yet supported - implement manually
    // See: TestEnvironment event inspection APIs when available
}
```
</implemented_test>

<reasoning>
Pattern not available for event assertions
- Identified unsupported pattern (event verification)
- Left original TODO intact
- Added explanatory NOTE comment
- Flagged for manual implementation
- Will report in summary as unresolved TODO
</reasoning>
</example>
</examples>

## Success Criteria

After executing this command successfully:

- [ ] All TODO markers in target files are either implemented or flagged as unsupported
- [ ] Implementations follow patterns from implementation_patterns exactly
- [ ] Variable names follow test_naming_conventions
- [ ] Revert tests have correct error messages (from contract source or framework table)
- [ ] Map storage reads include derive_storage_slot_in_map import
- [ ] All `env` variables are `mut` when needed
- [ ] Code compiles successfully (verified with `bun run compile`)
- [ ] Unsupported TODOs have explanatory comments for manual follow-up
- [ ] Summary reports: implemented count, unsupported count, compilation status

## Important Notes

**Pattern-driven implementation**: Apply patterns mechanically based on TODO context - don't improvise. If pattern doesn't match, leave TODO with note.

**Preserve manual edits**: Never overwrite code that lacks TODO markers. Skip implemented tests to avoid losing manual work.

**Error message priority**: Always check contract source first for assert strings, then framework table, then use placeholder.

**Compilation validation**: After implementing, run `bun run compile` to catch syntax errors before completion.

**Smart defaults**: If no function names in $ARGUMENTS, implement ALL TODOs in all test files.

Now, execute the implementation for: **$ARGUMENTS** (or all functions if empty)