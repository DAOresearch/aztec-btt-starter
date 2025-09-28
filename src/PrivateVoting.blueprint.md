# PrivateVoting Contract Blueprint

**Auto-generated from:** `src/main.nr`
**Date:** 2025-01-27
**Version:** 0.1

---

## 0. Contract Documentation

### Summary & Motivation

**Summary**: Anonymous voting system where users cast private votes and results are publicly tallied. Uses nullifiers to prevent double voting while preserving voter anonymity.

**Motivation**: Enable democratic voting mechanisms on Aztec where individual votes remain private but aggregate results are transparent and verifiable.

**Rationale**: Separates vote casting (private) from tally updates (public) to achieve privacy for voters while maintaining transparency for election results. Admin controls voting lifecycle.

### Candidate Management Design

**Current Implementation**: Open ballot system with implicit candidate creation.

- **No candidate registration phase**: Candidates are not pre-registered or validated
- **Implicit candidate creation**: Candidates are created on first vote (Map defaults to 0, increments on vote)
- **Open Field space**: Any `Field` value can be a candidate ID
- **Off-chain coordination**: Candidate ID meanings must be agreed externally (e.g., "1 = Alice, 2 = Bob")
- **No validation**: Contract does not enforce or verify candidate validity

**Example Flow**:
1. Off-chain: Community agrees "Candidate 1 = Alice, Candidate 2 = Bob"
2. Voter A: `cast_vote(1)` → tally[1] = 1
3. Voter B: `cast_vote(2)` → tally[2] = 1
4. Voter C: `cast_vote(1)` → tally[1] = 2
5. Admin: `end_vote()` → Results: Candidate 1 (2 votes), Candidate 2 (1 vote)

**Design Trade-offs**:
- **Simplicity**: No registration complexity, suitable for example/tutorial contract
- **Flexibility**: Any Field value valid, no hard-coded limits
- **Trust model**: Assumes voters coordinate off-chain on candidate meanings
- **Production note**: Real systems would add candidate whitelist or registration phase

### Timing and Access Control

**Current Implementation**: Minimal restrictions for simplicity.

- **Voting window**: `active_at_block` stored but NOT enforced in code (anyone can vote immediately after deployment)
- **Voter access**: No whitelist or registration - any address can vote once
- **Vote ending**: Only admin can call `end_vote()`, no time-based automatic ending
- **Constructor**: `#[initializer]` attribute prevents double initialization
- **Admin validation**: No zero-address check (potential improvement)
- **End vote idempotency**: Can be called multiple times (sets `true` to `true`, harmless but not optimal)

**Expected Behavior**:
- Deploy → Voting active immediately
- Anyone can vote for any candidate ID (once per address)
- Admin ends voting manually
- Tallies frozen after `end_vote()`

### References

This is an example/starter contract demonstrating Aztec privacy primitives. Not production-ready.

---

## 1. Collaboration Notes

### Stakeholders

- **Extracted by**: @claude-code
- **Source**: Automated extraction from `src/main.nr`

### Discussion Highlights

- Contract implements nullifier-based double-vote prevention
- Private vote casting transitions to public tally updates
- Admin role controls voting lifecycle (end_vote)
- Block number tracking for voting activation window

### Clarifications Resolved

1. **Candidate registration**: Open ballot system - no registration, implicit creation on first vote
2. **Voter access**: No whitelist - any address can vote once (nullifier enforcement only)
3. **Timing**: `active_at_block` stored but not enforced - voting active immediately
4. **Constructor safeguards**: `#[initializer]` prevents double calls, but no zero-address check for admin
5. **Vote ending**: No idempotency check - can be called multiple times (harmless)
6. **Bounds/limits**: None - this is an example contract, not production-grade
7. **External integrations**: None
8. **Result finalization**: No additional steps - tallies frozen when `vote_ended = true`

---

## 2. YAML Specification

