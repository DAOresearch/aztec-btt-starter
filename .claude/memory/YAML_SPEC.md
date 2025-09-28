# Aztec Contract IR YAML Specification v0.1

## Overview
The Aztec Contract Intermediate Representation (IR) captures contract architecture in a machine-readable YAML file. It is the single source of truth for the `/v3:blueprint`, `/v3:scaffold`, `/v3:implement`, and `/v3:validate` commands. This document replaces the embedded "YAML meta-language" block that previously lived inside the V2 blueprint command and serves as the canonical specification for all V3 tooling.

## Schema Version
Current schema version: `0.1`

All V3 commands must reject IR files that declare an unsupported version or fail validation. Future revisions will increment the version and include migration guidance in this document.

## Top-Level Structure
```yaml
version: 0.1
metadata: { }
contract: { }
documentation: { }
roles: [ ]
state: { }
notes: { }
events: [ ]
functions: [ ]
flows: [ ]
invariants: [ ]
external: { }
```

## Field Reference
Each field below includes its purpose, structure, requirements, examples, and downstream consumers.

### version
**Purpose**: Identify the IR schema revision that validators and generators should load.

**Required**: Yes (literal `0.1`).

**Type**: Scalar literal.

**Structure**
```yaml
version: 0.1
```

**Used By**: `/v3:blueprint`, `/v3:scaffold`, `/v3:validate` (schema dispatch).

**Example**
```yaml
version: 0.1
```

### metadata
**Purpose**: Contract identification and attribution.

**Required**: Block required. `name` and `description` are mandatory keys; other keys optional.

**Type**: Mapping of strings.

**Structure**
```yaml
metadata:
  name: string              # required; canonical contract identifier
  description: string       # required; one-line summary
  author: string            # optional; primary author or owner
  version: string           # optional; semantic version or tag
  tags: [string]            # optional; search keywords
  source: string            # optional; where IR originated (path, URL)
  created: string           # optional; ISO-8601 timestamp
```

**Used By**: `/v3:blueprint` (display), `/v3:scaffold` (file naming and headers), `/v3:validate` (metadata checks), documentation generators.

**Example**
```yaml
metadata:
  name: private_voting
  description: Anonymous voting with public tallies
  author: "@aztec-team"
  version: 0.2.1
  tags: [governance, privacy]
  source: blueprint/private_voting.blueprint.md
  created: "2025-09-28T09:15:00Z"
```

### contract
**Purpose**: Contract classification and filesystem location.

**Required**: Entire block required; every key mandatory.

**Type**: Mapping.

**Structure**
```yaml
contract:
  name: string              # required; Noir item name
  type: enum                # required; contract | library | module
  path: string              # required; relative path to Noir source
  aztec_kind: enum          # required; private_contract | public_contract | hybrid
  description: string       # required; detailed behavior outline
```

**Used By**: `/v3:blueprint` (output file placement), `/v3:scaffold` (template selection), `/v3:validate` (path sanity checks).

**Example**
```yaml
contract:
  name: PrivateVoting
  type: contract
  path: src/private_voting.nr
  aztec_kind: hybrid
  description: Anonymous voting system with private ballot casting and public tally disclosure
```

### documentation
**Purpose**: NatSpec-style documentation payload used for generated comments and READMEs.

**Required**: Optional but strongly encouraged.

**Type**: Mapping.

**Structure**
```yaml
documentation:
  summary: string                   # optional; one-paragraph overview
  motivation: string                # optional; why the contract exists
  rationale: string                 # optional; design reasoning and trade-offs
  references:                       # optional; external references
    - title: string
      url: string
      note: string
  security_considerations: string   # optional; known risks and assumptions
```

**Used By**: `/v3:scaffold` (inline doc comments), `/v3:implement` (contextual TODOs), `/v3:validate` (documentation completeness).

**Example**
```yaml
documentation:
  summary: "Anonymous voting with a public final tally"
  motivation: "Enable private governance decisions without revealing voter identities"
  rationale: "Split vote casting (private) from tally publication (public) to preserve privacy"
  references:
    - title: "Aztec Voting Spec"
      url: "https://docs.aztec.network/voting"
      note: "Baseline flow"
  security_considerations: "Admin key rotation and nullifier replay prevention required"
```

