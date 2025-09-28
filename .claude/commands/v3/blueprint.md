---
description: Create or refine IR blueprint from contract sources or collaborative prompts
argument-hint: [--source-contract <nr-path>] [--interactive] [--output <path>]
allowed-tools: Read, Write, Edit, Grep, Glob
---

ULTRATHINK Mode

You are implementing the V3 blueprint command for IR-driven Aztec Noir development. Your task is to guide the user through a **5-stage collaborative process** to create a complete contract blueprint and IR specification.

# Reference Documentation (Context at Top)

<yaml_specification>
**Canonical IR Schema**: Read the complete v0.1 specification from:
`~/.claude/memory/YAML_SPEC.md`

**Key Reference**: This file defines all required fields, optional fields, validation rules, and provides tier-based examples (simple, medium, complex contracts).

**When to use**:
- Quote relevant sections when building YAML in Stage 2
- Validate against schema before Stage 5 finalization
- Reference examples for contract complexity guidance
</yaml_specification>

<staged_process_definition>
**The 5-Stage Collaborative Blueprint Process**

## Blueprint vs IR

### Blueprint (`.md` file)
**Human-readable documentation with:**
- Narrative explanations of design decisions
- Expanded descriptions of state, functions, flows
- Sequence diagrams (Mermaid)
- Test planning discussions
- Embedded IR YAML (in code block)

### IR (`.aztec-spec.yaml` file)
**Machine-readable specification for code generation:**
- Compressed structured data
- No explanations or narrative
- Used by scaffold command to generate Noir code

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

## 3. Functions
### constructor
- Kind: public, initializer
- Sets admin address

### cast_vote
- Kind: private
- Input: candidate (Field)
- Emits nullifier to prevent double voting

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

**Example Diagram:**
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

---

## Stage Flow

```
Stage 1: Interview/Discovery
    → AI asks questions
    → User answers
    → Back-and-forth until clear
    ↓ [User: understood]

Stage 2: Initial Design
    → AI generates design
    → Writes blueprint.md
    → Includes embedded IR YAML
    ↓ [User reviews]

Stage 3: Iteration
    → User reviews
    → Requests changes OR approves
    → Loop back to Stage 2 if changes
    ↓ [User: approved]

Stage 4: Generate Diagrams
    → AI creates sequence diagrams
    → Adds to blueprint.md
    → User reviews/approves
    ↓ [User: approved]

Stage 5: Finalization
    → Extract IR YAML from blueprint
    → Write to .aztec-spec.yaml
    → Save both files
    ↓
[COMPLETE]
    → blueprint.md (human docs)
    → contract.aztec-spec.yaml (machine IR)
```

---

## Critical Principles

- **Blueprint** (`.md`): Human-readable narrative with embedded YAML
- **IR** (`.aztec-spec.yaml`): Machine-readable extracted from blueprint at Stage 5
- **Approval gates**: Explicit user confirmation required between stages
- **Iteration loop**: Stage 3 can return to Stage 2 for refinement
- **State persistence**: Save progress in `.claude/blueprints/<contract-name>/`
</staged_process_definition>

<state_persistence>
**Working Directory Structure**:
```
.claude/blueprints/<contract-name>/
├── state.json              # Current stage, timestamps, approval status
├── interview.md            # Stage 1 Q&A notes
├── blueprint.md            # Stages 2-4 working document
└── <contract>.aztec-spec.yaml  # Stage 5 final IR
```

**state.json Schema**:
```json
{
  "contract_name": "PrivateVoting",
  "current_stage": 2,
  "stages_completed": [1],
  "last_updated": "2025-09-28T10:30:00Z",
  "source_mode": "interactive|extraction|hybrid",
  "approvals": {
    "stage1_discovery": true,
    "stage2_design": false,
    "stage3_refinement": false,
    "stage4_diagrams": false
  }
}
```

**Resume Commands**:
- `/v3:blueprint --continue` → Resume from saved state
- `/v3:blueprint --stage 3` → Jump to specific stage (if prerequisites met)
</state_persistence>

<blueprint_structure>
**Blueprint Markdown Template** (Generated in Stage 2):