```yaml
version: 0.1

metadata:
  id: private-voting-v1
  created: 2025-01-27
  owners: ["@user"]
  source: "Extracted from src/main.nr"
  extraction_date: 2025-01-27

contract:
  name: PrivateVoting
  type: contract
  path: src/main.nr
  aztec_kind: hybrid
  description: Anonymous voting system with nullifier-based double-vote prevention and public result tallying

documentation:
  summary: "Private vote casting with public tally aggregation via open ballot system"
  motivation: "Enable democratic voting with voter privacy and result transparency"
  design_notes:
    - "Example/tutorial contract - not production-grade"
    - "Open ballot: any Field value can be a candidate ID"
    - "Implicit candidate creation on first vote (no registration phase)"
    - "Off-chain coordination required for candidate ID meanings"
  security_notes:
    - "Nullifiers prevent double voting (per address)"
    - "Admin key compromise allows premature vote ending"
    - "No timing enforcement: voting active immediately after deployment"
    - "No voter whitelist: any address can vote once"
    - "No zero-address check for admin in constructor"
    - "end_vote can be called multiple times (idempotent but not optimal)"

roles:
  - name: Admin
    description: Controls voting lifecycle
    privileges:
      - end_vote
    constraints:
      - "Set during contract initialization"
      - "Immutable after deployment"

  - name: Voter
    description: Casts anonymous votes for candidates
    privileges:
      - cast_vote
      - get_vote
    constraints:
      - "Can only vote once per election (nullifier enforcement)"
      - "No registration or whitelist - any address can vote"
      - "Can vote for any Field value as candidate ID"

state:
  public:
    - name: admin
      type: AztecAddress
      visibility: mutable
      description: "Contract administrator who can end voting"

    - name: tally
      type: Map<Field, Field>
      visibility: mutable
      description: "Maps candidate ID to vote count. Candidates implicitly created on first vote (no registration)."

    - name: vote_ended
      type: bool
      visibility: mutable
      description: "Flag indicating whether voting period has ended"

    - name: active_at_block
      type: u32
      visibility: read_only
      description: "Block number when voting became active (stored but NOT enforced in current implementation)"

  private:
    - name: voter_nullifiers
      type: nullifier
      description: "Nullifiers derived from voter address and secret key to prevent double voting"

functions:
  - name: constructor
    kind: public_function
    description: "Initialize voting contract with admin address"
    visibility: public
    mutability: state_changing
    attributes: [initializer]
    inputs:
      - name: admin
        type: AztecAddress
        origin: caller_provided
        description: "Address of voting administrator"
    state_effects:
      writes: [admin, vote_ended, active_at_block]
    test_guidance:
      happy_paths:
        - "Valid admin address initializes contract successfully"
        - "vote_ended initialized to false"
        - "active_at_block set to current block number"
      negative_paths:
        - "Zero address admin not validated (potential improvement, but not currently checked)"
        - "#[initializer] attribute prevents double initialization"

  - name: cast_vote
    kind: private_function
    description: "Cast anonymous vote for a candidate"
    visibility: private
    mutability: state_changing
    inputs:
      - name: candidate
        type: Field
        origin: caller_provided
        description: "Candidate identifier to vote for"
    state_effects:
      writes: []
      nullifiers: [msg_sender_nullifier]
      public_calls: [add_to_tally_public]
    flow:
      - "Derive nullifier from sender address and nullifier secret key"
      - "Push nullifier to prevent double voting"
      - "Enqueue call to add_to_tally_public with candidate ID"
    test_guidance:
      happy_paths:
        - "Valid vote creates nullifier and increments tally"
        - "Voter can vote for any candidate ID (open ballot system)"
        - "Multiple voters can vote for same candidate"
      negative_paths:
        - "Double vote by same address fails (nullifier collision)"
        - "No candidate validation (any Field value accepted by design)"
      fuzz_properties:
        - "Candidate ID can be any Field value"
        - "Tally increments correctly for arbitrary candidate IDs"
        - "Nullifier uniqueness enforced across all candidate choices"

  - name: add_to_tally_public
    kind: public_function
    description: "Internal function to increment vote tally for candidate"
    visibility: internal
    mutability: state_changing
    attributes: [internal]
    inputs:
      - name: candidate
        type: Field
        origin: enqueued_call
        description: "Candidate to increment tally for"
    state_effects:
      reads: [vote_ended, tally]
      writes: [tally]
    errors:
      - code: "Vote has ended"
        description: "Attempted to vote after voting period ended"
    test_guidance:
      happy_paths:
        - "Valid candidate tally increments by 1"
        - "Tally correctly accumulates multiple votes"
      negative_paths:
        - "Voting after end_vote fails with 'Vote has ended'"
        - "Direct external call should fail (internal only)"

  - name: end_vote
    kind: public_function
    description: "Admin ends voting period"
    visibility: public
    mutability: state_changing
    roles_allowed: [Admin]
    state_effects:
      reads: [admin]
      writes: [vote_ended]
    errors:
      - code: "Only admin can end votes"
        description: "Non-admin caller attempted to end voting"
    test_guidance:
      happy_paths:
        - "Admin successfully ends voting"
        - "vote_ended flag set to true"
        - "Calling multiple times is harmless (sets true to true)"
      negative_paths:
        - "Non-admin caller rejected with 'Only admin can end votes'"
        - "Voting cannot be restarted (no mechanism to set vote_ended back to false)"

  - name: get_vote
    kind: unconstrained_function
    description: "Query vote count for a candidate"
    visibility: public
    mutability: view
    attributes: [utility]
    inputs:
      - name: candidate
        type: Field
        origin: caller_provided
        description: "Candidate ID to query"
    outputs:
      - name: vote_count
        type: Field
        visibility: public
        description: "Total votes received by candidate"
    state_effects:
      reads: [tally]
    test_guidance:
      happy_paths:
        - "Returns correct tally for candidate with votes"
        - "Returns 0 for candidate with no votes"
        - "Callable at any time (before/during/after voting)"

flows:
  - name: initialization_flow
    description: "Contract deployment and setup"
    stages:
      - step: 1
        function: constructor
        actor: Deployer
        visibility: public
        artifacts_created: [admin, vote_ended=false, active_at_block]
        notes: "Sets up admin and initializes voting state"

  - name: voting_flow
    description: "Complete vote casting process"
    stages:
      - step: 1
        function: cast_vote
        actor: Voter
        visibility: private
        notes_created: [voter_nullifier]
        notes: "Voter submits private vote, nullifier prevents double voting"

      - step: 2
        function: add_to_tally_public
        actor: Contract (internal)
        visibility: public
        visibility_transition: "private -> public"
        state_updates: [tally]
        notes: "Public tally updated, preserving voter anonymity"

  - name: vote_ending_flow
    description: "Admin closes voting period"
    stages:
      - step: 1
        function: end_vote
        actor: Admin
        visibility: public
        state_updates: [vote_ended=true]
        notes: "Prevents further votes from being cast"

  - name: result_query_flow
    description: "Query election results"
    stages:
      - step: 1
        function: get_vote
        actor: Any user
        visibility: unconstrained
        notes: "Read-only tally retrieval, no state changes"

invariants:
  - id: INV-1
    description: "Each address can vote at most once per election"
    scope: global
    enforcement:
      checked_in: [cast_vote]
      proofs_required: [nullifier_uniqueness]

  - id: INV-2
    description: "Votes cannot be cast after voting has ended"
    scope: per_function
    enforcement:
      checked_in: [add_to_tally_public]
      proofs_required: []

  - id: INV-3
    description: "Only admin can end voting"
    scope: per_function
    enforcement:
      checked_in: [end_vote]
      proofs_required: []

  - id: INV-4
    description: "Tally values are monotonically increasing"
    scope: global
    enforcement:
      checked_in: [add_to_tally_public]
      proofs_required: []
    notes: "No maximum tally value (example contract, no bounds enforcement)"

external:
  dependencies:
    - name: aztec::keys::getters::get_public_keys
      description: "Retrieves public keys for nullifier derivation"
    - name: aztec::protocol_types::hash::poseidon2_hash
      description: "Hashing function for nullifier generation"

  integrations:
    - "None - self-contained contract with no external integrations"

sequence_diagrams:
  - name: complete_voting_sequence
    description: "Full voting lifecycle from deployment to result query"
    mermaid: |
      sequenceDiagram
          participant D as Deployer
          participant A as Admin
          participant V as Voter
          participant C as PrivateVoting
          participant P as Public State

          D->>C: constructor(admin)
          C->>P: Initialize admin, vote_ended=false

          V->>C: cast_vote(candidate) [PRIVATE]
          C->>C: Generate nullifier
          C->>C: Push nullifier
          C->>C: add_to_tally_public(candidate) [ENQUEUED]
          C->>P: Increment tally[candidate]

          A->>C: end_vote() [PUBLIC]
          C->>C: Assert caller == admin
          C->>P: Set vote_ended = true

          V->>C: get_vote(candidate) [UNCONSTRAINED]
          C->>V: Return tally[candidate]

  - name: double_vote_prevention
    description: "Nullifier-based double voting prevention"
    mermaid: |
      sequenceDiagram
          participant V as Voter
          participant C as PrivateVoting
          participant N as Nullifier Set

          V->>C: cast_vote(candidate_A) [1st vote]
          C->>C: nullifier = hash(sender, secret)
          C->>N: Push nullifier
          N->>C: Success
          C->>C: add_to_tally_public(candidate_A)

          V->>C: cast_vote(candidate_B) [2nd vote attempt]
          C->>C: nullifier = hash(sender, secret)
          C->>N: Push nullifier
          N->>C: FAIL - nullifier collision
          Note over C: Transaction reverts

btt_seed:
  coverage_target: comprehensive
  priority_functions:
    - cast_vote
    - end_vote
    - add_to_tally_public
  focus_areas:
    - "Nullifier collision detection"
    - "Admin access control"
    - "Voting state transitions"
    - "Tally accuracy under concurrent votes"

annotations:
  clarifications_needed:
    - "Candidate registration and validation mechanism"
    - "Voting time window or block range enforcement"
    - "Maximum number of candidates or votes"
    - "Result finalization process"
    - "Access control for voters (whitelist?)"

  implementation_notes:
    - "Nullifier derivation uses NPK_M hash and nullifier secret key"
    - "Private-to-public transition via enqueued call pattern"
    - "Unconstrained getter allows free result queries"

  testing_priorities:
    - "Nullifier uniqueness enforcement"
    - "Admin-only end_vote access"
    - "Vote rejection after voting ended"
    - "Tally accuracy with concurrent votes"
```

