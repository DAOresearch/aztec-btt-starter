# Staged Blueprint Design

**Date:** 2025-09-28
**Context:** Redesigning `/v3:blueprint` for staged, interactive IR generation

---

## Problem Statement

Current blueprint command generates everything at once without approval points or iteration cycles.

**Issues:**
1. No back-and-forth between user and AI
2. Cannot refine design incrementally
3. All-or-nothing approach
4. No conversational discovery phase

---

## Blueprint vs IR

### Blueprint (`.md` file)
**Human-readable documentation with:**
- Narrative explanations of design decisions
- Expanded descriptions of state, functions, flows
- Sequence diagrams (Mermaid)
- Test planning discussions
- Embedded IR YAML (in code block)

**Example:**
```markdown
## State Design

### Admin Field
The admin field stores the contract administrator's address using
PublicMutable<AztecAddress>. This role is set during initialization
and has exclusive privileges to end voting. We chose PublicMutable
because the admin address is public information and needs to be
readable by all participants to verify authorization...

### Tally Mapping
The tally uses Map<Field, PublicMutable<Field>> to track votes
per candidate. Each candidate ID maps to their vote count...
```

### IR (`.aztec-spec.yaml` file)
**Machine-readable specification for code generation:**
- Compressed structured data
- No explanations or narrative
- Used by scaffold command to generate Noir code

**Example:**
```yaml
state:
  public:
    - name: admin
      type: PublicMutable<AztecAddress>
      description: Contract administrator
    - name: tally
      type: Map<Field, PublicMutable<Field>>
      description: Vote counts per candidate
```

**Relationship:**
- Blueprint contains IR (embedded in markdown code block)
- At finalization, IR is extracted to separate `.aztec-spec.yaml` file
- Blueprint is for humans, IR is for machines

---

## The 5 Stages

### Stage 1: Interview/Discovery

**Process:**
1. AI asks clarifying questions about contract purpose
2. User provides answers
3. AI asks follow-up questions if unclear
4. AI suggests considerations: "Have you thought about access control?" or "Should this use a Map?"
5. Back-and-forth conversation until shared understanding

**Output:** Notes/summary of interview (not structured yet)

**Example Exchange:**
```
AI: What is the main purpose of this contract?
User: A private voting system where votes are anonymous but tallies are public.

AI: How do you prevent users from voting multiple times?
User: Using nullifiers.

AI: Should the admin role be fixed at deployment or changeable?
User: Fixed at deployment.

AI: Have you considered what happens if a user tries to vote after the voting period ends?
User: Good point - we need to check vote_ended flag.
```

**Approval:** User confirms AI understands requirements

---

### Stage 2: Initial Design Presentation

**Process:**
1. AI generates initial design covering:
   - Contract metadata
   - Roles and permissions
   - State (storage fields)
   - Functions (signatures and behavior)
   - Flows (multi-step sequences)
2. AI writes this in blueprint markdown format (human-readable)
3. Presents to user for review

**Output:** Draft blueprint.md with design sections

**Blueprint Structure:**
```markdown
# PrivateVoting Contract Blueprint

## 0. Contract Documentation
Summary, motivation, references

## 1. Roles
- Admin: can end voting
- Voter: can cast vote (once)

## 2. State Design
### Public Storage
- admin: PublicMutable<AztecAddress>
- tally: Map<Field, PublicMutable<Field>>
- vote_ended: PublicMutable<bool>

### Private Storage
- vote_nullifiers: (implicit via context.push_nullifier)

## 3. Functions
### constructor
- Kind: public, initializer
- Sets admin address
- Initializes vote_ended = false

### cast_vote
- Kind: private
- Input: candidate (Field)
- Emits nullifier to prevent double voting
- Enqueues add_to_tally_public

### add_to_tally_public
- Kind: public, internal
- Increments tally[candidate]
- Checks vote_ended == false

## 4. Flows
### Vote Lifecycle
1. Voter calls cast_vote (private)
2. Nullifier emitted
3. add_to_tally_public enqueued (public)
4. Tally incremented

## 5. YAML Specification
```yaml
version: 0.1
metadata:
  name: PrivateVoting
contract:
  name: PrivateVoting
  type: contract
...
```
```

**Approval:** User reviews design

---

### Stage 3: Iteration/Refinement

**Process:**
1. User reviews Stage 2 design
2. User responds:
   - **"Approved, move to next stage"** → Go to Stage 4
   - **"Change X to Y"** → AI updates design, returns to Stage 2
   - **"What about Z?"** → AI addresses concern, returns to Stage 2