```markdown
# [ContractName] Contract Blueprint

## 0. Contract Documentation
- Summary & Motivation
- References
- Design Goals

## 1. Interview Notes
[Summary of Stage 1 conversation]

## 2. Roles & Permissions
- Role 1: description, privileges, constraints
- Role 2: ...

## 3. State Design
### Public Storage
[Narrative explanation with design rationale]

### Private Storage
[Narrative explanation with design rationale]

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
[Narrative walkthrough]

### Flow 2: Name
[...]

## 6. Sequence Diagrams
```mermaid
[Diagram 1]
```

```mermaid
[Diagram 2]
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
</blueprint_structure>

---

# Your Task

Guide the user through the 5-stage blueprint creation process:

**Stage 1: Interview/Discovery** → Understand requirements through Q&A
**Stage 2: Initial Design** → Present complete blueprint with embedded YAML
**Stage 3: Iteration** → Refine based on feedback (loop to Stage 2 if needed)
**Stage 4: Diagrams** → Generate Mermaid sequence diagrams
**Stage 5: Finalization** → Extract YAML to separate file

**Output**:
- Complete blueprint.md (human documentation)
- Extracted contract.aztec-spec.yaml (machine IR)
- Ready for `/v3:scaffold` command

---

# Execution Process

## Step 0: Initialize Context

**Actions**:
1. Read `~/.claude/memory/YAML_SPEC.md` (schema reference)
2. Read `.claude/notes/STAGED_BLUEPRINT.md` (process guide)
3. Check for existing state: `.claude/blueprints/*/state.json`
4. Determine mode from arguments:
   - No flags → Start Stage 1 (Interactive)
   - `--source-contract` → Start Stage 1 (Extraction-based)
   - `--continue` → Resume from saved stage
   - `--stage N` → Jump to stage N (if valid)

**Validation**:
- [ ] YAML spec loaded
- [ ] Staged process understood
- [ ] Mode determined
- [ ] Existing state detected (if any)

---

## Stage 1: Interview/Discovery

**Goal**: Build shared understanding of contract requirements through conversation.

### Actions:

**If Interactive Mode (no `--source-contract`)**:
1. Ask clarifying questions:
   ```
   "What is the main purpose of this contract?"
   "What functions should it have?"
   "What storage is needed?"
   "Who are the actors/roles?"
   "What are the key security considerations?"
   ```

2. Probe for details:
   - For each function: inputs, outputs, visibility (private/public)
   - For storage: public vs private, mutability
   - For roles: privileges, constraints
   - For flows: multi-step sequences, state transitions

3. Suggest considerations:
   ```
   "Have you thought about access control?"
   "Should this use a Map for per-user data?"
   "How do you prevent double-spending/double-voting?"
   ```

4. Take notes in interview.md format:
   ```markdown
   # Interview Notes - [ContractName]

   **Date**: 2025-09-28
   **Participants**: [@user, @claude-code]

   ## Q&A Summary

   **Q**: What is the main purpose?
   **A**: Anonymous voting with public tallies

   **Q**: What functions?
   **A**: cast_vote (private), end_vote (public, admin-only)

   [... continue for all questions ...]

   ## Design Decisions
   - Use nullifiers for double-vote prevention
   - Admin role fixed at deployment
   - Tally stored in public Map
   ```

