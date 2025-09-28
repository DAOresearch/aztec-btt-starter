# V3 Implementation Tasks

**Date:** 2025-09-28
**Context:** Master task list for implementing V3 command architecture

---

## Overview

V3 introduces:
1. Staged, interactive blueprint generation
2. 4-tier exemplar system with `docs_example_contract` as primary reference
3. Clean separation: blueprint.md (human) + .aztec-spec.yaml (machine IR)
4. Dynamic path resolution with `$AZTEC_MONOREPO`

---

## Reference Documents

- `/Users/abuusama/repos/aztec/starters/aztec-btt-starter/.claude/commands/notes/ANALYSIS.md`
  - Covers scaffold, exemplar selection, attributes taxonomy

- `/Users/abuusama/repos/aztec/starters/aztec-btt-starter/.claude/commands/notes/STAGED_BLUEPRINT.md`
  - Covers blueprint 5-stage approach, IR vs blueprint distinction

---

## Task Categories

### 1. YAML Meta-Language Updates
### 2. Blueprint Command Redesign
### 3. Scaffold Command Updates
### 4. Implement Command Updates
### 5. Validate Command Updates
### 6. Documentation & Constitution

---

## 1. YAML Meta-Language Updates

**File:** `.claude/commands/v2/blueprint.md` (lines 13-85) - embedded YAML schema definition

### Task 1.1: Remove Non-IR Fields
**Rationale:** IR should only contain architecture, not artifacts

**Fields to REMOVE:**
- `sequence_diagrams` - Visualization artifact, not architecture (goes in blueprint.md)
- `btt_seed` - Generated from IR, not part of IR
- `annotations` - Implementation detail

**Fields to KEEP:**
- `version`
- `metadata`
- `contract`
- `roles`
- `state`
- `documentation` - NatSpec/inline comments for generated code
- `notes` - Implementation guidance for TODO comments in scaffolds
- `functions`
- `flows`
- `invariants`what
- `external` (for cross-contract dependencies)
- `events` (if used for event emissions)

**Action:**
- Update YAML schema structure (lines 20-36)
- Remove references to deleted fields in descriptions

---

### Task 1.2: Document IR Fields Comprehensively
**Rationale:** Clear field definitions prevent misuse

**For each field, document:**
1. **Purpose** - What this field represents
2. **Required/Optional** - When it must be present
3. **Type** - Data type and structure
4. **Example** - Concrete usage
5. **Used By** - Which commands consume this field

**Fields needing comprehensive docs:**

#### `metadata`
```yaml
metadata:
  name: string              # Contract name (required)
  author: string            # Contract author (optional)
  version: string           # Contract version (optional)
  description: string       # High-level summary (required)

Purpose: Contract identification and attribution
Required: name, description
Used By: blueprint, scaffold, document generation
```

#### `documentation`
```yaml
documentation:
  summary: string           # One-paragraph overview
  motivation: string        # Why the contract exists
  rationale: string         # Design reasoning, trade-offs
  references: [object]      # External docs {title, url, note}
  security_considerations: string  # Known risks, assumptions

Purpose: NatSpec-style documentation for generated code
Required: Optional (but recommended)
Used By: scaffold (generates inline comments/docstrings)
Format: Converts to Noir doc comments (///, /** */)
Example Output in Generated Code:
  /// One-paragraph overview
  ///
  /// # Motivation
  /// Why the contract exists
  ///
  /// # Security
  /// Known risks, assumptions
```

#### `notes`
```yaml
notes:
  - name: DepositNote
    description: Confidential record of a deposit
    fields:
      - name: owner
        type: address
      - name: amount
        type: field
    lifecycle:
      created_by: deposit
      consumed_by: withdraw

Purpose: Aztec note type definitions AND implementation guidance
Required: When contract uses custom notes
Used By:
  - scaffold (generates note struct definitions)
  - implement (guidance for TODO comments)
Note: Can also contain freeform implementation notes per function
Example Implementation Guidance:
  notes:
    cast_vote:
      - "Step 1: Verify voter hasn't voted"
      - "Step 2: Get voter's secret for nullifier"
      - "Step 3: Emit nullifier"
```