3. Loop between Stage 2 and Stage 3 until approved

**Output:** Refined blueprint.md

**Example Feedback:**
```
User: The tally should be private, not public.

AI: Understood. I'll change tally to use PrivateSet<VoteNote>
instead of Map<Field, PublicMutable<Field>>. This means:
- Vote counts will be encrypted
- Only authorized roles can read totals
- We'll need an unconstrained get_tally function
Should I also add a role for "TallyReader"?

User: Yes, add TallyReader role.

AI: [Updates blueprint with changes, presents revised Stage 2]
```

**Approval:** User confirms design is correct

---

### Stage 4: Generate Diagrams

**Process:**
1. AI generates sequence diagrams from approved design
2. Adds Mermaid diagrams to blueprint markdown
3. Presents diagrams to user

**Output:** Blueprint.md with sequence diagrams section

**Example Diagram Section:**
```markdown
## 6. Sequence Diagrams

### Vote Casting Flow
```mermaid
sequenceDiagram
    participant Voter
    participant PrivateVoting
    participant Sequencer

    Voter->>PrivateVoting: cast_vote(candidate)
    Note over PrivateVoting: Private execution
    PrivateVoting->>PrivateVoting: push_nullifier(voter_secret)
    PrivateVoting->>Sequencer: enqueue add_to_tally_public(candidate)
    Note over Sequencer: Public execution
    Sequencer->>PrivateVoting: add_to_tally_public(candidate)
    PrivateVoting->>PrivateVoting: tally[candidate] += 1
```
```

**Iteration:**
- User can request diagram changes
- AI regenerates diagrams
- Loop until approved

**Approval:** User confirms diagrams are correct

---

### Stage 5: Finalization

**Process:**
1. User approves complete blueprint (design + diagrams)
2. AI extracts IR YAML from blueprint markdown
3. AI writes IR to separate `contract.aztec-spec.yaml` file
4. Both files saved

**Output:**
- `blueprint.md` (complete human documentation)
- `contract.aztec-spec.yaml` (machine-readable IR)

**File Locations:**
```
project/
├── docs/
│   └── blueprint.md           # Human documentation
└── specs/
    └── contract.aztec-spec.yaml   # Machine IR
```

**What Happens Next:**
```bash
# Human reads blueprint.md to understand design
# Machine consumes contract.aztec-spec.yaml

/v3:scaffold specs/contract.aztec-spec.yaml
# → Generates src/main.nr and src/test/*.nr
```

---

## Stage Flow Diagram

```
┌─────────────────────────────────────┐
│ Stage 1: Interview/Discovery        │
│ - AI asks questions                 │
│ - User answers                      │
│ - AI suggests considerations        │
│ - Back-and-forth until clear        │
└─────────────────────────────────────┘
              ↓ [User: understood]
┌─────────────────────────────────────┐
│ Stage 2: Initial Design             │
│ - AI generates design               │
│ - Writes blueprint.md (human text)  │
│ - Includes embedded IR YAML         │
└─────────────────────────────────────┘
              ↓
┌─────────────────────────────────────┐
│ Stage 3: Iteration                  │
│ - User reviews                      │
│ - Requests changes OR approves      │
│ - Loop back to Stage 2 if changes   │
└─────────────────────────────────────┘
              ↓ [User: approved]
┌─────────────────────────────────────┐
│ Stage 4: Generate Diagrams          │
│ - AI creates sequence diagrams      │
│ - Adds to blueprint.md              │
│ - User reviews/approves             │
└─────────────────────────────────────┘
              ↓ [User: approved]
┌─────────────────────────────────────┐
│ Stage 5: Finalization               │
│ - Extract IR YAML from blueprint    │
│ - Write to .aztec-spec.yaml         │
│ - Save both files                   │
└─────────────────────────────────────┘
              ↓
         [COMPLETE]
    - blueprint.md (human docs)
    - contract.aztec-spec.yaml (machine IR)
```

---

## Blueprint Markdown Structure