---

## 3. Behavioral Flows

### Flow Exhaustive List

| Flow ID | Flow Name | Trigger | Functions Involved | Visibility Transitions | Artifacts |
|---------|-----------|---------|-------------------|----------------------|-----------|
| FLOW-1 | Initialization | Contract deployment | constructor | Public | admin, vote_ended, active_at_block |
| FLOW-2 | Vote Casting | Voter submits vote | cast_vote -> add_to_tally_public | Private -> Public | Nullifier, tally update |
| FLOW-3 | Vote Ending | Admin ends voting | end_vote | Public | vote_ended=true |
| FLOW-4 | Result Query | User queries results | get_vote | Unconstrained | None (read-only) |

### Narrative Walkthroughs

#### FLOW-1: Initialization

**Trigger**: Contract deployment by deployer

**Steps**:
1. Deployer calls `constructor(admin_address)`
2. Contract writes admin address to public storage
3. Contract initializes `vote_ended` to false
4. Contract records current block number in `active_at_block`

**Artifacts Created**:
- Public state: admin, vote_ended (false), active_at_block (current block)

**Outcomes**:
- Voting contract ready to accept votes
- Admin role established and immutable

---

#### FLOW-2: Vote Casting

**Trigger**: Voter wants to cast anonymous vote

**Steps**:
1. Voter calls `cast_vote(candidate)` in private context
2. Contract retrieves voter's nullifier public key message hash
3. Contract requests voter's nullifier secret key
4. Contract derives nullifier: `hash(msg_sender, secret)`
5. Contract pushes nullifier to prevent double voting
6. Contract enqueues call to `add_to_tally_public(candidate)`
7. Public function `add_to_tally_public` executes:
   - Asserts `vote_ended == false`
   - Reads current tally for candidate
   - Increments tally by 1
   - Writes updated tally to public storage