#### `contract`
```yaml
contract:
  name: string              # Contract identifier (required)
  type: enum                # contract | library | module (required)
  path: string              # Expected Noir file path (required)
  aztec_kind: enum          # private_contract | public_contract | hybrid (required)
  description: string       # Detailed behavior description (required)

Purpose: Contract classification and location
Required: All fields
Used By: scaffold (determines template usage)
Example:
  name: PrivateVoting
  type: contract
  path: src/main.nr
  aztec_kind: hybrid
```

#### `roles`
```yaml
roles:
  - name: string            # Role identifier (required)
    description: string     # Role explanation (required)
    privileges: [string]    # Actions this role can perform (required)
    constraints: [string]   # Limitations on role (optional)

Purpose: Access control and permission modeling
Required: name, description, privileges
Used By: blueprint (validation), scaffold (comments), test generation
Example:
  - name: Admin
    description: System administrator
    privileges: [end_vote, set_parameters]
    constraints: [Must be set at initialization, Cannot be changed]
```

#### `state`
```yaml
state:
  public:
    - name: string          # Field name (required)
      type: string          # Aztec state variable type (required)
      description: string   # Field purpose (required)
      visibility: enum      # public | internal (optional, default: public)

  private:
    - name: string          # Field name (required)
      type: string          # Aztec state variable type (required)
      description: string   # Field purpose (required)

Purpose: Contract storage layout
Required: At least one of public or private
Used By: scaffold (generates #[storage] struct)
Types:
  Public: PublicMutable<T, Context>, PublicImmutable<T, Context>, Map<K, V, Context>
  Private: PrivateMutable<Note, Context>, PrivateImmutable<Note, Context>, PrivateSet<Note, Context>
Example:
  public:
    - name: admin
      type: PublicMutable<AztecAddress, Context>
      description: Contract administrator address
```

#### `functions`
```yaml
functions:
  - name: string                    # Function name (required)
    kind: enum                      # private_function | public_function | utility (required)
    visibility: enum                # private | public | internal (required)
    mutability: enum                # pure | view | state_changing (required)
    description: string             # Function behavior (required)

    inputs:
      - name: string                # Parameter name (required)
        type: string                # Noir type (required)
        origin: enum                # private | public (required)
        description: string         # Parameter purpose (required)

    outputs:
      - name: string                # Return value name (optional)
        type: string                # Noir type (required)

    state_effects:
      reads: [string]               # Storage fields read
      writes: [string]              # Storage fields written
      nullifiers: [string]          # Nullifiers emitted
      enqueues: [string]            # Public functions enqueued (from private)

    test_guidance:
      happy_paths: [string]         # Successful scenarios
      negative_paths: [string]      # Failure scenarios
      fuzz_properties: [string]     # Invariants to fuzz test

Purpose: Function signatures, behavior, and testing
Required: name, kind, visibility, mutability, description
Used By: scaffold (generates function stubs), test generation
Attribute Mapping:
  kind: private_function → #[private]
  kind: public_function → #[public]
  kind: utility → #[utility] unconstrained
  visibility: internal → #[internal]
  mutability: view → #[view]
Example:
  - name: cast_vote
    kind: private_function
    visibility: private
    mutability: state_changing
    description: Submit encrypted vote for candidate
    inputs:
      - name: candidate
        type: Field
        origin: private
        description: Candidate identifier
    state_effects:
      nullifiers: [vote_nullifier (msg_sender + secret)]
      enqueues: [add_to_tally_public(candidate)]
    test_guidance:
      happy_paths:
        - Voter successfully casts vote
        - Tally increments correctly
      negative_paths:
        - Cannot vote twice (nullifier check)
        - Cannot vote after period ends
```

#### `flows`
```yaml
flows:
  - name: string                    # Flow identifier (required)
    description: string             # Flow purpose (required)
    trigger: string                 # What initiates flow (required)

    stages:
      - step: number                # Sequence number (required)
        function: string            # Function name (required)
        visibility: enum            # private | public (required)
        actor: string               # Who executes (required)
        notes_created: [string]     # Note types created (optional)
        notes_consumed: [string]    # Note types consumed (optional)
        nullifiers_emitted: [string] # Nullifiers emitted (optional)
        storage_reads: [string]     # Storage fields read (optional)
        storage_writes: [string]    # Storage fields written (optional)

Purpose: Multi-step sequences and state transitions
Required: name, description, trigger, stages
Used By: blueprint (diagrams), test generation (integration tests)
Example:
  - name: vote_lifecycle
    description: Complete voting flow from cast to tally
    trigger: User calls cast_vote
    stages:
      - step: 1
        function: cast_vote
        visibility: private
        actor: Voter
        nullifiers_emitted: [vote_nullifier]
      - step: 2
        function: add_to_tally_public
        visibility: public
        actor: Contract (enqueued)
        storage_reads: [vote_ended, tally]
        storage_writes: [tally]
```

