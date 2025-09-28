# Agent Response Format Standard

All agents MUST use this **consistent structure** for responses. The structure is the same, but the content of each section varies by agent type.

## Consistent Structure (All Agents)

```markdown
---
AGENT: {agent-name}
STATUS: {SUCCESS|ERROR|WARNING}
VERSION: {aztec-version}  # e.g., "v2.0.2" (omit for yaml-validator)
TIMESTAMP: {iso-8601-timestamp}
---

## Summary

{1-2 sentence summary of result}

---

## Primary Output

{Agent-specific output - format varies by agent}

---

## Metadata

**Paths Referenced**:
- `{path1}` - {description}

**Contracts Analyzed**: {count}
{Other agent-specific metadata}

---

## Recommendations

1. {Specific actionable recommendation}
2. {Specific actionable recommendation}

---

## Next Steps

1. {Clear next action}
2. {Clear next action}

---

## References

**Primary**:
- `{path}` - {description}

**Supporting**:
- `{path}` - {description}

---

{OPTIONAL: Errors/Warnings if STATUS != SUCCESS}

## Errors

1. **{Error}**: {description}
   - **Fix**: {how to resolve}
```

---

## Content Variations by Agent

### contract-matcher

**Primary Output Section**:
- List of 3-5 ranked contracts with similarity scores
- Each entry: path, LOC, tier, matching reasons, key patterns

**Real Example**:
```markdown
## Primary Output

### Match 1: private_voting_contract (Score: 95/100) ⭐

**Path**: `$APP_CONTRACTS/private_voting_contract/src/main.nr`
**LOC**: 81
**Tier**: 2 (Medium)

**Why it matches**:
- Both use nullifiers for replay protection
- Similar Map<Field, PublicMutable<Field>> for tallying
- Hybrid private/public pattern
- Admin + user role structure

**Key patterns**:
- `cast_vote`: private → enqueue public pattern
- `add_to_tally_public`: #[public] #[internal] callback
- `Map<Field, PublicMutable<Field, Context>, Context>` for vote tallies
```

---

### pattern-finder

**Primary Output Section**:
- Pattern name + description
- Tier 0 (docs) authoritative example with code
- 2-3 production examples with code
- Usage guidance specific to Aztec patterns

**Real Example**:
```markdown
## Primary Output

### Pattern: Nullifier-Based Replay Protection

#### Tier 0 Reference (docs_example_contract)

**File**: `$DOCS_CONTRACT/src/main.nr` (lines 145-152)

**Code**:
```noir
#[private]
fn increase_legendary_points(
    owner: AztecAddress,
    points: u8
) {
    let mut card = storage.legendary_card.get_note();
    card.points += points;

    // Nullifier prevents double-increment
    storage.legendary_card.replace(&mut card);
}
```

**Why this pattern**: `replace()` internally calls `remove()` which emits nullifier

#### Production Example: private_voting_contract

**File**: `$APP_CONTRACTS/private_voting_contract/src/main.nr` (lines 45-58)

**Code**:
```noir
#[private]
fn cast_vote(candidate: Field) {
    let secret = context.msg_sender_secret();
    let nullifier = compute_nullifier(secret, candidate);

    // Explicit nullifier emission prevents double-voting
    context.push_nullifier(nullifier);

    // Enqueue public tally update
    PrivateVoting::at(context.this_address())
        .add_to_tally_public(candidate)
        .enqueue(&mut context);
}
```

**Pattern difference**: Voting uses explicit `push_nullifier()`, docs uses implicit via `replace()`

### Usage Guidance

**When to use**:
- Preventing double-spend in token transfers
- Preventing double-vote in governance
- Consuming notes (any `remove()` or `replace()` operation)

**Aztec-specific considerations**:
- Nullifier is derived from note hash + secret
- Automatically checked by protocol for uniqueness
- Nullifier tree commitment happens at execution
```

---

### exemplar-selector

**Primary Output Section**:
- Complexity analysis (function count, storage, privacy mode)
- Tier assignment with rationale
- Ordered reading list with specific line ranges
- Focus areas per contract