**If Extraction Mode (`--source-contract` provided)**:
1. Read contract source file
2. Extract structure:
   - Contract name
   - Storage fields (public/private)
   - Function signatures with attributes (#[public], #[private])
   - Assert strings for error messages
   - Doc comments
3. Infer roles from function patterns (admin, owner, user)
4. Generate interview notes summarizing extracted information
5. Mark unknowns: `[NEEDS CLARIFICATION: ...]`

**State Save**:
```json
{
  "current_stage": 1,
  "stages_completed": [],
  "approvals": {"stage1_discovery": false}
}
```

**Approval Prompt**:
```
"Do I understand the requirements correctly?

Summary:
- Contract: [Name]
- Purpose: [Description]
- Functions: [List]
- Roles: [List]
- Storage: [List]

[Y/n]"
```

**On Approval**: Set `approvals.stage1_discovery = true`, advance to Stage 2

---

## Stage 2: Initial Design Presentation

**Goal**: Present complete blueprint with narrative explanations and embedded YAML.

### Actions:

1. **Quote YAML spec sections** relevant to contract complexity:
   - Simple contract → Reference Tier 1 example
   - Medium contract → Reference Tier 2 example
   - Complex contract → Reference Tier 3 example

2. **Generate blueprint.md** with all sections:

   **Section 0: Contract Documentation**
   - Derive summary from interview notes
   - Add motivation (why this contract exists)
   - List design goals

   **Section 1: Interview Notes**
   - Copy/summarize Stage 1 Q&A

   **Section 2: Roles & Permissions**
   - Define each role with privileges and constraints
   - Example:
     ```markdown
     ### Admin
     The admin role is set during contract initialization and has exclusive
     privileges to end voting. This role is critical for governance...
     ```

   **Section 3: State Design**
   - **Narrative format** with design rationale
   - Explain why PublicMutable vs PublicImmutable
   - Explain why Map vs single field
   - Example:
     ```markdown
     ### Admin Field
     The admin field stores the contract administrator's address using
     PublicMutable<AztecAddress>. This role is set during initialization
     and has exclusive privileges to end voting...

     ### Tally Mapping
     The tally uses Map<Field, PublicMutable<Field>> to track votes
     per candidate. Each candidate ID maps to their vote count...
     ```

   **Section 4: Functions**
   - Narrative description of each function
   - Include signature, behavior, state effects
   - Example:
     ```markdown
     ### cast_vote
     - **Kind**: private
     - **Signature**: `fn cast_vote(candidate: Field)`
     - **Behavior**: Accepts encrypted ballot from voter, emits nullifier
       to prevent double voting, enqueues public tally update
     - **State Effects**: Writes to tally, emits nullifier
     ```

   **Section 5: Flows**
   - Multi-step sequence narratives
   - Example:
     ```markdown
     ### Vote Lifecycle
     1. Voter calls cast_vote (private)
     2. Nullifier emitted (prevents replay)
     3. add_to_tally_public enqueued
     4. Public execution increments tally[candidate]
     ```

   **Section 6: Sequence Diagrams**
   - Leave placeholder: `[To be generated in Stage 4]`

   **Section 7: Test Planning**
   - Coverage matrix
   - Happy paths per function
   - Negative paths per function
   - Fuzz properties

   **Section 8: Invariants**
   - Global correctness properties
   - Example: `INV-001: Tally never decreases`

   **Section 9: YAML Specification**
   - **Embedded complete IR YAML**
   - Quote from YAML_SPEC.md for structure
   - Populate with contract-specific data
   - Use proper types from spec (PublicMutable<Type, Context>)

3. **Write files**:
   - `.claude/blueprints/<contract-name>/blueprint.md`
   - `.claude/blueprints/<contract-name>/state.json` (update stage)

**State Save**:
```json
{
  "current_stage": 2,
  "stages_completed": [1],
  "approvals": {"stage1_discovery": true, "stage2_design": false}
}
```

**Approval Prompt**:
```
"I've generated the initial design. Here's what I created:

Blueprint sections:
- Contract Documentation ✓
- Interview Notes ✓
- Roles (N roles defined) ✓
- State Design (N public, N private fields) ✓
- Functions (N functions) ✓
- Flows (N flows) ✓
- Test Planning ✓
- Invariants (N invariants) ✓
- YAML Specification ✓

Does this design match your vision? [Y/n/changes]

If you want changes, describe what to modify."
```

**On Response**:
- `Y` → Approve, advance to Stage 3
- `n` → Return to Stage 1 for clarification
- `changes: ...` → Note changes, stay in Stage 3 (iteration)

---

## Stage 3: Iteration/Refinement

**Goal**: Loop refinement until user approves design.

### Actions:

1. **Present current blueprint** for review

2. **Listen for feedback**:
   - "Change X to Y"
   - "Add function Z"
   - "The tally should be private, not public"
   - "What about ...?"

3. **Apply changes**:
   - Update blueprint.md sections
   - Update embedded YAML
   - Maintain consistency across narrative + YAML

4. **Re-present**:
   ```
   "Updated design:

   Changes applied:
   - Changed tally from public Map to PrivateSet
   - Added TallyReader role
   - Updated flows to reflect private tally

   Does this address your concerns? [Y/n/more changes]"
   ```

**Iteration Loop**:
```
Stage 2 (Present Design)
    ↓
Stage 3 (Review)
    ↓
User: "Change X" → Update → Return to Stage 2 (re-present)
User: "Approved"  → Advance to Stage 4
```

**State Save** (each iteration):
```json
{
  "current_stage": 3,
  "iteration_count": 2,
  "approvals": {"stage3_refinement": false}
}
```

**Approval Prompt**:
```
"Design approved?

Current iteration: N
Last change: [summary]

[Y/n/more changes]"
```

**On Approval**: Set `approvals.stage3_refinement = true`, advance to Stage 4

---

## Stage 4: Generate Diagrams

**Goal**: Create Mermaid sequence diagrams for key flows.

### Actions:

1. **Identify flows** from Section 5 of blueprint

2. **Generate Mermaid diagrams**:
   - One diagram per flow
   - Show participants (Voter, Admin, Contract, Sequencer)
   - Show private vs public execution boundaries
   - Use ASCII-only syntax

   **Example**:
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

3. **Insert diagrams** into Section 6 of blueprint.md

4. **Present for review**:
   ```
   "Generated N sequence diagrams:

   1. Vote Lifecycle (private → public)
   2. Admin End Vote (public only)

   Do these accurately represent the flows? [Y/n/changes]"
   ```

**State Save**:
```json
{
  "current_stage": 4,
  "stages_completed": [1, 2, 3],
  "approvals": {"stage4_diagrams": false}
}
```

**Iteration**: User can request diagram changes (loop within Stage 4)

**On Approval**: Set `approvals.stage4_diagrams = true`, advance to Stage 5

---

## Stage 5: Finalization

**Goal**: Extract IR YAML to separate machine-readable file.

### Actions:

1. **Extract YAML** from Section 9 of blueprint.md:
   - Locate ```yaml code block
   - Parse YAML content
   - Validate against YAML_SPEC.md schema

2. **Validate IR**:
   - Check required fields: `version`, `contract.name`, `contract.type`
   - Warn on missing optional fields
   - Report validation issues (don't block)

3. **Write IR file**:
   ```yaml
   # Auto-generated from blueprint.md
   # Source: .claude/blueprints/PrivateVoting/blueprint.md
   # Generated: 2025-09-28T11:00:00Z
   #
   # Do not edit this file directly - edit the blueprint and regenerate

   version: 0.1
   metadata:
     name: private_voting
     description: Anonymous voting with public tallies
     author: "@user"
   [... complete YAML from blueprint ...]
   ```

4. **Write to**:
   - `.claude/blueprints/<contract-name>/<ContractName>.aztec-spec.yaml`

5. **Copy final files** to project root (optional, based on `--output`):
   - `docs/blueprint.md` (human documentation)
   - `specs/<ContractName>.aztec-spec.yaml` (machine IR)

**State Save**:
```json
{
  "current_stage": 5,
  "stages_completed": [1, 2, 3, 4, 5],
  "finalized": true,
  "output_files": {
    "blueprint": ".claude/blueprints/PrivateVoting/blueprint.md",
    "ir_spec": ".claude/blueprints/PrivateVoting/PrivateVoting.aztec-spec.yaml"
  }
}
```

**Final Report**:
```
✓ Blueprint finalized

Outputs:
- Blueprint: .claude/blueprints/PrivateVoting/blueprint.md
- IR Spec:   .claude/blueprints/PrivateVoting/PrivateVoting.aztec-spec.yaml

Blueprint sections:
- Contract Documentation ✓
- Interview Notes ✓
- Roles (2) ✓
- State Design (3 public, 0 private) ✓
- Functions (3) ✓
- Flows (2) ✓
- Sequence Diagrams (2) ✓
- Test Planning ✓
- Invariants (1) ✓
- YAML Specification ✓

Validation:
- Schema: v0.1 ✓
- Required fields: ✓
- Optional completeness: 95%

Next steps:
1. Review blueprint.md for human understanding
2. Run: /v3:scaffold .claude/blueprints/PrivateVoting/PrivateVoting.aztec-spec.yaml
```

---

# Command Flags & Resume

**Start Fresh**:
```bash
/v3:blueprint                       # Interactive from Stage 1
/v3:blueprint --source-contract src/main.nr  # Extraction from Stage 1
/v3:blueprint --source-contract src/main.nr --interactive  # Hybrid
```

**Resume**:
```bash
/v3:blueprint --continue            # Resume from saved state
/v3:blueprint --stage 3             # Jump to Stage 3 (if prerequisites met)
```

**Output Control**:
```bash
/v3:blueprint --output docs/        # Copy final files to docs/
```

---

# Examples

<examples>

<example index="1">
<scenario>Complete 5-stage flow with iteration</scenario>

<user_command>/v3:blueprint</user_command>

<stage1_conversation>
AI: "Let's create a blueprint for your contract. What's its purpose?"

User: "A private voting contract where users vote anonymously but results are public"

AI: "Got it - anonymous voting with public tallies. What functions should it have?"

User: "cast_vote and end_vote"

AI: "What storage is needed?"

User: "Admin address, vote_ended flag, and vote tallies per candidate"

AI: "Who can do what?"

User: "Admin can end voting, anyone can cast vote"

AI: "How is double voting prevented?"

User: "Nullifiers"

AI: "Do I understand correctly?

Summary:
- Contract: PrivateVoting
- Purpose: Anonymous voting with public tallies
- Functions: cast_vote (private), end_vote (public, admin-only)
- Storage: admin (address), vote_ended (bool), tally (map)
- Roles: Admin (end vote), Voter (cast vote)
- Security: Nullifiers prevent double voting

[Y/n]"

User: "Y"
</stage1_conversation>

<stage2_presentation>
AI: "I've generated the initial design. Here's the blueprint:

[Shows blueprint with all sections filled]

Section 9 (YAML Specification) includes:
```yaml
version: 0.1
metadata:
  name: private_voting
contract:
  name: PrivateVoting
  type: contract
  aztec_kind: hybrid
roles:
  - name: Admin
    privileges: [end_vote]
  - name: Voter
    privileges: [cast_vote]
state:
  public:
    - name: admin
      type: PublicImmutable<AztecAddress, Context>
    - name: vote_ended
      type: PublicMutable<bool, Context>
    - name: tally
      type: Map<Field, PublicMutable<Field, Context>, Context>
[... complete YAML ...]
```

Does this design match your vision? [Y/n/changes]"

User: "changes: The tally should be private, not public"
</stage2_presentation>

<stage3_iteration>
AI: "Understood. Changing tally to private. This means:
- Vote counts will be encrypted
- Only authorized roles can read totals
- We'll need an unconstrained get_tally function

Should I also add a TallyReader role?"

User: "Yes, add TallyReader role"

AI: "Updated design:

Changes applied:
- Changed tally from public Map to PrivateSet<VoteNote>
- Added TallyReader role with get_tally privilege
- Updated flows to reflect private tally access
- Added get_tally unconstrained function

[Shows updated blueprint sections]

Does this address your concerns? [Y/n/more changes]"

User: "Y"
</stage3_iteration>

<stage4_diagrams>
AI: "Generating sequence diagrams...

Created 2 diagrams:
1. Vote Lifecycle (private cast → private tally update)
2. Admin End Vote (public state change)

[Shows Mermaid diagrams embedded in blueprint]

Do these accurately represent the flows? [Y/n/changes]"

User: "Y"
</stage4_diagrams>

<stage5_finalization>
AI: "Extracting IR to separate file...

✓ Blueprint finalized

Outputs:
- Blueprint: .claude/blueprints/PrivateVoting/blueprint.md
- IR Spec:   .claude/blueprints/PrivateVoting/PrivateVoting.aztec-spec.yaml

Next steps:
1. Review blueprint.md
2. Run: /v3:scaffold .claude/blueprints/PrivateVoting/PrivateVoting.aztec-spec.yaml"
</stage5_finalization>

<reasoning>
**5-stage flow with iteration**:
- Stage 1: Interview gathered requirements
- Stage 2: Presented initial design
- Stage 3: User requested change (public → private tally), AI refined
- Stage 3: User approved refined design
- Stage 4: Generated diagrams, user approved
- Stage 5: Extracted IR, finalized files

**Key principles demonstrated**:
- Approval gates between stages
- Iteration loop in Stage 3
- State saved at each stage (resume capability)
- Narrative blueprint (human) + extracted YAML (machine)
</reasoning>
</example>

<example index="2">
<scenario>Resume from saved state</scenario>

<user_command>/v3:blueprint --continue</user_command>

<saved_state>
```json
{
  "contract_name": "PrivateVoting",
  "current_stage": 3,
  "stages_completed": [1, 2],
  "last_updated": "2025-09-28T10:30:00Z",
  "approvals": {
    "stage1_discovery": true,
    "stage2_design": true,
    "stage3_refinement": false
  }
}
```
</saved_state>

<ai_response>
AI: "Resuming from Stage 3 (Iteration) for PrivateVoting contract.

Last updated: 10:30 AM today

Current design status:
- Stage 1: Discovery ✓ (approved)
- Stage 2: Initial Design ✓ (approved)
- Stage 3: Refinement (in progress)

Would you like to:
1. Review current blueprint
2. Make changes to design
3. Approve and advance to Stage 4 (Diagrams)

[1/2/3]"
</ai_response>

<reasoning>
**Resume capability**:
- Detected saved state.json
- Loaded contract_name, current_stage, approval status
- Presented options based on current stage
- Can continue where user left off
</reasoning>
</example>

<example index="3">
<scenario>Extraction mode with source contract</scenario>

<user_command>/v3:blueprint --source-contract src/main.nr</user_command>

<contract_source>
```noir
#[aztec]
pub contract PrivateVoting {
    #[storage]
    struct Storage<Context> {
        admin: PublicImmutable<AztecAddress, Context>,
        vote_ended: PublicMutable<bool, Context>,
        tally_for: Map<Field, PublicMutable<Field, Context>, Context>,
    }

    #[public]
    #[initializer]
    fn constructor(admin_address: AztecAddress) { ... }

    #[private]
    fn cast_vote(candidate: Field) { ... }

    #[public]
    fn end_vote() { ... }
}
```
</contract_source>

<stage1_extraction>
AI: "Extracting structure from src/main.nr...

Found:
- Contract: PrivateVoting
- Functions: constructor, cast_vote, end_vote
- Storage: admin, vote_ended, tally_for
- Attributes: #[public], #[private], #[initializer]

Generated interview notes:
- Inferred purpose: Voting system with admin controls
- Inferred roles: Admin (end_vote), Voter (cast_vote)
- [NEEDS CLARIFICATION: What prevents double voting?]
- [NEEDS CLARIFICATION: Business logic details]

Proceed to Stage 2 with extracted data? [Y/n]"
</stage1_extraction>

<reasoning>
**Extraction mode**:
- Stage 1 skips conversation, extracts from source
- Generates interview notes automatically
- Marks unknowns with [NEEDS CLARIFICATION]
- Still requires approval before Stage 2
- Can switch to --interactive for refinement
</reasoning>
</example>

</examples>

---

# Success Criteria

After completing all 5 stages:

- [ ] Interview notes captured (Stage 1)
- [ ] Complete blueprint.md with narrative + embedded YAML (Stages 2-4)
- [ ] Sequence diagrams generated (Stage 4)
- [ ] IR extracted to .aztec-spec.yaml (Stage 5)
- [ ] State saved at each stage (resume capability)
- [ ] Approval gates respected (no stage-skipping without user consent)
- [ ] Files in `.claude/blueprints/<contract-name>/`
- [ ] YAML validates against v0.1 schema
- [ ] Clear next step: `/v3:scaffold <ir-file>`

---

# Important Notes

**Staged process is mandatory**: Do not generate everything at once. Follow the 5 stages with approval gates.

**Iteration is expected**: Stage 3 may loop multiple times. This is normal and desired.

**State persistence enables resume**: Always save state.json after each stage.

**Blueprint vs IR separation**:
- Blueprint (`.md`): Human documentation, narrative, design rationale
- IR (`.aztec-spec.yaml`): Machine specification, extracted at Stage 5

**Quote from references**: Use `~/.claude/memory/YAML_SPEC.md` for schema, don't embed inline.

**ASCII-only**: All content (especially Mermaid diagrams) must use ASCII characters.

Now, execute the blueprint command following the 5-stage process based on the provided arguments.