#### `invariants`
```yaml
invariants:
  - id: string                      # Invariant identifier (required)
    description: string             # Invariant statement (required)
    scope: enum                     # global | per_function (required)
    enforcement:
      checked_in: [string]          # Functions that verify (required)
      proofs_required: [string]     # Proof types needed (optional)

Purpose: Global rules and correctness properties
Required: id, description, scope, enforcement.checked_in
Used By: test generation (property tests), documentation
Example:
  - id: INV-001
    description: Total tally never exceeds unique voter count
    scope: global
    enforcement:
      checked_in: [add_to_tally_public]
      proofs_required: [nullifier_uniqueness]
```

#### `external`
```yaml
external:
  contracts:
    - name: string                  # External contract name (required)
      address_source: enum          # deployment | constructor | storage (required)
      description: string           # Contract purpose (required)
      functions_used: [string]      # Which functions called (required)

Purpose: Cross-contract dependencies
Required: When contract calls other contracts
Used By: scaffold (import generation), documentation
Example:
  external:
    contracts:
      - name: Token
        address_source: constructor
        description: ERC20-like token for payments
        functions_used: [transfer, balance_of]
```

**Action:**
- Create comprehensive field reference in YAML meta-language section
- Include purpose, requirements, types, examples, and usage for each field
- Add "Used By" section to show which commands consume each field

---

### Task 1.3: Create V3 YAML Meta-Language Document
**Rationale:** Separate specification from command implementation

**Create:** `.claude/commands/v3/YAML_SPEC.md`

**Structure:**
```markdown
# Aztec Contract IR YAML Specification v0.1

## Overview
Purpose, scope, design principles

## Schema Version
version: 0.1 (current)

## Top-Level Structure
Complete schema with all fields

## Field Reference
### metadata
- Purpose
- Structure
- Required/Optional
- Example
- Used By

### contract
[...]

## Attribute Mapping
IR field values → Aztec/Noir attributes
Example: kind: private_function → #[private]

## Validation Rules
What makes a valid IR YAML

## Migration Guide
Changes from previous versions

## Examples
### Simple Contract (Tier 1)
Complete IR for escrow_contract

### Medium Contract (Tier 2)
Complete IR for private_voting_contract

### Complex Contract (Tier 3)
Complete IR excerpt for token_contract
```

**Action:**
- Extract YAML schema from blueprint.md
- Expand with comprehensive field documentation
- Add validation rules
- Include complete examples from exemplar contracts
- Save as standalone reference document

---

## 2. Blueprint Command Redesign

**File:** `.claude/commands/v3/blueprint.md`

### Task 2.1: Implement 5-Stage Architecture

**Modify command structure:**

**Stage 1: Interview/Discovery**
```markdown
## Stage 1: Interview/Discovery

**Your Task:**
Conduct conversational interview to understand contract requirements.

**Process:**
1. Ask clarifying questions about contract purpose
2. Listen to user answers
3. Ask follow-up questions if unclear
4. Suggest considerations: "Have you thought about X?" or "Should this use Y?"
5. Continue until you have complete understanding

**Questions to Ask:**
- What is the main purpose of this contract?
- Who are the actors/roles?
- What state needs to be stored?
- What functions are needed?
- Are there multi-step flows?
- What are the privacy requirements?
- What access controls are needed?
- What are the failure modes?

**AI Suggestions to Offer:**
- "For preventing double-actions, have you considered using nullifiers?"
- "Should the admin role be fixed or changeable?"
- "Would a Map be better than multiple storage fields here?"
- "What happens if a user tries to X after Y?"

**Output:**
Interview notes summarizing shared understanding.

**Approval Prompt:**
"Do I understand the requirements correctly? Please confirm or clarify."

**Next Stage:** If approved, proceed to Stage 2
```