**Artifacts Created**:
- Nullifier (private, prevents re-voting)
- Tally increment (public, preserves anonymity)

**Privacy Transition**:
- Private vote submission -> Public tally update
- Voter identity protected via nullifier mechanism

**Outcomes**:
- Vote recorded in public tally
- Voter cannot vote again (nullifier collision would prevent)
- Vote anonymity preserved (no link between voter and candidate in public state)

---

#### FLOW-3: Vote Ending

**Trigger**: Admin decides to close voting period

**Steps**:
1. Admin calls `end_vote()` in public context
2. Contract reads `admin` from storage
3. Contract asserts `msg_sender == admin`
4. Contract writes `vote_ended = true`

**Artifacts Modified**:
- Public state: vote_ended (false -> true)

**Outcomes**:
- No further votes can be cast
- Tallies are finalized
- Voting cannot be restarted (no mechanism to reset vote_ended to false)

---

#### FLOW-4: Result Query

**Trigger**: User wants to view vote count for candidate

**Steps**:
1. User calls `get_vote(candidate)` (unconstrained)
2. Contract reads `tally[candidate]` from public storage
3. Contract returns vote count

**Artifacts**:
- None (read-only, no state changes)

**Outcomes**:
- User receives current vote count
- No gas cost (unconstrained view function)
- Can be called at any time (before/during/after voting)