```markdown
# ContractName Blueprint

## 0. Contract Documentation
- Summary & motivation
- References to similar contracts
- Design goals

## 1. Interview Notes
[Optional: Summary of Stage 1 conversation]

## 2. Roles & Permissions
- Role 1: description, privileges, constraints
- Role 2: description, privileges, constraints

## 3. State Design
### Public Storage
Explanation of public fields with rationale

### Private Storage
Explanation of private fields with rationale

## 4. Functions
### function_name_1
- Description
- Signature
- Behavior explanation
- State effects

### function_name_2
[...]

## 5. Flows
### Flow 1: Name
Narrative walkthrough of multi-step sequence

### Flow 2: Name
[...]

## 6. Sequence Diagrams
```mermaid
[diagram 1]
```

```mermaid
[diagram 2]
```

## 7. Test Planning
- Coverage matrix
- Happy paths
- Negative paths
- Fuzz properties

## 8. Invariants
- INV-001: description
- INV-002: description

## 9. YAML Specification
```yaml
version: 0.1
metadata: {...}
contract: {...}
roles: [...]
state: {...}
functions: [...]
flows: [...]
invariants: [...]
```

## Review Checklist
- [ ] All roles defined
- [ ] Storage matches requirements
- [ ] Functions cover all operations
- [ ] Flows are complete
- [ ] Tests planned
```

---

## IR YAML Structure

```yaml
version: 0.1

metadata:
  name: string
  author: string
  description: string

contract:
  name: string
  type: contract | library
  path: string
  aztec_kind: private_contract | public_contract | hybrid
  description: string

roles:
  - name: string
    description: string
    privileges: [actions]
    constraints: [rules]

state:
  public:
    - name: string
      type: string
      description: string
  private:
    - name: string
      type: string
      description: string

functions:
  - name: string
    kind: private_function | public_function | utility
    visibility: private | public | internal
    mutability: pure | view | state_changing
    description: string
    inputs:
      - name: string
        type: string
        origin: private | public
        description: string
    outputs:
      - name: string
        type: string
    state_effects:
      reads: [field_names]
      writes: [field_names]
      nullifiers: [descriptions]
      enqueues: [function_calls]
    test_guidance:
      happy_paths: [scenarios]
      negative_paths: [scenarios]
      fuzz_properties: [properties]

flows:
  - name: string
    description: string
    trigger: string
    stages:
      - step: number
        function: string
        visibility: private | public
        actor: string
        notes_created: [note_types]
        notes_consumed: [note_types]
        nullifiers_emitted: [descriptions]
        storage_reads: [field_names]
        storage_writes: [field_names]

invariants:
  - id: string
    description: string
    scope: global | per_function
    enforcement:
      checked_in: [function_names]
      proofs_required: [proof_types]
```

---

## Implementation Notes

### State Persistence
Between stages, save progress:
```
.claude/blueprints/<contract-name>/
├── state.json           # Current stage, approval status
├── interview.md         # Stage 1 notes
├── blueprint.md         # Stages 2-4 working document
└── contract.aztec-spec.yaml  # Stage 5 final IR
```

### Command Flags
```bash
/v3:blueprint                    # Start from Stage 1
/v3:blueprint --continue         # Resume from saved state
/v3:blueprint --stage 3          # Jump to specific stage
/v3:blueprint --source contract.nr  # Start with source analysis
```

### User Approval Prompts
```
Stage 1 → "Do I understand the requirements correctly?"
Stage 2 → "Does this design match your vision?"
Stage 3 → "Any changes needed?" [loop or continue]
Stage 4 → "Do these diagrams accurately represent the flows?"
Stage 5 → "Ready to finalize and extract IR?"
```

---

## Comparison: Old vs New

### V2 Approach
```
/v2:blueprint contract.nr
→ Generates entire blueprint.md (20KB) at once
→ No conversation, no approval points
→ User reads massive document and finds issues
→ Must regenerate entire thing to fix
```

### V3 Approach
```
/v3:blueprint contract.nr

Stage 1: Interview (conversational)
  ↓
Stage 2: Present design (review)
  ↓
Stage 3: Iterate (refine)
  ↓
Stage 4: Add diagrams (visual validation)
  ↓
Stage 5: Extract IR (finalize)

→ Incremental validation
→ Catch issues early
→ Collaborative design process
→ Clean separation: blueprint.md (human) + .aztec-spec.yaml (machine)
```

---

## Benefits

**Human-AI Collaboration:**
- Conversational discovery phase
- AI suggests considerations during interview
- Iterative refinement with approval gates
- AI adapts to user feedback

**Clean Artifacts:**
- Blueprint = expanded human documentation
- IR = compressed machine specification
- Diagrams generated from design (not manual)
- Clear purpose for each file

**Error Prevention:**
- Catch misunderstandings early (Stage 1)
- Validate design before generating code (Stages 2-3)
- Visual confirmation via diagrams (Stage 4)
- Only finalize when everything approved (Stage 5)

**Efficient Workflow:**
- Don't generate code until design is solid
- IR extraction is final mechanical step
- Blueprint serves as living documentation
- Scaffold command consumes IR (not blueprint)

---

**End of Document**