**Stage 2: Initial Design Presentation**
```markdown
## Stage 2: Initial Design Presentation

**Your Task:**
Generate initial contract design in blueprint.md format.

**Reference Contracts:**
AZTEC_MONOREPO=${AZTEC_MONOREPO:-$HOME/nargo/github.com/AztecProtocol/aztec-packages/v2.0.2}
DOCS_CONTRACT=$AZTEC_MONOREPO/noir-projects/noir-contracts/contracts/docs/docs_example_contract

**ALWAYS read docs_example_contract first:**
Read $DOCS_CONTRACT/src/main.nr for authoritative patterns.

**Then select complexity-appropriate exemplar:**
Based on function count from interview:
- 1-3 functions: Read escrow_contract
- 4-8 functions: Read private_voting_contract
- 9+ functions: Read token_contract

**Generate Blueprint Sections:**
1. Contract Documentation (summary, motivation)
2. Interview Notes (Stage 1 summary)
3. Roles & Permissions
4. State Design (with rationale for each field)
5. Functions (signatures and behavior explanations)
6. Flows (narrative walkthroughs)
7. Test Planning (coverage matrix)
8. Invariants
9. YAML Specification (embedded IR)

**Blueprint Format:**
Use narrative, human-readable explanations.
Explain WHY design choices were made.
Reference docs_example_contract patterns.

**Output:**
Complete blueprint.md draft

**Approval Prompt:**
"Does this design match your vision? Please review and provide feedback."

**Next Stage:** Proceed to Stage 3 (iteration)
```

**Stage 3: Iteration/Refinement**
```markdown
## Stage 3: Iteration/Refinement

**Your Task:**
Refine design based on user feedback.

**User Responses:**
1. "Approved" → Proceed to Stage 4
2. "Change X to Y" → Update blueprint, return to Stage 2
3. "What about Z?" → Address concern, return to Stage 2

**Iteration Process:**
- Read user feedback carefully
- Make requested changes
- Re-read docs_example_contract if pattern changes needed
- Regenerate affected blueprint sections
- Present updated design

**Output:**
Refined blueprint.md

**Loop Until:**
User provides approval to proceed

**Next Stage:** When approved, proceed to Stage 4
```

**Stage 4: Generate Diagrams**
```markdown
## Stage 4: Generate Diagrams

**Your Task:**
Create sequence diagrams from approved design.

**Process:**
1. Identify key flows from approved blueprint
2. Generate Mermaid sequence diagrams
3. Add to blueprint.md Section 6 (Sequence Diagrams)

**Diagram Requirements:**
- One diagram per flow in flows section
- Show actors, functions, visibility transitions
- Annotate with notes about state changes
- Include nullifier emissions, enqueues

**Example:**
```mermaid
sequenceDiagram
    participant User
    participant Contract
    participant Sequencer

    User->>Contract: cast_vote(candidate)
    Note over Contract: Private execution
    Contract->>Contract: push_nullifier
    Contract->>Sequencer: enqueue add_to_tally_public
```

**Output:**
Blueprint.md with diagrams section added

**Approval Prompt:**
"Do these diagrams accurately represent the flows?"

**Iteration:**
Allow user to request diagram changes

**Next Stage:** When approved, proceed to Stage 5
```

**Stage 5: Finalization**
```markdown
## Stage 5: Finalization

**Your Task:**
Extract IR and save final artifacts.

**Process:**
1. User approves complete blueprint
2. Extract YAML from Section 9 of blueprint.md
3. Save YAML to separate file: `<contract-name>.aztec-spec.yaml`
4. Save blueprint.md
5. Confirm file locations

**Output Files:**
- `docs/blueprint.md` (human documentation)
- `specs/<contract-name>.aztec-spec.yaml` (machine IR)

**Confirmation Message:**
"Blueprint finalized. Files saved:
- docs/blueprint.md (human documentation)
- specs/<contract-name>.aztec-spec.yaml (machine IR)

Next steps:
- Review blueprint.md for design understanding
- Run: /v3:scaffold specs/<contract-name>.aztec-spec.yaml"

**Complete:** Blueprint process finished
```

**Action:**
- Rewrite blueprint.md command with 5 stages
- Add stage navigation logic
- Add approval prompts after each stage
- Implement state persistence for resume capability