**Real Example**:
```markdown
## Primary Output

### Complexity Analysis

**Function Count**: 5
**Storage**: 3 public fields (PublicMutable, Map), 0 private
**Privacy Mode**: Hybrid (private cast_vote → public tally)
**Roles**: 2 (Admin, Voter)
**Domain**: Voting/Governance

**Tier Assignment**: Tier 2 (Medium Complexity)

---

### Required Reading (Priority Order)

#### 1. Tier 0 - docs_example_contract ⭐ **READ FIRST**

**Path**: `$DOCS_CONTRACT/src/main.nr`
**Lines to focus**: 1-212 (complete read)

**Focus on**:
- Lines 20-35: Storage initialization (#[storage_no_init] pattern)
- Lines 80-95: Map usage (profiles: Map<AztecAddress, PrivateMutable<...>>)
- Lines 145-160: Note replacement pattern (nullifier emission)
- Lines 180-195: Unconstrained getters (#[utility])

---

#### 2. Tier 2 - private_voting_contract

**Path**: `$APP_CONTRACTS/private_voting_contract/src/main.nr`
**Lines**: 1-81 (complete file)

**Focus on**:
- Lines 10-18: Storage (admin, vote_ended, tally_for Map)
- Lines 25-32: Constructor (#[public] #[initializer])
- Lines 45-58: cast_vote (private with nullifier + enqueue)
- Lines 60-65: add_to_tally_public (#[public] #[internal])
- Lines 70-75: end_vote (admin-only access control)

**Test Patterns**:
- `$APP_CONTRACTS/private_voting_contract/src/test/first.nr`
- `$APP_CONTRACTS/private_voting_contract/src/test/utils.nr`

---

#### 3. Pattern-Specific: Access Control

**Path**: `$APP_CONTRACTS/token_contract/src/main.nr`
**Lines**: 350-365 (admin check pattern)

**Why**: If you need minter roles or complex access control
```

---

### contract-analyzer

**Primary Output Section**:
- Contract metadata (name, LOC, tier)
- Complete storage breakdown
- All functions with signatures and attributes
- Inferred roles
- Patterns detected
- Unknowns that need clarification

**Real Example**:
```markdown
## Primary Output

### Contract Metadata

**Name**: `PrivateVoting`
**Path**: `$APP_CONTRACTS/private_voting_contract/src/main.nr`
**LOC**: 81
**Tier**: 2 (Medium)
**Structure**: Single-file

---

### Storage (3 fields)

#### Public Storage
1. **admin**: `PublicImmutable<AztecAddress, Context>`
   - Purpose: Store admin address (set once at deployment)
   - Access: Read by end_vote for authorization

2. **vote_ended**: `PublicMutable<bool, Context>`
   - Purpose: Flag to prevent voting after period ends
   - Access: Written by end_vote, read by cast_vote (via callback)

3. **tally_for**: `Map<Field, PublicMutable<Field, Context>, Context>`
   - Purpose: Map candidate_id → vote count
   - Access: Incremented by add_to_tally_public

#### Private Storage
None

---

### Functions (5 total)

#### Constructors (1)
**constructor**
- Attributes: `#[public] #[initializer]`
- Signature: `fn constructor(admin: AztecAddress)`
- Purpose: Initialize admin address (one-time)
- State: Writes admin field

#### Public Functions (2)
**add_to_tally_public**
- Attributes: `#[public] #[internal]`
- Signature: `fn add_to_tally_public(candidate: Field)`
- State: Writes tally_for[candidate] += 1
- Access: INTERNAL - only callable via enqueue from cast_vote
- Purpose: Callback to increment public tally

**end_vote**
- Attributes: `#[public]`
- Signature: `fn end_vote()`
- State: Writes vote_ended = true
- Access: Admin-only (assert msg_sender == admin)
- Purpose: Close voting period

#### Private Functions (1)
**cast_vote**
- Attributes: `#[private]`
- Signature: `fn cast_vote(candidate: Field)`
- Nullifiers: YES - prevents double-voting
- Enqueues: add_to_tally_public(candidate)
- Purpose: Anonymous vote submission

#### Utility Functions (1)
**get_vote**
- Attributes: `#[utility] unconstrained`
- Signature: `fn get_vote(candidate: Field) -> pub Field`
- State: Reads tally_for[candidate]
- Purpose: Query vote count without proof

---

### Inferred Roles

#### Admin
**Privileges**: end_vote
**Determined by**:
- Storage: `admin: PublicImmutable<AztecAddress>`
- Access check: `assert(context.msg_sender() == storage.admin.read())`

#### Voter (Any address)
**Privileges**: cast_vote (once per voter)
**Constraint**: Nullifier-based replay protection

---

### Patterns Detected

**Nullifiers**: YES
- Function: cast_vote
- Purpose: Prevent double-voting via nullifier

**Private → Public Enqueue**: YES
- cast_vote (private) → add_to_tally_public (public)
- Pattern: Privacy-preserving vote with public tally

