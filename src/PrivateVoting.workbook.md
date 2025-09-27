---
title: "Noir Contract Specification Workbook: PrivateVoting"
contract_path: "src/main.nr"
spec_yaml: "src/PrivateVoting.aztec-spec.yaml"
tree_file: "tests/specs/PrivateVoting.tree"
created: "2025-09-27"
status: "Draft"
input_context: "--source-contract '/Users/abuusama/repos/aztec/starters/aztec-btt-starter/src/main.nr'"
---

## 0. 📄 Contract Documentation

### Summary & Motivation
- **Summary**: PrivateVoting is a hybrid Aztec contract enabling anonymous voting on candidates while maintaining public vote tallies. The contract ensures each address can vote only once by using nullifiers derived from the voter's secret key.
- **Motivation**: Enable verifiable elections where vote tallies are transparent, but individual voting choices remain private to preserve voter anonymity.
- **Rationale**: Uses Aztec's privacy features (nullifiers, private context) to prevent double voting while keeping the voting act itself confidential. Public tallies allow anyone to audit results without revealing who voted for whom.

### References
- [Aztec Documentation](https://docs.aztec.network) — Core Aztec protocol concepts
- [Aztec Private/Public State](https://docs.aztec.network/concepts/storage) — Understanding hybrid contract patterns

---

## 1. 🧭 Collaboration Notes
- **Discussion highlights**: Contract extracted from starter template; demonstrates basic private-to-public flow pattern
- **Stakeholders**: @abuusama, @codex-agent
- **Pending clarifications**:
  - [NEEDS CLARIFICATION: Are there time limits on voting periods beyond admin's end_vote?]
  - [NEEDS CLARIFICATION: Should there be constraints on candidate field values?]
  - [NEEDS CLARIFICATION: Is there a maximum number of candidates supported?]

---

## 2. 🧾 YAML Specification *(mandatory)*

```yaml
version: 0.1
metadata:
  id: private-voting-v1
  created: 2025-09-27
  owners: ["@abuusama", "@codex-agent"]
  source: "Extracted from src/main.nr starter template"
contract:
  name: PrivateVoting
  type: contract
  path: src/main.nr
  aztec_kind: hybrid
  description: Anonymous voting contract with private vote casting and public tally tracking
  status: draft
  tags: ["voting", "privacy", "governance"]
documentation:
  summary: Enables private voting with public tallies using nullifiers to prevent double voting
  motivation: Preserve voter anonymity while maintaining transparent, auditable vote counts
  rationale: Leverages Aztec's hybrid execution model - private voting actions prevent linkage to voter identity, public tallies enable verification
  security_considerations: |
    - Nullifier uniqueness enforced per voter via derived secret
    - Admin role has centralized power to end voting
    - No time-based voting window implemented (admin-dependent)
    - Candidate identifiers are arbitrary Field values (no validation)
roles:
  - name: Admin
    description: Controls voting lifecycle (can end voting period)
    privileges:
      - end_vote
    constraints:
      - set_at_construction
  - name: Voter
    description: Any address that can cast a private vote
    privileges:
      - cast_vote
    constraints:
      - one_vote_per_address_via_nullifier
state:
  public:
    - name: admin
      type: AztecAddress
      description: Address authorized to end voting
      visibility: mutable
    - name: tally
      type: Map<Field, Field>
      description: Maps candidate ID to vote count
      visibility: mutable
    - name: vote_ended
      type: bool
      description: Flag indicating if voting has concluded
      visibility: mutable
    - name: active_at_block
      type: u32
      description: Block number when voting became active
      visibility: read_only
  commitments:
    - name: vote_nullifier
      description: Unique nullifier per voter preventing double votes
  nullifiers:
    - name: voter_nullifier
      description: Derived from voter address and secret key to prevent reuse
functions:
  - name: constructor
    kind: public_function
    description: Initializes the contract with an admin and sets voting start block
    docs:
      notice: Deploys the voting contract with a designated admin
      dev: Sets vote_ended to false and records deployment block
    visibility: public
    mutability: state_changing
    roles_allowed: [deployer]
    inputs:
      - name: admin
        type: AztecAddress
        origin: public
        description: Address granted admin privileges
    state_effects:
      writes: [admin, vote_ended, active_at_block]
    test_guidance:
      happy_paths:
        - "Constructor initializes admin, vote_ended=false, active_at_block=current block"
      negative_paths:
        - "Cannot be called twice (initializer enforcement)"
  - name: cast_vote
    kind: private_function
    description: Allows a voter to anonymously cast a vote for a candidate
    docs:
      notice: Submits a private vote that increments the public tally
      dev: Derives nullifier from voter's address and secret to prevent double voting
    visibility: private
    mutability: state_changing
    roles_allowed: [Voter]
    inputs:
      - name: candidate
        type: Field
        origin: private
        description: Identifier of the candidate receiving the vote
    state_effects:
      nullifiers: [voter_nullifier]
      writes: [tally]
    events_emitted: []
    invariants_checked:
      - one_vote_per_address
      - voting_not_ended
    errors:
      - code: VOTE_ENDED
        description: Voting period has concluded
    security:
      - Nullifier derived from msg_sender and app-scoped secret prevents replay
      - Private execution hides which candidate was voted for
    test_guidance:
      happy_paths:
        - "Valid vote increments candidate tally by 1"
        - "Nullifier is pushed and tally updated via enqueued public call"
      negative_paths:
        - "Second vote by same address fails (nullifier collision)"
        - "Vote after end_vote reverts in public phase"
      fuzz_properties:
        - "Total votes equals number of unique nullifiers"
  - name: add_to_tally_public
    kind: public_function
    description: Internal function called from cast_vote to increment candidate tally
    docs:
      notice: Updates public tally for a candidate
      dev: Checks vote_ended flag before modifying state
    visibility: internal
    mutability: state_changing
    roles_allowed: [PrivateVoting_internal]
    inputs:
      - name: candidate
        type: Field
        origin: public
        description: Candidate whose tally should be incremented
    state_effects:
      reads: [vote_ended, tally]
      writes: [tally]
    errors:
      - code: VOTE_ENDED
        description: Vote has ended, no further tallying
    test_guidance:
      happy_paths:
        - "Tally increments by 1 when vote_ended is false"
      negative_paths:
        - "Reverts when vote_ended is true"
  - name: end_vote
    kind: public_function
    description: Allows admin to conclude the voting period
    docs:
      notice: Closes voting, preventing further vote submissions
      dev: Sets vote_ended flag to true
    visibility: public
    mutability: state_changing
    roles_allowed: [Admin]
    inputs: []
    state_effects:
      reads: [admin]
      writes: [vote_ended]
    errors:
      - code: UNAUTHORIZED
        description: Only admin can end votes
    security:
      - Caller must match stored admin address
    test_guidance:
      happy_paths:
        - "Admin successfully sets vote_ended to true"
      negative_paths:
        - "Non-admin caller reverts with UNAUTHORIZED"
  - name: get_vote
    kind: unconstrained_function
    description: Queries the current vote count for a candidate
    docs:
      notice: Returns public tally for a given candidate
      dev: Unconstrained view function
    visibility: public
    mutability: view
    roles_allowed: [anyone]
    inputs:
      - name: candidate
        type: Field
        origin: public
        description: Candidate ID to query
    outputs:
      - name: vote_count
        type: Field
        visibility: public
    state_effects:
      reads: [tally]
    test_guidance:
      happy_paths:
        - "Returns correct tally after votes cast"
        - "Returns 0 for candidate with no votes"
flows:
  - name: VoteCastLifecycle
    description: Full journey from private vote submission to public tally update
    stages:
      - step: derive_nullifier
        function: cast_vote
        visibility_transition: private_only
        notes_consumed: []
        notes_created: []
      - step: enqueue_public_call
        function: cast_vote
        visibility_transition: private_to_public
        notes_consumed: []
        notes_created: []
      - step: update_tally
        function: add_to_tally_public
        visibility_transition: public_only
        notes_consumed: []
        notes_created: []
  - name: AdminEndVoting
    description: Admin concludes the voting period
    stages:
      - step: invoke_end_vote
        function: end_vote
        visibility_transition: public_only
        notes_consumed: []
        notes_created: []
invariants:
  - id: one_vote_per_address
    description: Each address can produce at most one valid nullifier, ensuring single vote
    scope: global
    enforcement:
      checked_in: [cast_vote]
      proofs_required: [nullifier_uniqueness]
  - id: voting_not_ended
    description: No tallies can be incremented after vote_ended is true
    scope: global
    enforcement:
      checked_in: [add_to_tally_public]
  - id: admin_authority
    description: Only the admin address can end voting
    scope: function
    enforcement:
      checked_in: [end_vote]
external:
  interfaces: []
  oracles: []
sequence_diagrams:
  - id: cast_vote_flow
    title: Private vote submission and public tally update
    format: mermaid
    content: |
      sequenceDiagram
        participant Voter
        participant PrivateVoting_Private
        participant PrivateVoting_Public
        participant Storage
        Voter->>PrivateVoting_Private: cast_vote(candidate)
        PrivateVoting_Private->>PrivateVoting_Private: derive nullifier from msg_sender + secret
        PrivateVoting_Private->>PrivateVoting_Private: push nullifier
        PrivateVoting_Private->>PrivateVoting_Public: enqueue add_to_tally_public(candidate)
        PrivateVoting_Public->>Storage: read vote_ended
        Storage-->>PrivateVoting_Public: false
        PrivateVoting_Public->>Storage: read tally[candidate]
        Storage-->>PrivateVoting_Public: current_count
        PrivateVoting_Public->>Storage: write tally[candidate] = current_count + 1
        PrivateVoting_Public-->>Voter: success
  - id: end_vote_flow
    title: Admin ends voting period
    format: mermaid
    content: |
      sequenceDiagram
        participant Admin
        participant PrivateVoting
        participant Storage
        Admin->>PrivateVoting: end_vote()
        PrivateVoting->>Storage: read admin
        Storage-->>PrivateVoting: admin_address
        PrivateVoting->>PrivateVoting: assert msg_sender == admin_address
        PrivateVoting->>Storage: write vote_ended = true
        PrivateVoting-->>Admin: success
btt_seed:
  default_root: PrivateVotingTest
  mappings:
    constructor:
      root: PrivateVoting::constructor
      highlight: ["When admin is set", "When initializer constraint prevents re-initialization"]
    cast_vote:
      root: PrivateVoting::cast_vote
      highlight: ["When vote is valid and vote not ended", "When voter has already voted (nullifier exists)", "When vote has ended"]
    add_to_tally_public:
      root: PrivateVoting::add_to_tally_public
      highlight: ["When vote_ended is false", "When vote_ended is true"]
    end_vote:
      root: PrivateVoting::end_vote
      highlight: ["When caller is admin", "When caller is not admin"]
    get_vote:
      root: PrivateVoting::get_vote
      highlight: ["When candidate has votes", "When candidate has no votes"]
annotations:
  generate_tests: true
  owner_team: aztec-community
```

---

## 3. 🔄 Behavioral Flows *(mandatory)*

### Flow Exhaustive List
| Flow | Description | Entry Function | Privacy Transition(s) | Notes |
| --- | --- | --- | --- | --- |
| VoteCastLifecycle | Voter submits anonymous vote; tally updated publicly | `cast_vote` | private → public | Nullifier prevents double voting |
| AdminEndVoting | Admin closes voting period | `end_vote` | public only | Irreversible state change |
| TallyQuery | Anyone queries vote counts | `get_vote` | public only (unconstrained) | Read-only, no state modification |

### Narrative Walkthroughs

1. **VoteCastLifecycle**
   - **Trigger**: Voter calls `cast_vote(candidate)` in private context
   - **Steps**:
     1. Voter's nullifier public key is retrieved
     2. App-scoped secret is requested from context
     3. Nullifier = poseidon2_hash([msg_sender, secret]) is computed and pushed
     4. Public function `add_to_tally_public(candidate)` is enqueued
     5. In public phase, vote_ended is checked (must be false)
     6. Tally for candidate is read, incremented by 1, and written back
   - **Artifacts**: Nullifier (prevents reuse), updated tally in public storage

2. **AdminEndVoting**
   - **Trigger**: Admin address calls `end_vote()`
   - **Steps**:
     1. Contract verifies msg_sender matches stored admin address
     2. vote_ended flag is set to true
     3. Future calls to `add_to_tally_public` will revert
   - **Artifacts**: vote_ended = true (permanent state change)

3. **TallyQuery**
   - **Trigger**: Anyone calls `get_vote(candidate)`
   - **Steps**:
     1. Unconstrained function reads tally[candidate] from storage
     2. Returns Field value (vote count)
   - **Artifacts**: None (read-only operation)

---

## 4. 📈 Sequence Diagrams

### Cast Vote Flow
```mermaid
sequenceDiagram
    participant Voter
    participant PrivateVoting_Private
    participant PrivateVoting_Public
    participant Storage
    Voter->>PrivateVoting_Private: cast_vote(candidate)
    PrivateVoting_Private->>PrivateVoting_Private: derive nullifier from msg_sender + secret
    PrivateVoting_Private->>PrivateVoting_Private: push nullifier
    PrivateVoting_Private->>PrivateVoting_Public: enqueue add_to_tally_public(candidate)
    PrivateVoting_Public->>Storage: read vote_ended
    Storage-->>PrivateVoting_Public: false
    PrivateVoting_Public->>Storage: read tally[candidate]
    Storage-->>PrivateVoting_Public: current_count
    PrivateVoting_Public->>Storage: write tally[candidate] = current_count + 1
    PrivateVoting_Public-->>Voter: success
```

### Admin End Vote Flow
```mermaid
sequenceDiagram
    participant Admin
    participant PrivateVoting
    participant Storage
    Admin->>PrivateVoting: end_vote()
    PrivateVoting->>Storage: read admin
    Storage-->>PrivateVoting: admin_address
    PrivateVoting->>PrivateVoting: assert msg_sender == admin_address
    PrivateVoting->>Storage: write vote_ended = true
    PrivateVoting-->>Admin: success
```

---

## 5. 🧪 Test Planning *(mandatory)*

### Coverage Matrix
| Test Type | Scenario | Expected Assertions | Tooling Notes |
| --- | --- | --- | --- |
| Unit | constructor sets admin and initializes state | admin == input, vote_ended == false, active_at_block == current block | Mock Aztec context |
| Unit | cast_vote derives unique nullifier | Nullifier pushed to context | Requires secret key oracle |
| Unit | add_to_tally_public increments tally | tally[candidate] increases by 1 | Mock storage reads/writes |
| Unit | add_to_tally_public reverts when vote ended | Revert with "Vote has ended" | Set vote_ended = true |
| Unit | end_vote sets vote_ended to true | vote_ended == true after call | Mock admin caller |
| Unit | end_vote reverts for non-admin | Revert with "Only admin can end votes" | Mock non-admin caller |
| Unit | get_vote returns correct tally | Returned value matches storage | Unconstrained read |
| Integration | Full vote lifecycle (cast + tally update) | Private nullifier + public tally increment | Aztec sandbox |
| Integration | Multiple voters cast votes | Each increments tally by 1, unique nullifiers | Aztec sandbox with multiple accounts |
| Integration | Vote after end_vote reverts | add_to_tally_public fails | Aztec sandbox |
| Fuzz | Repeated cast_vote by same address | Second attempt fails (nullifier collision) | Random addresses, repeat calls |
| Fuzz | Random candidate IDs | Tallies remain consistent per candidate | Random Field values |
| Security | Non-admin cannot end vote | Revert assertion | Role enforcement test |
| Security | Nullifier uniqueness per address | No double voting possible | Cryptographic nullifier validation |

### Targets
- **Happy Paths**: 100% coverage of successful flows (constructor, cast_vote, add_to_tally_public, end_vote, get_vote)
- **Negative Paths**: 100% coverage of revert conditions (double vote, non-admin end_vote, vote after ended)
- **Fuzz Horizon**: 1000 iterations for random candidate IDs and voter addresses

### Outstanding Gaps
- [NEEDS CLARIFICATION: Should there be a minimum voting period before admin can end voting?]
- [NEEDS CLARIFICATION: Are there expected constraints on candidate Field values (e.g., range checks)?]
- [NEEDS CLARIFICATION: Should get_vote be constrained to prevent front-running or should it remain unconstrained?]

---

## ✅ Review & Acceptance Checklist

### Content Quality
- [x] Documentation filled with summary, motivation, and security notes
- [x] YAML spec validates against the meta-language schema
- [x] Open questions marked with `[NEEDS CLARIFICATION]`
- [x] Roles and privacy domains explicitly stated

### Flow & Diagram Readiness
- [x] All critical flows captured with privacy transitions
- [x] Sequence diagrams provided or linked for complex flows

### Test & BTT Readiness
- [x] Test matrix covers unit/integration/fuzz/security
- [x] Targets set for coverage and fuzzing

### Status Tracking
- [x] Input parsed
- [x] YAML drafted
- [x] Flows documented
- [x] Diagrams referenced
- [x] BTT seed prepared
- [x] Test planning completed
- [x] Checklist passed

---

## FINAL TASK
Create a `PrivateVoting.aztec-spec.yaml` file with all the information embedded in its section. This file should be colocated with the contract.