---

### Task 2.2: Update Blueprint Template Structure

**Modify blueprint template to match new approach:**

**Old sections to REMOVE:**
- Collaboration Notes (now Interview Notes)
- BTT Seed (generated separately)

**New sections:**
```markdown
# ContractName Blueprint

## 0. Contract Documentation
Summary, motivation, design goals

## 1. Interview Notes
[Stage 1 conversation summary]

## 2. Roles & Permissions
[Human-readable role explanations]

## 3. State Design
[Narrative explanation of storage with rationale]

## 4. Functions
[Function-by-function explanation with behavior details]

## 5. Flows
[Narrative walkthrough of multi-step sequences]

## 6. Sequence Diagrams
[Mermaid diagrams - added in Stage 4]

## 7. Test Planning
[Coverage matrix, test scenarios]

## 8. Invariants
[Global rules and properties]

## 9. YAML Specification
[Complete IR - extracted in Stage 5]

## Review Checklist
- [ ] All roles defined
- [ ] Storage complete
- [ ] Functions cover operations
- [ ] Flows documented
- [ ] Tests planned
- [ ] Diagrams accurate
```

**Action:**
- Update blueprint_template section in command
- Ensure YAML section is extractable
- Add stage markers for when each section is generated

---

### Task 2.3: Add Exemplar Reading Logic

**Insert after Stage 1, before Stage 2:**

```markdown
## Exemplar Selection

Based on function count from interview, determine tier:

**Tier 0 (ALWAYS READ FIRST):**
Read $DOCS_CONTRACT/src/main.nr
Purpose: Authoritative patterns for attributes, storage, imports

**Tier 1 (1-3 functions):**
Read $APP_CONTRACTS/escrow_contract/src/main.nr
Pattern: Simple private functions, cross-contract calls

**Tier 2 (4-8 functions):**
Read $APP_CONTRACTS/private_voting_contract/src/main.nr
Pattern: Mixed private/public, internal functions, nullifiers

**Tier 3 (9+ functions):**
Read $APP_CONTRACTS/token_contract/src/main.nr
Pattern: Complex, full token standard

**Usage:**
1. Read docs_example_contract for storage type selection
2. Read docs_example_contract for import structure
3. Read tier-appropriate exemplar for function flow patterns
4. Model blueprint after exemplar structure
```

**Action:**
- Add exemplar selection logic
- Include path variables setup
- Add tier detection based on function count

---

## 3. Scaffold Command Updates

**File:** `.claude/commands/v3/scaffold.md`

### Task 3.1: Add docs_example_contract Reference

**Add to generation_rules section:**

```markdown
## Environment Setup {#env-setup}

AZTEC_MONOREPO=${AZTEC_MONOREPO:-$HOME/nargo/github.com/AztecProtocol/aztec-packages/v2.0.2}
DOCS_CONTRACT=$AZTEC_MONOREPO/noir-projects/noir-contracts/contracts/docs/docs_example_contract
APP_CONTRACTS=$AZTEC_MONOREPO/noir-projects/noir-contracts/contracts/app

## Reference Contract Reading {#reference-reading}

**ALWAYS read official docs contract first:**
Read $DOCS_CONTRACT/src/main.nr

**Purpose:**
- Authoritative attribute usage
- Correct import structure
- Storage type patterns
- Custom note/type examples

**Then read IR-specified exemplar** (if needed for additional patterns)
```

**Action:**
- Add environment variable setup
- Add docs_example_contract reading step
- Update all exemplar references to use variables

---

### Task 3.2: Update Attribute Validation

**Add comprehensive attribute taxonomy from ANALYSIS.md:**

```markdown
## Attribute Validation {#attribute-validation}

Validate all IR function attributes against this taxonomy:

**Function Attributes:**
- `kind: private_function` → `#[private]`
- `kind: public_function` → `#[public]`
- `kind: utility` → `#[utility] unconstrained fn`

**Visibility Modifiers:**
- `visibility: internal` → `#[internal]`
- `visibility: private/public` → (determined by kind)

**Mutability Modifiers:**
- `mutability: view` → `#[view]`
- `mutability: pure` → No modifier (implied)
- `mutability: state_changing` → No modifier (default)