### roles
**Purpose**: Access control and permission modelling.

**Required**: Optional block. Each entry requires `name`, `description`, and `privileges`.

**Type**: Sequence of mappings.

**Structure**
```yaml
roles:
  - name: string                    # required
    description: string             # required
    privileges: [string]            # required; allowed actions
    constraints: [string]           # optional; role limitations
```

**Used By**: `/v3:blueprint` (role validation), `/v3:scaffold` (role comments), `/v3:implement` (TODO scoping), `/v3:validate` (privilege cross-checks).

**Example**
```yaml
roles:
  - name: Admin
    description: Controls voting lifecycle
    privileges: [set_candidates, end_vote]
    constraints: ["Assigned during initialization"]
  - name: Voter
    description: Casts anonymous ballots
    privileges: [cast_vote]
```

### state
**Purpose**: Contract storage layout across public and private domains.

**Required**: At least one of `public` or `private` arrays must be present (may be empty if not used).

**Type**: Mapping containing sequences.

**Structure**
```yaml
state:
  public:
    - name: string                  # required
      type: string                  # required; Aztec storage type
      description: string           # required
      visibility: enum              # optional; public | internal (default public)
  private:
    - name: string                  # required
      type: string                  # required; Aztec storage type
      description: string           # required
```

**Used By**: `/v3:scaffold` (#[storage] struct generation), `/v3:implement` (TODOs), `/v3:validate` (state referenced by functions/flows).

**Example**
```yaml
state:
  public:
    - name: admin
      type: PublicImmutable<AztecAddress, Context>
      description: Contract administrator address
    - name: vote_ended
      type: PublicMutable<bool, Context>
      description: Tracks whether voting has closed
  private:
    - name: ballots
      type: PrivateSet<VoteNote, Context>
      description: Confidential set storing encrypted votes
```

### notes
**Purpose**: Capture Aztec note definitions and implementation guidance for TODO comments.

**Required**: Optional block. Use when defining custom notes or inline implementation cues.

**Type**: Mapping that can contain a `definitions` array and/or an `implementation_guidance` map.

**Structure**
```yaml
notes:
  definitions:
    - name: string                  # required
      description: string           # required
      fields:
        - name: string              # required
          type: string              # required
          description: string       # optional
      lifecycle:
        created_by: string          # optional; function that creates note
        consumed_by: string         # optional; function that spends note
  implementation_guidance:
    function_name:
      - string                      # ordered guidance steps
```

**Used By**: `/v3:scaffold` (note struct scaffolding), `/v3:implement` (guidance for TODO blocks), `/v3:validate` (consistency checks).

**Example**
```yaml
notes:
  definitions:
    - name: VoteNote
      description: Confidential record of a cast vote
      fields:
        - name: voter
          type: AztecAddress
        - name: candidate
          type: Field
      lifecycle:
        created_by: cast_vote
        consumed_by: tally_vote
  implementation_guidance:
    cast_vote:
      - "Verify voter nullifier has not been seen"
      - "Encrypt ballot payload and emit VoteNote"
      - "Enqueue tally_vote for public processing"
```

### events
**Purpose**: Describe public events emitted by the contract for off-chain consumption.

**Required**: Optional block. Provide entries when emitting events.

**Type**: Sequence of mappings.

**Structure**
```yaml
events:
  - name: string                    # required
    description: string             # required
    fields:
      - name: string                # required
        type: string                # required; Noir type
        indexed: bool               # optional; mirror Solidity semantics
        description: string         # optional
```

**Used By**: `/v3:scaffold` (event stubs), `/v3:implement` (TODO add emit statements), `/v3:validate` (ensure events referenced in functions exist).

**Example**
```yaml
events:
  - name: VoteCast
    description: Emitted when a voter submits a ballot
    fields:
      - name: candidate
        type: Field
        indexed: true
      - name: epoch
        type: u32
```

### functions
**Purpose**: Define function signatures, behaviour, and test expectations.

**Required**: Array required with at least one entry for executable contracts. Each function entry must include `name`, `kind`, `visibility`, `mutability`, and `description`.

**Type**: Sequence of mappings.

**Structure**
```yaml
functions:
  - name: string                    # required
    kind: enum                      # required; private_function | public_function | utility
    visibility: enum                # required; private | public | internal
    mutability: enum                # required; pure | view | state_changing
    description: string             # required
    roles_allowed: [string]         # optional; subset of roles
    inputs:
      - name: string                # required per-parameter
        type: string                # required
        origin: enum                # required; private | public
        description: string         # required
    outputs:
      - name: string                # optional
        type: string                # required per-output
        visibility: enum            # optional; private | public
    state_effects:
      reads: [string]
      writes: [string]
      nullifiers: [string]
      commitments: [string]
      enqueues: [string]
    test_guidance:
      happy_paths: [string]
      negative_paths: [string]
      fuzz_properties: [string]
```

**Used By**: `/v3:blueprint` (interactive prompts), `/v3:scaffold` (function stubs and test skeletons), `/v3:implement` (TODO scaffolding), `/v3:validate` (behavioural checks).

**Example**
```yaml
functions:
  - name: cast_vote
    kind: private_function
    visibility: private
    mutability: state_changing
    description: Submit encrypted vote for candidate
    roles_allowed: [Voter]
    inputs:
      - name: candidate
        type: Field
        origin: private
        description: Candidate identifier
    state_effects:
      nullifiers: [vote_nullifier]
      enqueues: [add_vote_public]
    test_guidance:
      happy_paths:
        - "Valid vote increments tally"
      negative_paths:
        - "Duplicate nullifier rejected"
      fuzz_properties:
        - "Tally never decreases"
```

### flows
**Purpose**: Describe multi-step behavioural sequences and state transitions.

**Required**: Optional block. Each flow requires `name`, `description`, `trigger`, and at least one `stage`.

**Type**: Sequence of mappings containing stage sequences.

**Structure**
```yaml
flows:
  - name: string
    description: string
    trigger: string
    stages:
      - step: number
        function: string
        visibility: enum            # private | public
        actor: string               # role or system actor
        notes_created: [string]
        notes_consumed: [string]
        nullifiers_emitted: [string]
        storage_reads: [string]
        storage_writes: [string]
```

**Used By**: `/v3:blueprint` (review narratives), `/v3:scaffold` (diagram generation), `/v3:validate` (flow completeness), `/v3:implement` (TODO ordering).

**Example**
```yaml
flows:
  - name: vote_lifecycle
    description: Cast and tally a vote
    trigger: Voter submits cast_vote
    stages:
      - step: 1
        function: cast_vote
        visibility: private
        actor: Voter
        notes_created: [VoteNote]
        nullifiers_emitted: [vote_nullifier]
      - step: 2
        function: add_vote_public
        visibility: public
        actor: Contract
        storage_reads: [vote_ended, tally]
        storage_writes: [tally]
```

### invariants
**Purpose**: Record correctness properties and enforcement checkpoints.

**Required**: Optional block. Each invariant requires `id`, `description`, `scope`, and `enforcement.checked_in`.

**Type**: Sequence of mappings.

**Structure**
```yaml
invariants:
  - id: string
    description: string
    scope: enum                     # global | per_function
    enforcement:
      checked_in: [string]          # required
      proofs_required: [string]     # optional; proof systems relied upon
```

**Used By**: `/v3:validate` (invariant coverage), `/v3:implement` (annotate TODOs), test generators.

**Example**
```yaml
invariants:
  - id: INV-001
    description: Total tally never exceeds unique voter count
    scope: global
    enforcement:
      checked_in: [add_vote_public]
      proofs_required: [nullifier_uniqueness]
```

### external
**Purpose**: Describe cross-contract dependencies.

**Required**: Optional block. Include when your contract depends on other contracts.

**Type**: Mapping containing sequences.

**Structure**
```yaml
external:
  contracts:
    - name: string                  # required
      address_source: enum          # required; deployment | constructor | storage
      description: string           # required
      functions_used: [string]      # required
```

**Used By**: `/v3:scaffold` (imports and interface stubs), `/v3:implement` (TODO hints), `/v3:validate` (dependency checks).

**Example**
```yaml
external:
  contracts:
    - name: NoteRegistry
      address_source: deployment
      description: Central registry for anonymised notes
      functions_used: [register_nullifier, verify_commitment]
```

## Attribute Mapping
| IR Field | Value | Noir Attribute / Effect |
|----------|-------|-------------------------|
| `functions[].kind` | `private_function` | `#[private]` + private context scaffold |
| `functions[].kind` | `public_function` | `#[public]` |
| `functions[].kind` | `utility` | `#[utility]` (unconstrained) |
| `functions[].visibility` | `internal` | `#[internal]` |
| `functions[].mutability` | `view` | `#[view]` |
| `functions[].mutability` | `pure` | `#[pure]` (no state interaction) |
| `functions[].roles_allowed` | present | Generates role guard TODO |
| `state.public[].visibility` | `internal` | Marks field as internal helper in scaffold |
| `notes.definitions[*]` | present | Generates Noir struct for note type |
| `flows[*].stages[*].enqueues` | present | Generates `enqueue_public_function` stub |

## Validation Rules
- `version` must equal a supported literal (`0.1`).
- `contract.path` must be relative and end with `.nr` for contracts/modules.
- Function names, flow names, invariant ids, and note names must be unique within their collections.
- `functions[].state_effects` references must exist in `state` or `notes` as appropriate.
- Flows may only reference functions declared in `functions` and notes defined in `notes.definitions`.
- Any function listed in `notes.implementation_guidance` must exist in `functions`.
- External contracts referenced in functions or flows must be enumerated in `external.contracts`.
- If `roles` are defined, any `roles_allowed` list must reference existing role names.
- `invariants.enforcement.checked_in` functions must exist and be state-changing.
- `events.fields[].indexed` must be boolean if provided.

## Migration Guide (V2 → V3)
- Removed non-IR fields `sequence_diagrams`, `btt_seed`, and `annotations` from the schema.
- Moved YAML meta-language specification from `.claude/commands/v2/blueprint.md` into this standalone document.
- Expanded field documentation with structure, examples, and downstream usage guidance.
- Clarified `notes` structure to support both formal note definitions and per-function implementation guidance.
- Added explicit validation rules and attribute mappings used by V3 tooling.

## Examples
The following complete IR examples illustrate increasing complexity levels and showcase recommended usage patterns.

### Simple Contract (Tier 1)
```yaml
version: 0.1
metadata:
  name: simple_counter
  description: Public counter with admin reset
contract:
  name: SimpleCounter
  type: contract
  path: src/simple_counter.nr
  aztec_kind: public_contract
  description: Single public counter that any user can increment while admin can reset
documentation:
  summary: "Track a single counter with optional admin reset"
  motivation: "Demonstrate minimal IR structure for public-only contract"
  rationale: "No private storage required; public counter suffices"
roles:
  - name: Admin
    description: Can reset the counter
    privileges: [reset]
state:
  public:
    - name: counter
      type: PublicMutable<u128, Context>
      description: Current counter value
  private: [ ]
notes: { }
events:
  - name: CounterIncreased
    description: Emitted after increment
    fields:
      - name: new_value
        type: u128
functions:
  - name: constructor
    kind: public_function
    visibility: public
    mutability: state_changing
    description: Initialize counter to zero
    state_effects:
      writes: [counter]
    test_guidance:
      happy_paths: ["Counter starts at zero"]
  - name: increment
    kind: public_function
    visibility: public
    mutability: state_changing
    description: Increase the counter by one
    state_effects:
      reads: [counter]
      writes: [counter]
    test_guidance:
      happy_paths: ["Counter increments by one"]
      negative_paths: ["Overflow prevented"]
  - name: reset
    kind: public_function
    visibility: public
    mutability: state_changing
    description: Reset counter to zero
    roles_allowed: [Admin]
    state_effects:
      writes: [counter]
flows:
  - name: increment_flow
    description: User increments counter
    trigger: User calls increment
    stages:
      - step: 1
        function: increment
        visibility: public
        actor: AnyUser
        storage_reads: [counter]
        storage_writes: [counter]
invariants:
  - id: INV-COUNTER-NONNEGATIVE
    description: Counter never underflows
    scope: global
    enforcement:
      checked_in: [increment]
external: { }
```

### Medium Contract (Tier 2)
```yaml
version: 0.1
metadata:
  name: private_voting
  description: Anonymous voting with public tally
  author: "@aztec-team"
contract:
  name: PrivateVoting
  type: contract
  path: src/private_voting.nr
  aztec_kind: hybrid
  description: Private vote submission with public tally publication and admin-controlled closing
documentation:
  summary: "Anonymous ballots with transparent results"
  motivation: "Allow private participation in governance"
roles:
  - name: Admin
    description: Configures election and closes voting
    privileges: [configure, end_vote]
  - name: Voter
    description: Casts encrypted ballots
    privileges: [cast_vote]
state:
  public:
    - name: vote_ended
      type: PublicMutable<bool, Context>
      description: Flag tracking whether voting has closed
  private:
    - name: ballots
      type: PrivateSet<VoteNote, Context>
      description: Confidential ballots awaiting tally
notes:
  definitions:
    - name: VoteNote
      description: Encrypted ballot tied to voter nullifier
      fields:
        - name: voter_nullifier
          type: Field
        - name: candidate
          type: Field
      lifecycle:
        created_by: cast_vote
        consumed_by: tally_vote
  implementation_guidance:
    cast_vote:
      - "Ensure voter nullifier is unique"
      - "Create VoteNote and enqueue tally_vote"
    end_vote:
      - "Require Admin role"
      - "Set vote_ended=true"
events:
  - name: VoteTallied
    description: Emitted when a ballot is tallied publicly
    fields:
      - name: candidate
        type: Field
        indexed: true
      - name: weight
        type: u32
functions:
  - name: constructor
    kind: public_function
    visibility: public
    mutability: state_changing
    description: Initialize election parameters
    state_effects:
      writes: [vote_ended]
  - name: cast_vote
    kind: private_function
    visibility: private
    mutability: state_changing
    description: Accept encrypted ballot and nullifier
    roles_allowed: [Voter]
    inputs:
      - name: candidate
        type: Field
        origin: private
        description: Candidate identifier
    state_effects:
      reads: [vote_ended]
      nullifiers: [vote_nullifier]
      enqueues: [tally_vote]
    test_guidance:
      happy_paths: ["Unique vote accepted"]
      negative_paths: ["Duplicate vote rejected"]
  - name: tally_vote
    kind: public_function
    visibility: public
    mutability: state_changing
    description: Update public tally from private queue
    state_effects:
      writes: [public_tally]
    test_guidance:
      happy_paths: ["Tallies increase per candidate"]
  - name: end_vote
    kind: public_function
    visibility: public
    mutability: state_changing
    description: Close the election
    roles_allowed: [Admin]
    state_effects:
      writes: [vote_ended]
flows:
  - name: vote_lifecycle
    description: Cast private ballot then publish tally
    trigger: Voter submits cast_vote
    stages:
      - step: 1
        function: cast_vote
        visibility: private
        actor: Voter
        notes_created: [VoteNote]
        nullifiers_emitted: [vote_nullifier]
      - step: 2
        function: tally_vote
        visibility: public
        actor: Contract
        notes_consumed: [VoteNote]
        storage_writes: [public_tally]
  - name: close_election
    description: Admin closes voting period
    trigger: Admin calls end_vote
    stages:
      - step: 1
        function: end_vote
        visibility: public
        actor: Admin
        storage_writes: [vote_ended]
invariants:
  - id: INV-TALLY-MONOTONIC
    description: Public tally never decreases
    scope: global
    enforcement:
      checked_in: [tally_vote]
external:
  contracts:
    - name: NullifierRegistry
      address_source: deployment
      description: Shared registry preventing duplicate votes
      functions_used: [register_nullifier]
```

### Complex Contract (Tier 3)
```yaml
version: 0.1
metadata:
  name: shielded_token
  description: Hybrid token with shielded transfers
  author: "@aztec-labs"
contract:
  name: ShieldedToken
  type: contract
  path: src/token/shielded_token.nr
  aztec_kind: hybrid
  description: ERC20-compatible token supporting private deposits, shielded transfers, and public withdrawals
roles:
  - name: Governor
    description: Adjusts protocol parameters
    privileges: [set_fee, pause]
  - name: Relayer
    description: Submits batched transfer proofs
    privileges: [submit_batch]
state:
  public:
    - name: total_supply
      type: PublicMutable<u256, Context>
      description: Aggregate circulating supply
    - name: fee_bps
      type: PublicMutable<u16, Context>
      description: Basis points fee charged on withdrawals
  private:
    - name: commitments
      type: PrivateSet<BalanceNote, Context>
      description: Shielded commitments representing user balances
    - name: nullifiers
      type: PrivateSet<NullifierNote, Context>
      description: Nullifiers preventing double spends
notes:
  definitions:
    - name: BalanceNote
      description: Represents shielded token balance
      fields:
        - name: owner
          type: AztecAddress
        - name: value
          type: Field
        - name: blinding
          type: Field
      lifecycle:
        created_by: deposit
        consumed_by: transfer
    - name: NullifierNote
      description: Proof that a commitment has been spent
      fields:
        - name: nullifier
          type: Field
      lifecycle:
        created_by: transfer
        consumed_by: withdraw
  implementation_guidance:
    transfer_private:
      - "Validate zero-knowledge transfer proof"
      - "Insert new BalanceNote commitments"
      - "Emit NullifierNote for spent commitments"
    withdraw_public:
      - "Verify withdrawal proof"
      - "Update total_supply"
      - "Emit Withdrawal event"
events:
  - name: Deposit
    description: Public notification of private deposit
    fields:
      - name: comm
        type: Field
      - name: amount
        type: u128
  - name: Withdrawal
    description: Public notification of withdrawal
    fields:
      - name: recipient
        type: AztecAddress
      - name: amount
        type: u128
functions:
  - name: constructor
    kind: public_function
    visibility: public
    mutability: state_changing
    description: Initialize token metadata and fee
    state_effects:
      writes: [total_supply, fee_bps]
  - name: deposit
    kind: public_function
    visibility: public
    mutability: state_changing
    description: Move tokens from public balance into shielded commitments
    inputs:
      - name: public_amount
        type: u128
        origin: public
        description: Amount deposited
    state_effects:
      writes: [total_supply]
      commitments: [BalanceNote]
    test_guidance:
      happy_paths: ["Deposit mints new BalanceNote"]
  - name: transfer_private
    kind: private_function
    visibility: private
    mutability: state_changing
    description: Execute shielded transfer using ZK proof
    state_effects:
      reads: [commitments]
      writes: [commitments, nullifiers]
      nullifiers: [NullifierNote]
    test_guidance:
      happy_paths: ["Valid proof transfers value"]
      negative_paths: ["Invalid proof rejected"]
  - name: submit_batch
    kind: public_function
    visibility: public
    mutability: state_changing
    description: Relayer submits aggregated transfer batch
    roles_allowed: [Relayer]
    state_effects:
      reads: [commitments]
      writes: [commitments, nullifiers]
  - name: withdraw_public
    kind: public_function
    visibility: public
    mutability: state_changing
    description: Redeem shielded balance back to public supply
    state_effects:
      reads: [nullifiers]
      writes: [total_supply]
      commitments: [BalanceNote]
flows:
  - name: shielded_transfer
    description: Private transfer lifecycle
    trigger: User submits private transfer proof
    stages:
      - step: 1
        function: transfer_private
        visibility: private
        actor: User
        notes_created: [BalanceNote]
        notes_consumed: [BalanceNote]
        nullifiers_emitted: [NullifierNote]
      - step: 2
        function: submit_batch
        visibility: public
        actor: Relayer
        storage_reads: [commitments]
        storage_writes: [commitments, nullifiers]
  - name: exit_to_public
    description: Withdraw shielded funds
    trigger: User calls withdraw_public
    stages:
      - step: 1
        function: withdraw_public
        visibility: public
        actor: User
        storage_reads: [nullifiers]
        storage_writes: [total_supply]
        notes_consumed: [BalanceNote]
invariants:
  - id: INV-SUPPLY-CONSERVATION
    description: Total supply equals sum of public + private balances minus fees
    scope: global
    enforcement:
      checked_in: [deposit, transfer_private, withdraw_public]
external:
  contracts:
    - name: FeeCollector
      address_source: constructor
      description: Destination for withdrawal fees
      functions_used: [deposit_fee]
```