**Access Control**: YES
- Admin-only: end_vote
- Pattern: `assert(msg_sender == admin.read())`

**Map Usage**: YES
- `tally_for: Map<Field, PublicMutable<Field>>`
- Pattern: Per-candidate vote counting

---

### Unknowns

- [NEEDS CLARIFICATION]: What happens if someone votes for non-existent candidate?
- [NEEDS CLARIFICATION]: Can admin vote?
```

---

### test-pattern-extractor

**Primary Output Section**:
- Test directory structure
- utils.nr setup pattern (TestEnvironment, deploy)
- Test function patterns (AAA structure)
- Aztec-specific test operations (env.call_private, env.call_public)
- State verification patterns

**Real Example**:
```markdown
## Primary Output

### Test Directory Structure

**Path**: `$APP_CONTRACTS/private_voting_contract/src/test/`

**Files**:
1. `first.nr` - Main test suite (12 tests)
2. `utils.nr` - Test environment setup
3. `mod.nr` - Module exports

---

### Pattern 1: Test Environment Setup (utils.nr)

**File**: `$APP_CONTRACTS/private_voting_contract/src/test/utils.nr`

**Code**:
```noir
use dep::aztec::test::helpers::test_environment::TestEnvironment;
use dep::private_voting::PrivateVoting;

pub fn setup() -> (TestEnvironment, AztecAddress, AztecAddress) {
    let mut env = TestEnvironment::new();
    let admin = env.create_light_account();

    let voting_contract = env.deploy(
        PrivateVoting::interface(),
        admin
    ).constructor(admin);

    (env, voting_contract.instance, admin)
}
```

**Aztec-specific elements**:
- `TestEnvironment::new()` - Aztec test harness
- `create_light_account()` - Generate test accounts with keys
- `env.deploy(Interface, deployer)` - Deploy contract in test environment
- `.constructor(args)` - Call #[initializer] function
- `.instance` - Get deployed contract address

---

### Pattern 2: Private Function Test

**File**: `$APP_CONTRACTS/private_voting_contract/src/test/first.nr`

**Code**:
```noir
#[test]
unconstrained fn test_cast_vote() {
    // Arrange
    let (mut env, voting_address, admin) = utils::setup();
    let alice = env.create_light_account();

    // Act
    env.call_private(
        alice,
        PrivateVoting::at(voting_address).cast_vote(1)
    );

    // Assert - verify public state changed
    let tally = env.call_public(
        alice,
        PrivateVoting::at(voting_address).get_vote(1)
    );
    assert_eq(tally, 1);
}
```

**Aztec test operations**:
- `env.call_private(caller, contract.function())` - Execute #[private] function
- `env.call_public(caller, contract.function())` - Execute #[public] function
- `PrivateVoting::at(address)` - Get contract instance at address
- State changes from private call are applied to test environment

---

### Pattern 3: Access Control Failure Test

**Code**:
```noir
#[test(should_fail_with = "Only admin can end vote")]
unconstrained fn test_end_vote_unauthorized() {
    let (mut env, voting_address, admin) = utils::setup();
    let alice = env.create_light_account();

    // Alice (non-admin) tries to end vote - should fail
    env.call_public(
        alice,
        PrivateVoting::at(voting_address).end_vote()
    );
}
```

**Aztec failure test pattern**:
- `#[test(should_fail_with = "error string")]` - Expected failure
- Error string must match contract's assert message exactly
- Test only calls the failing operation (no explicit asserts)

---

### Pattern 4: Multi-Account Voting

**Code**:
```noir
#[test]
unconstrained fn test_multiple_voters() {
    let (mut env, voting_address, admin) = utils::setup();
    let alice = env.create_light_account();
    let bob = env.create_light_account();
    let charlie = env.create_light_account();

    // Multiple voters cast votes
    env.call_private(alice, PrivateVoting::at(voting_address).cast_vote(1));
    env.call_private(bob, PrivateVoting::at(voting_address).cast_vote(2));
    env.call_private(charlie, PrivateVoting::at(voting_address).cast_vote(1));

    // Verify tallies
    let tally_1 = env.call_public(admin, PrivateVoting::at(voting_address).get_vote(1));
    let tally_2 = env.call_public(admin, PrivateVoting::at(voting_address).get_vote(2));

    assert_eq(tally_1, 2); // alice + charlie
    assert_eq(tally_2, 1); // bob
}
```