**Function Combinations:**
- `kind: public_function` + initializer flag → `#[public] #[initializer]`
- `kind: private_function` + `visibility: internal` → `#[private] #[internal]`

**Storage Attributes:**
- Standard storage → `#[storage]`
- Manual init → `#[storage_no_init]`

**Source:** Validated against docs_example_contract and v2.0.2 stdlib
```

**Action:**
- Add attribute taxonomy section
- Add validation step before scaffold generation
- Reference docs_example_contract for confirmation

---

### Task 3.3: Update Test Pattern Extraction

**Modify test generation to reference exemplar tests:**

```markdown
## Test Pattern Extraction {#test-patterns}

**Read exemplar test patterns:**

**For Tier 2+ contracts:**
Read $APP_CONTRACTS/private_voting_contract/src/test/first.nr
Read $APP_CONTRACTS/private_voting_contract/src/test/utils.nr

**For Tier 3 contracts:**
Additionally read $APP_CONTRACTS/token_contract/src/test/utils.nr

**Extract patterns:**
- Utils: `setup()` function for env initialization
- Tests: `#[test]` structure, `#[test(should_fail_with = "...")]`
- Assertions: `env.call_private()`, `env.call_public()`, `env.public_context_at()`
- Storage reads: `context.storage_read(Contract::storage_layout().field.slot)`

**Apply to generated tests:**
Use extracted patterns for test file structure.
```

**Action:**
- Add test pattern reading logic
- Update test templates to use exemplar patterns
- Reference docs_example_contract for storage access patterns

---

## 4. Implement Command Updates

**File:** `.claude/commands/v3/implement.md`

### Task 4.1: Add docs_example_contract Reference

**Add to context section:**

```markdown
## Reference Contracts

**ALWAYS reference docs_example_contract for patterns:**
Read $DOCS_CONTRACT/src/main.nr

**Use for:**
- Note encryption: `encode_and_encrypt_note(&mut context, recipient)`
- Storage operations: `get_note()`, `replace()`, `is_initialized()`
- Custom note implementations
- State variable initialization
```

**Action:**
- Add docs_example_contract reference
- Update pattern examples to cite docs_example_contract
- Add tier-based exemplar reading for complex implementations

---

### Task 4.2: Update Implementation Patterns

**Add pattern library from docs_example_contract:**

```markdown
## Implementation Patterns

**From docs_example_contract:**

### Note Encryption
```noir
storage.field.initialize(note).emit(encode_and_encrypt_note(&mut context, recipient));
```

### Note Replacement
```noir
let old_note = storage.field.get_note().note;
storage.field.replace(new_note).emit(encode_and_encrypt_note(&mut context, recipient));
```

### State Check
```noir
if !storage.field.is_initialized() {
    // Handle uninitialized state
}
```

### Note Filtering
```noir
let mut options = NoteViewerOptions::new();
storage.set.view_notes(options.select(CardNote::properties().field, comparator, value))
```

**Action:**
- Extract implementation patterns from docs_example_contract
- Categorize by operation type
- Add to implement command reference section
```

---

## 5. Validate Command Updates

**File:** `.claude/commands/v3/validate.md`

### Task 5.1: Add IR Validation

**Add section for validating IR YAML:**

```markdown
## IR Validation

**Validate .aztec-spec.yaml against schema:**

1. Required fields present (version, contract, functions)
2. Function attributes valid (check against taxonomy)
3. Storage types correct (reference docs_example_contract)
4. Flows reference existing functions
5. Invariants reference existing functions

**Report Issues:**
- Missing required fields
- Invalid attribute combinations
- Undefined function references
- Type mismatches
```

**Action:**
- Add IR validation section
- Create validation checklist
- Add reference to YAML_SPEC.md

---

### Task 5.2: Update Scaffold Validation

**Add docs_example_contract pattern checking:**

```markdown
## Scaffold Validation

**Check generated code against docs_example_contract patterns:**

1. Import structure matches docs_example_contract
2. Storage struct follows docs_example_contract conventions
3. Attributes match IR specification
4. Function signatures correct
5. Note handling follows docs_example_contract patterns