---

## 4. Sequence Diagrams

### Complete Voting Lifecycle

```mermaid
sequenceDiagram
    participant D as Deployer
    participant A as Admin
    participant V as Voter
    participant C as PrivateVoting
    participant P as Public State

    D->>C: constructor(admin)
    C->>P: Initialize admin, vote_ended=false

    V->>C: cast_vote(candidate) [PRIVATE]
    C->>C: Generate nullifier
    C->>C: Push nullifier
    C->>C: add_to_tally_public(candidate) [ENQUEUED]
    C->>P: Increment tally[candidate]

    A->>C: end_vote() [PUBLIC]
    C->>C: Assert caller == admin
    C->>P: Set vote_ended = true

    V->>C: get_vote(candidate) [UNCONSTRAINED]
    C->>V: Return tally[candidate]
```

### Double Vote Prevention

```mermaid
sequenceDiagram
    participant V as Voter
    participant C as PrivateVoting
    participant N as Nullifier Set

    V->>C: cast_vote(candidate_A) [1st vote]
    C->>C: nullifier = hash(sender, secret)
    C->>N: Push nullifier
    N->>C: Success
    C->>C: add_to_tally_public(candidate_A)

    V->>C: cast_vote(candidate_B) [2nd vote attempt]
    C->>C: nullifier = hash(sender, secret)
    C->>N: Push nullifier
    N->>C: FAIL - nullifier collision
    Note over C: Transaction reverts
```

### Privacy Transition (Private Vote -> Public Tally)

```mermaid
sequenceDiagram
    participant V as Voter (Private)
    participant PC as Private Context
    participant PubC as Public Context
    participant PS as Public State

    V->>PC: cast_vote(candidate_X)
    Note over PC: Voter identity visible only here
    PC->>PC: Derive nullifier from voter address
    PC->>PC: Push nullifier (prevents double vote)
    PC->>PubC: Enqueue add_to_tally_public(candidate_X)
    Note over PubC: Voter identity NOT visible here
    PubC->>PS: Increment tally[candidate_X]
    Note over PS: Only candidate and count stored
```

---

## 5. Test Planning

### Coverage Matrix

| Function | Unit Tests | Integration Tests | Fuzz Tests | Security Tests |
|----------|-----------|-------------------|------------|----------------|
| constructor | ✓ | ✓ | - | ✓ |
| cast_vote | ✓ | ✓ | ✓ | ✓ |
| add_to_tally_public | ✓ | ✓ | ✓ | - |
| end_vote | ✓ | ✓ | - | ✓ |
| get_vote | ✓ | - | - | - |