**Multi-account pattern**:
- Each account created with `create_light_account()`
- Each can independently call contract functions
- Aztec test environment tracks state changes per account

---

### Pattern 5: Nullifier Replay Test

**Code**:
```noir
#[test(should_fail_with = "Nullifier already exists")]
unconstrained fn test_double_vote_prevented() {
    let (mut env, voting_address, admin) = utils::setup();
    let alice = env.create_light_account();

    // First vote succeeds
    env.call_private(alice, PrivateVoting::at(voting_address).cast_vote(1));

    // Second vote from same account should fail (nullifier collision)
    env.call_private(alice, PrivateVoting::at(voting_address).cast_vote(2));
}
```

**Nullifier testing**:
- Aztec test environment tracks emitted nullifiers
- Second call with same nullifier automatically fails
- Tests replay protection without manual checks
```

---

### yaml-validator

**Primary Output Section**:
- Validation result (PASS/FAIL)
- Error count, warning count, info count
- Detailed errors with line numbers and fixes
- Field-by-field validation status
- Cross-reference validation

**Real Example**:
```markdown
## Primary Output

### Validation Result: ❌ FAIL

**Errors**: 3
**Warnings**: 2
**Info**: 1

**Can proceed**: NO

---

### Errors (3)

1. **[Line 15]** `functions[0].kind`: Invalid value "private"
   - **Issue**: Must use "private_function" not "private"
   - **Fix**: Change to `kind: private_function`
   - **Maps to**: Noir attribute `#[private]`

2. **[Line 23]** `state.public[0].type`: Missing Context parameter
   - **Issue**: Type "PublicMutable<Field>" incomplete
   - **Fix**: Change to `PublicMutable<Field, Context>`
   - **Aztec requirement**: All state variables need Context parameter

3. **[Line 45]** `functions[2].state_writes`: References non-existent field "votes"
   - **Issue**: Function writes to "votes" but storage only has "tally_for"
   - **Fix**: Change to `tally_for` or add "votes" to state.public

---

### Warnings (2)

1. **[Line 10]** `contract.aztec_kind`: Missing recommended field
   - **Issue**: Should specify privacy mode for Aztec contracts
   - **Recommendation**: Add `aztec_kind: hybrid` (has both private and public functions)
   - **Valid values**: "private", "public", "hybrid"

2. **[Line 60]** `functions[3].emits_nullifier`: Not specified
   - **Issue**: cast_vote is #[private] and likely emits nullifier
   - **Recommendation**: Add `emits_nullifier: true` for documentation

---

### Validation Details

**Required Fields**: ❌ 3 errors
- version: ✅
- metadata.name: ✅
- metadata.description: ✅
- contract.name: ✅
- contract.type: ✅
- state: ✅
- functions: ❌ (kind field errors)

**Aztec-Specific Validation**:
- State variable types: ❌ Missing Context parameters
- Function kinds: ❌ Invalid enum values
- Attribute mapping: ⚠️ Incomplete

**Cross-References**:
- State references in functions: ❌ 1 invalid ("votes" doesn't exist)
- Function calls: ✅ All valid
- Role references: ✅ All valid
```

---

## Critical Consistency Rules

1. **Header format** (all agents):
   ```
   ---
   AGENT: {name}
   STATUS: SUCCESS|ERROR|WARNING
   VERSION: {version} # omit for yaml-validator
   TIMESTAMP: {ISO-8601}
   ---
   ```

2. **Section order** (all agents):
   - Summary
   - Primary Output
   - Metadata
   - Recommendations
   - Next Steps
   - References
   - (Optional: Errors/Warnings)

3. **Markdown formatting** (all agents):
   - H2 (##) for main sections
   - H3 (###) for subsections
   - Code blocks with `noir` language tag
   - Consistent bullet/numbering

4. **Path format** (all agents):
   - Use `$APP_CONTRACTS`, `$DOCS_CONTRACT` variables
   - Include line numbers when referencing specific code
   - Absolute paths in References section

5. **Actionable outputs** (all agents):
   - Recommendations: numbered, specific, actionable
   - Next Steps: clear sequence of actions
   - References: all paths needed for next actions

## Why This Structure

**Consistency enables**:
- Command parsing (extract sections programmatically)
- User predictability (always know where to find info)
- Agent composability (pipe output between agents)
- Error tracing (STATUS + timestamp)

**Flexibility allows**:
- contract-matcher returns ranked lists
- pattern-finder returns code snippets
- yaml-validator returns validation errors
- Each agent optimized for its purpose

---

**Last Updated**: 2025-09-28