**Validation:**
- Read generated main.nr
- Compare against docs_example_contract structure
- Report deviations
```

**Action:**
- Add pattern validation step
- Reference docs_example_contract for correct patterns

---

## 6. Documentation & Constitution

### Task 6.1: Create V3 Constitution

**File:** `.claude/commands/v3/CONSTITUTION.md`

**Content:**
```markdown
# V3 Command Architecture Constitution

## Core Principles

1. **Separation of Concerns**
   - Blueprint.md = Human documentation
   - .aztec-spec.yaml = Machine IR
   - Diagrams = Visualization artifacts

2. **Staged Collaboration**
   - 5 stages with approval gates
   - Iterative refinement
   - No all-or-nothing generation

3. **Authoritative Reference**
   - docs_example_contract is primary source
   - 4-tier exemplar system
   - Always validate against official patterns

4. **Version Agnostic IR**
   - IR describes WHAT, not HOW
   - No syntax specifics in IR
   - Single abstraction level

## Command Flow

/v3:blueprint → blueprint.md + .aztec-spec.yaml
/v3:scaffold .aztec-spec.yaml → src/main.nr + src/test/*.nr
/v3:implement → Fill TODOs in scaffolds
/v3:validate → Check correctness

## File Artifacts

- `docs/blueprint.md` - Human documentation with narrative
- `specs/*.aztec-spec.yaml` - Machine-readable IR
- `src/main.nr` - Contract scaffold
- `src/test/*.nr` - Test scaffolds
- `.tree` files - BTT test structure

## Exemplar Hierarchy

Tier 0: docs_example_contract (ALWAYS READ FIRST)
Tier 1: escrow_contract (1-3 functions)
Tier 2: private_voting_contract (4-8 functions)
Tier 3: token_contract (9+ functions)

## Environment Variables

AZTEC_MONOREPO=${AZTEC_MONOREPO:-$HOME/nargo/github.com/AztecProtocol/aztec-packages/v2.0.2}
DOCS_CONTRACT=$AZTEC_MONOREPO/noir-projects/noir-contracts/contracts/docs/docs_example_contract
APP_CONTRACTS=$AZTEC_MONOREPO/noir-projects/noir-contracts/contracts/app

## Design Decisions

### Why Staged Blueprint?
Catch issues early, iterative refinement, approval gates

### Why docs_example_contract?
Official Aztec team contract, guaranteed correct, includes all patterns

### Why Separate IR?
Blueprint = human, IR = machine. Clear purposes, clean separation

### Why 4 Tiers?
Progressive complexity, appropriate pattern matching, prevents over/under-engineering
```

**Action:**
- Create V3 constitution document
- Define core principles
- Document design decisions
- Add quick reference sections

---

### Task 6.2: Update Command Descriptions

**Update frontmatter in all V3 commands:**

```markdown
---
description: [Updated description mentioning staged approach / docs_example_contract]
argument-hint: [Updated with any new flags]
allowed-tools: [Ensure correct tools listed]
---
```

**Action:**
- Update blueprint.md description to mention "5-stage interactive"
- Update scaffold.md to mention "docs_example_contract patterns"
- Update implement.md to reference exemplars
- Update validate.md to include IR validation

---

### Task 6.3: Create V3 README

**File:** `.claude/commands/v3/README.md`

**Content:**
```markdown
# V3 Command Architecture

## Overview
Staged, interactive IR-driven Aztec Noir development workflow

## Commands

### /v3:blueprint
5-stage interactive blueprint generation
Stages: Interview → Design → Iterate → Diagrams → Finalize
Output: blueprint.md + .aztec-spec.yaml

### /v3:scaffold
Generate contract + test scaffolds from IR
Input: .aztec-spec.yaml
Output: src/main.nr, src/test/*.nr

### /v3:implement
Fill TODO implementations in scaffolds
Input: scaffolded files
Output: implemented functions

### /v3:validate
Validate IR, scaffolds, and implementations
Input: any V3 artifacts
Output: validation report

## Quick Start

```bash
# 1. Create blueprint interactively
/v3:blueprint

# 2. Generate scaffolds
/v3:scaffold specs/MyContract.aztec-spec.yaml

# 3. Implement TODOs
/v3:implement

# 4. Validate
/v3:validate
```

## Key Concepts

**Blueprint:** Human-readable design document with narrative
**IR:** Machine-readable YAML specification
**Exemplars:** Reference contracts (docs_example_contract + 3 tiers)
**Stages:** Approval gates in blueprint generation

## Documentation

- `ANALYSIS.md` - Exemplar analysis, scaffold design
- `STAGED_BLUEPRINT.md` - Blueprint architecture
- `YAML_SPEC.md` - IR schema reference
- `CONSTITUTION.md` - V3 principles
- `V3_TASKS.md` - Implementation checklist (this tracking doc)

## Changes from V2

1. Staged blueprint (was: all-at-once)
2. Separate IR file (was: embedded only)
3. 4-tier exemplars (was: generic examples)
4. docs_example_contract primary reference (was: none)
5. Dynamic paths (was: hardcoded)
```

**Action:**
- Create V3 README
- Add quick start guide
- Link to all documentation
- Explain changes from V2

---

## Task Summary Matrix

| Category | Task | File(s) | Status | Priority |
|----------|------|---------|--------|----------|
| **YAML Meta-Language** | 1.1: Remove non-IR fields | v2/blueprint.md | TODO | HIGH |
| | 1.2: Document fields comprehensively | v2/blueprint.md | TODO | HIGH |
| | 1.3: Create YAML_SPEC.md | v3/YAML_SPEC.md | TODO | HIGH |
| **Blueprint Redesign** | 2.1: Implement 5-stage architecture | v3/blueprint.md | TODO | HIGH |
| | 2.2: Update blueprint template | v3/blueprint.md | TODO | HIGH |
| | 2.3: Add exemplar reading logic | v3/blueprint.md | TODO | HIGH |
| **Scaffold Updates** | 3.1: Add docs_example reference | v3/scaffold.md | TODO | MEDIUM |
| | 3.2: Update attribute validation | v3/scaffold.md | TODO | MEDIUM |
| | 3.3: Update test pattern extraction | v3/scaffold.md | TODO | MEDIUM |
| **Implement Updates** | 4.1: Add docs_example reference | v3/implement.md | TODO | LOW |
| | 4.2: Update implementation patterns | v3/implement.md | TODO | LOW |
| **Validate Updates** | 5.1: Add IR validation | v3/validate.md | TODO | MEDIUM |
| | 5.2: Update scaffold validation | v3/validate.md | TODO | LOW |
| **Documentation** | 6.1: Create CONSTITUTION.md | v3/CONSTITUTION.md | TODO | HIGH |
| | 6.2: Update command descriptions | v3/*.md | TODO | LOW |
| | 6.3: Create README.md | v3/README.md | TODO | MEDIUM |

---

## Implementation Order

### Phase 1: Foundation (HIGH Priority)
1. Task 1.3: Create YAML_SPEC.md (standalone IR reference)
2. Task 1.1: Remove non-IR fields from blueprint.md
3. Task 1.2: Document IR fields comprehensively
4. Task 6.1: Create CONSTITUTION.md

### Phase 2: Blueprint (HIGH Priority)
5. Task 2.1: Implement 5-stage architecture
6. Task 2.2: Update blueprint template
7. Task 2.3: Add exemplar reading logic

### Phase 3: Scaffold (MEDIUM Priority)
8. Task 3.1: Add docs_example reference
9. Task 3.2: Update attribute validation
10. Task 3.3: Update test pattern extraction
11. Task 5.1: Add IR validation to validate command

### Phase 4: Supporting Commands (LOW-MEDIUM Priority)
12. Task 4.1: Add docs_example reference to implement
13. Task 4.2: Update implementation patterns
14. Task 5.2: Update scaffold validation
15. Task 6.3: Create README.md
16. Task 6.2: Update command descriptions

---

## Verification Checklist

After implementation, verify:

- [ ] YAML_SPEC.md exists and is comprehensive
- [ ] Blueprint command has 5 stages with approval gates
- [ ] All commands reference docs_example_contract
- [ ] Exemplar reading uses $AZTEC_MONOREPO variables
- [ ] IR only contains architecture (no artifacts)
- [ ] Blueprint.md and .aztec-spec.yaml are separate files
- [ ] Scaffold validates attributes against taxonomy
- [ ] Test generation uses exemplar patterns
- [ ] Validate command checks IR correctness
- [ ] CONSTITUTION.md documents all design decisions
- [ ] README.md provides quick start guide
- [ ] All command descriptions updated

---

**End of Task List**