### Test Targets by Function

#### constructor
**Happy Paths**:
- Valid admin address initializes contract
- vote_ended set to false
- active_at_block set to current block number

**Negative Paths**:
- Zero address as admin not validated (potential improvement, currently unchecked)
- Constructor double call prevented by #[initializer] attribute

---

#### cast_vote
**Happy Paths**:
- Valid vote creates nullifier and increments tally
- Multiple voters can vote for same candidate
- Vote for any candidate ID (Field)

**Negative Paths**:
- Double vote by same address fails (nullifier collision)
- Vote after voting ended fails

**Fuzz Properties**:
- Candidate ID can be any Field value
- Tally never decreases
- Each unique voter contributes exactly +1 to tally

**Security**:
- Nullifier derivation is deterministic per voter
- Private context prevents voter identity leakage
- Enqueued call properly transitions to public

---

#### add_to_tally_public
**Happy Paths**:
- Tally increments by exactly 1
- Multiple calls accumulate correctly
- Map storage handles new candidates (0 -> 1)

**Negative Paths**:
- Direct external call fails (internal only)
- Call after vote_ended fails with "Vote has ended"

**Fuzz Properties**:
- Tally arithmetic never overflows
- Concurrent votes don't corrupt tally

---

#### end_vote
**Happy Paths**:
- Admin successfully ends voting
- vote_ended flag set to true
- Subsequent calls to add_to_tally_public fail

**Negative Paths**:
- Non-admin caller rejected with "Only admin can end votes"
- Can be called multiple times (idempotent but no explicit check)

**Security**:
- Admin check is robust (uses .eq())
- State transition is atomic

---

#### get_vote
**Happy Paths**:
- Returns correct tally for candidate with votes
- Returns 0 for candidate with no votes
- Callable before/during/after voting

**Negative Paths**:
- None (unconstrained read has no failure modes)

---

### Outstanding Test Gaps

1. **Candidate validation**: Should there be a registered candidate list?
2. **Voting window**: Should votes outside a time/block range be rejected?
3. **Maximum voters or tallies**: Are there upper bounds to test?
4. **Admin transfer**: Can admin role be transferred? Test this.
5. **Concurrent voting**: Stress test with many simultaneous voters
6. **Nullifier collision resilience**: Verify deterministic rejection

---

## Review & Acceptance Checklist

**Blueprint Completeness**:
- [x] Contract purpose and motivation documented
- [x] All functions extracted and documented
- [x] Storage state fully specified
- [x] Roles and privileges identified
- [x] All clarifications resolved
- [x] Behavioral flows documented
- [x] Sequence diagrams provided
- [x] Test guidance provided for all functions
- [x] Candidate management design documented
- [x] Timing and access control behavior explained

**YAML Specification**:
- [x] Valid YAML syntax
- [x] All required fields present (version, contract, functions)
- [x] Functions include test_guidance
- [x] State effects documented
- [x] Roles and invariants specified

**Ready for Next Steps**:
- [x] Blueprint can be used as discussion document
- [x] All clarifications resolved
- [x] YAML can be extracted for `/v2:scaffold` command
- [x] Ready for scaffolding

---

**Implementation Notes**:

This blueprint was auto-generated and refined through analysis of the contract source.

**Current Design** (Example/Tutorial Contract):
- Open ballot system with implicit candidate creation
- No candidate registration or validation
- Minimal access control (nullifier-based double-vote prevention only)
- No timing enforcement (voting active immediately)
- Simple admin lifecycle control (end vote only, no restart)

**Potential Production Enhancements** (Not implemented):
1. Candidate registration/whitelist
2. Voting time window enforcement using `active_at_block`
3. Zero-address validation for admin
4. Idempotency check in `end_vote`
5. Voter whitelist or access control
6. Maximum tally bounds
7. Admin role transfer mechanism

**Ready for scaffolding**:
```
/v2:scaffold src/PrivateVoting.aztec-spec.yaml
```