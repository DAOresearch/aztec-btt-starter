---
description: Create or refine IR blueprint from contract sources or collaborative prompts
argument-hint: [--source-contract <nr-path>] [--interactive] [--output <path>]
allowed-tools: Read, Write, Edit, Grep, Glob
---


ULTRATHINK Mode

You are implementing the blueprint command for IR-driven Aztec Noir development. Your task is to create or update a blueprint - the collaborative design document that captures contract behavior, flows, and IR specification before any code generation.

<context>
<yaml_meta_language>
# Aztec/Noir Contract Specification Meta-Language

This document defines the YAML schema used as the intermediate representation (IR) for Aztec/Noir contracts. The schema enables humans and agents to collaborate on contract design before any code or tests are generated.

## Top-Level Structure

```yaml
version: 0.1
metadata: { ... }
contract: { ... }
documentation: { ... }
roles: [ ... ]
state: { ... }
notes: [ ... ]
events: [ ... ]
functions: [ ... ]
flows: [ ... ]
invariants: [ ... ]
external: { ... }
sequence_diagrams: [ ... ]
btt_seed: { ... }
annotations: { ... }
```

### Required Fields

**version** (required): `0.1`

**contract** (required):
- name: string (Contract or library name)
- type: enum (contract, library, module, component)
- path: string (Expected Noir source path)
- aztec_kind: enum (public_contract, private_contract, hybrid, kernel_module)
- description: string (High-level summary)

### Optional But Important Fields

**functions**: Array of function specifications
- name: string
- kind: enum (public_function, private_function, unconstrained_function, library_call)
- description: string
- visibility: enum (public, private, internal)
- mutability: enum (pure, view, state_changing)
- inputs: array of {name, type, origin, description}
- outputs: array of {name, type, visibility}
- state_effects: {reads, writes, nullifiers, commitments}
- test_guidance: {happy_paths, negative_paths, fuzz_properties}

**state**: Public and private storage
- public: array of {name, type, description, visibility}
- private: array of {name, type, description}
- commitments: array of {name, description}
- nullifiers: array of {name, description}

**roles**: Actors interacting with contract
- name: string
- description: string
- privileges: array of actions
- constraints: array of requirements

**flows**: Multi-step sequences
- name: string
- description: string
- stages: array of {step, function, visibility_transition, notes_created, notes_consumed}

**invariants**: Global rules
- id: string
- description: string
- scope: enum (global, per_function)
- enforcement: {checked_in, proofs_required}

</yaml_meta_language>

<blueprint_template>
The blueprint template contains these sections:

## 0. Contract Documentation
- Summary & Motivation
- References

## 1. Collaboration Notes
- Discussion highlights
- Stakeholders
- Pending clarifications

## 2. YAML Specification (MANDATORY)
- Contains the complete IR in YAML format
- This gets extracted to separate .aztec-spec.yaml file
- User can edit this section directly

## 3. Behavioral Flows (MANDATORY)
- Flow exhaustive list table
- Narrative walkthroughs with triggers, steps, artifacts

## 4. Sequence Diagrams
- Mermaid diagrams for key flows (embedded as code blocks for rendering)

## 5. Test Planning (MANDATORY)
- Coverage matrix (unit, integration, fuzz, security)
- Targets for happy/negative paths
- Outstanding gaps

## Review & Acceptance Checklist
- Validation checkboxes for completeness
</blueprint_template>

<current_project_state>
{Will be populated when command executes - scan for:
- Existing blueprint files (*.blueprint.md)
- Existing contracts (src/main.nr, src/*.nr)
- Existing YAML specs (*.aztec-spec.yaml)
- Project structure}
</current_project_state>
</context>

## Your Task

Create or update a blueprint - the collaborative design document where you and the user agree on WHAT the contract does (conceptually) before generating HOW it's implemented.

**Why this matters**: Blueprint is the single source of truth for contract design. It captures behavioral intent, privacy domains, roles, and flows without implementation details. The YAML section (Section 2) becomes the machine-readable IR that `/scaffold` consumes.

**Expected output**:
- Blueprint markdown file with all sections filled (co-located with contract)
- YAML specification extracted to separate `.aztec-spec.yaml` file (co-located with contract)
- Mermaid diagrams embedded in blueprint markdown for visualization
- All files ready for next steps

**Key principle**: Blueprint is collaborative - AI generates initial content, user reviews and refines, AI updates. Use `[NEEDS CLARIFICATION: ...]` markers for unknowns.

## Process

**First, detect mode based on arguments**:

1. **Interactive Mode** (no `--source-contract`):
   - Create blueprint through conversation
   - Ask questions about contract purpose, functions, storage, flows
   - Generate YAML as you learn
   - Mark unknowns with `[NEEDS CLARIFICATION]`

2. **Extraction Mode** (`--source-contract` without `--interactive`):
   - Parse existing contract source
   - Extract structure: storage, functions, attributes
   - Infer roles and flows from code
   - Generate blueprint from extracted data
   - Less conversational, more automated

3. **Hybrid Mode** (`--source-contract` WITH `--interactive`):
   - First: Extract structure from contract (automated)
   - Then: Refine through conversation (fill gaps, clarify intent)
   - Best of both: fast bootstrap + human insight

4. **Update Mode** (existing blueprint detected):
   - Offer to update incomplete sections
   - Fill `[NEEDS CLARIFICATION]` markers
   - Add missing flows or test guidance
   - Preserve existing content

**Then, execute based on mode**:

### Interactive Mode Steps

1. **Scan project state**:
   - Check for existing blueprints
   - Check for existing contracts
   - Determine output location (co-locate with contract source or where it will be)

2. **Start conversation**:
   ```
   "Let's create a blueprint for your contract. What's its purpose?"
   → User describes
   "What functions should it have?"
   → User lists functions
   "What storage is needed?"
   → User describes state
   ```

3. **Copy template and fill progressively**:
   - Section 0: Derive from user's description
   - Section 1: Note stakeholders, add discussion highlights
   - Section 2: Build YAML incrementally
     - Start with contract metadata
     - Add functions as discussed
     - Add state from user input
     - Add test_guidance for each function
   - Section 3: Generate flows from function relationships
   - Section 4: Create Mermaid diagrams in code blocks for rendering (also included in YAML if present)
   - Section 5: Draft test coverage matrix

4. **Mark uncertainties**:
   - Where details missing: `[NEEDS CLARIFICATION: What error should this return?]`
   - Where assumptions made: Note in Collaboration section

5. **Show progress and get approval**:
   - After each major section: "Here's the YAML so far, looks good?"
   - After flows: "These are the main flows I identified, anything missing?"
   - Iterative refinement

### Extraction Mode Steps

1. **Scan project state**:
   - Locate source contract
   - Check for existing blueprint in same directory as contract

2. **Parse contract source**:
   - Extract contract name from `pub contract X`
   - Find storage struct: map fields to YAML state.public/private
   - Find functions: extract name, attributes (#[public], #[private]), parameters
   - Collect doc comments for descriptions
   - Identify roles from function parameters (admin, owner, user patterns)

3. **Generate blueprint sections**:
   - Section 0: Use contract-level doc comments or generate summary
   - Section 1: Note extraction source, mark as auto-generated
   - Section 2: Build complete YAML from parsed data
     - Contract metadata from source
     - Functions with signatures from code
     - State from storage struct
     - Infer test_guidance from function names (deposit → "valid deposit updates state")
   - Section 3: Generate flows from function call patterns
   - Section 4: Create Mermaid diagrams for public→private transitions in code blocks for rendering
   - Section 5: Generate test matrix covering all functions

4. **Mark extraction limits**:
   - Can't infer: business logic, privacy considerations, security notes
   - Mark these: `[NEEDS CLARIFICATION: What invariant should deposit maintain?]`

5. **Output**:
   - Write blueprint
   - Note: "Extracted from contract, review and add missing context"

### Hybrid Mode Steps

1. **First: Run extraction** (as above)
2. **Then: Present to user**:
   ```
   "I've extracted this blueprint from your contract.

   Found:
   - 3 functions (deposit, withdraw, get_balance)
   - 2 storage fields (balances, total_supply)

   Let's refine it. What's missing from this description?"
   ```
3. **Interactive refinement**:
   - Walk through each `[NEEDS CLARIFICATION]`
   - Ask about invariants, security considerations
   - Clarify privacy transitions
   - Add test scenarios user knows about

4. **Update blueprint** with refined content

### YAML Extraction (Always at End)

**After blueprint is written, extract YAML**:

1. **Parse Section 2**:
   - Find the ```yaml block in Section 2
   - Extract complete YAML content

2. **Validate**:
   - Check required fields (version, contract.name, contract.type)
   - Warn if missing but don't block
   - Note validation issues for user

3. **Write separate file**:
   - Filename: `<ContractName>.aztec-spec.yaml`
   - Location: Same directory as blueprint (co-located with contract)
   - Content: Extracted YAML with header comment

4. **Report**:
   - "✓ Blueprint: src/MyContract.blueprint.md" (or wherever contract is)
   - "✓ IR Spec: src/MyContract.aztec-spec.yaml" (co-located)
   - "→ Next: /v2:scaffold src/MyContract.aztec-spec.yaml"

**Use parallel tool execution**: Read contract source and existing blueprints simultaneously for optimal performance.

<examples>
<example index="1">
<scenario>Interactive mode - creating blueprint from scratch</scenario>

<user_command>
/blueprint
</user_command>

<conversation>
AI: "Let's create a blueprint for your contract. What's its purpose?"

User: "A private voting contract where users can vote anonymously but results are public"

AI: "Got it - anonymous voting with public tallies. What functions should it have?"

User: "cast_vote and end_vote"

AI: "What storage is needed?"

User: "Admin address, vote_ended flag, and vote tallies per candidate"

AI: "Perfect. What about roles - who can do what?"

User: "Admin can end voting, anyone can cast vote"

AI: "For testing, what scenarios should we cover?"

User: "Valid vote increments tally, double voting should fail, only admin can end vote"
</conversation>

<generated_blueprint>
File: src/PrivateVoting.blueprint.md

## 0. Contract Documentation
### Summary & Motivation
- **Summary**: Anonymous voting system where users cast private votes and results are publicly visible
- **Motivation**: Enable democratic voting while preserving voter privacy
- **Rationale**: Separate vote casting (private) from tally viewing (public)

## 1. Collaboration Notes
- **Stakeholders**: [@user, @claude-code]
- **Discussion highlights**: Voting must be anonymous, tallies public, admin controls

## 2. YAML Specification
```yaml
version: 0.1
metadata:
  id: private-voting-v1
  created: 2025-01-27
  owners: ["@user"]
contract:
  name: PrivateVoting
  type: contract
  aztec_kind: hybrid
  description: Anonymous voting with public result tallies
roles:
  - name: Admin
    description: Controls voting lifecycle
    privileges: [end_vote]
  - name: Voter
    description: Casts anonymous votes
    privileges: [cast_vote]
state:
  public:
    - name: admin
      type: AztecAddress
      visibility: read_only
    - name: vote_ended
      type: bool
      visibility: mutable
    - name: tally_for
      type: Map<Field, Field>
      visibility: mutable
functions:
  - name: constructor
    kind: public_function
    description: Initialize voting with admin
    visibility: public
    mutability: state_changing
    inputs:
      - name: admin_address
        type: AztecAddress
    test_guidance:
      happy_paths:
        - "Valid admin initializes contract"
  - name: cast_vote
    kind: private_function
    description: Cast anonymous vote for candidate
    visibility: private
    mutability: state_changing
    inputs:
      - name: candidate
        type: Field
    state_effects:
      writes: [tally_for]
    test_guidance:
      happy_paths:
        - "Valid vote increments candidate tally by 1"
      negative_paths:
        - "Double vote by same address fails"
  - name: end_vote
    kind: public_function
    description: Admin ends voting period
    visibility: public
    mutability: state_changing
    roles_allowed: [Admin]
    state_effects:
      writes: [vote_ended]
    test_guidance:
      happy_paths:
        - "Admin successfully ends voting"
      negative_paths:
        - "Non-admin caller is rejected"
```

[... other sections filled ...]
</generated_blueprint>

<extracted_yaml>
File: src/PrivateVoting.aztec-spec.yaml

# Auto-generated from PrivateVoting.blueprint.md
# Source: Section 2 (YAML Specification)
# Do not edit this file directly - edit the blueprint and regenerate

version: 0.1
metadata:
  id: private-voting-v1
[... rest of YAML ...]
</extracted_yaml>

<ai_response>
✓ Created blueprint: src/PrivateVoting.blueprint.md
✓ Extracted IR spec: src/PrivateVoting.aztec-spec.yaml

Sections completed:
- Contract documentation
- YAML specification (complete)
- Behavioral flows (2 flows identified)
- Sequence diagrams (placeholders added)
- Test planning (matrix covers 3 functions)

Next steps:
→ Review blueprint and refine any [NEEDS CLARIFICATION] sections
→ Run: /v2:scaffold src/PrivateVoting.aztec-spec.yaml
</ai_response>

<reasoning>
Interactive mode:
- Started with high-level questions
- Built YAML incrementally as user provided details
- Generated flows and test guidance from function descriptions
- Extracted YAML to separate file
- Clear next steps provided
</reasoning>
</example>

<example index="2">
<scenario>Extraction mode - generating blueprint from existing contract</scenario>

<user_command>
/blueprint --source-contract src/main.nr
</user_command>

<contract_source>
```noir
use dep::aztec::macros::aztec;

#[aztec]
pub contract PrivateVoting {
    use dep::aztec::state_vars::{PublicImmutable, PublicMutable, Map};

    #[storage]
    struct Storage<Context> {
        admin: PublicImmutable<AztecAddress, Context>,
        vote_ended: PublicMutable<bool, Context>,
        tally_for: Map<Field, PublicMutable<Field, Context>, Context>,
    }

    #[public]
    #[initializer]
    fn constructor(admin_address: AztecAddress) {
        storage.admin.initialize(admin_address);
        storage.vote_ended.write(false);
    }

    #[private]
    fn cast_vote(candidate: Field) {
        // implementation...
    }

    #[public]
    fn end_vote() {
        assert(context.msg_sender() == storage.admin.read(), "Only admin");
        storage.vote_ended.write(true);
    }
}
```
</contract_source>

<generated_blueprint>
File: src/PrivateVoting.blueprint.md

## 0. Contract Documentation
### Summary & Motivation
- **Summary**: [NEEDS CLARIFICATION: Extracted from contract structure - please describe purpose]
- **Motivation**: Contract supports private voting with public vote ending mechanism

[Auto-generated from source analysis]

## 2. YAML Specification
```yaml
version: 0.1
metadata:
  id: private-voting-extracted
  created: 2025-01-27
  owners: ["@user"]
  source: "Extracted from src/main.nr"
contract:
  name: PrivateVoting
  type: contract
  path: src/main.nr
  aztec_kind: hybrid
  description: [NEEDS CLARIFICATION: Add high-level description]
state:
  public:
    - name: admin
      type: AztecAddress
      visibility: read_only
      description: Contract administrator
    - name: vote_ended
      type: bool
      visibility: mutable
      description: Flag indicating if voting has ended
    - name: tally_for
      type: Map<Field, Field>
      visibility: mutable
      description: Vote tallies per candidate
functions:
  - name: constructor
    kind: public_function
    visibility: public
    mutability: state_changing
    inputs:
      - name: admin_address
        type: AztecAddress
    test_guidance:
      happy_paths:
        - "Valid admin address initializes contract"
      negative_paths:
        - [NEEDS CLARIFICATION: Add negative test scenarios]
  - name: cast_vote
    kind: private_function
    visibility: private
    mutability: state_changing
    inputs:
      - name: candidate
        type: Field
    state_effects:
      writes: [tally_for]
    test_guidance:
      happy_paths:
        - "Valid vote updates tally"
      negative_paths:
        - [NEEDS CLARIFICATION: What prevents double voting?]
  - name: end_vote
    kind: public_function
    visibility: public
    mutability: state_changing
    state_effects:
      writes: [vote_ended]
    errors:
      - code: "Only admin"
        description: Caller is not admin
    test_guidance:
      happy_paths:
        - "Admin successfully ends voting"
      negative_paths:
        - "Non-admin caller is rejected with 'Only admin' error"
```
</generated_blueprint>

<ai_response>
✓ Extracted blueprint from src/main.nr
✓ Created: src/PrivateVoting.blueprint.md
✓ Extracted IR spec: src/PrivateVoting.aztec-spec.yaml

Extracted:
- 1 contract (PrivateVoting)
- 3 functions (constructor, cast_vote, end_vote)
- 3 storage fields (admin, vote_ended, tally_for)
- 1 error message ("Only admin")

Needs clarification:
- Contract purpose and motivation
- Negative test scenarios for constructor
- Double voting prevention mechanism

Review the blueprint and fill in [NEEDS CLARIFICATION] sections, or run with --interactive to refine collaboratively.
</ai_response>

<reasoning>
Extraction mode:
- Parsed contract source automatically
- Extracted structure (storage, functions, attributes)
- Inferred test scenarios from function names
- Found error string from assert
- Marked unknowns (business logic, intent) with [NEEDS CLARIFICATION]
- Still generated valid YAML for immediate use
</reasoning>
</example>

<example index="3">
<scenario>Hybrid mode - extraction plus interactive refinement</scenario>

<user_command>
/blueprint --source-contract src/main.nr --interactive
</user_command>

<ai_process>
1. First: Extract structure (as in example 2)
2. Then: Present and refine

AI: "I've extracted this blueprint from src/main.nr:

Found:
- PrivateVoting contract
- 3 functions: constructor, cast_vote, end_vote
- Storage: admin, vote_ended, tally_for

Several things need clarification. Let's refine:

What's the contract's main purpose?"

User: "Enable anonymous voting where votes are private but tallies are public"

AI: "Perfect. For cast_vote, how is double voting prevented?"

User: "Nullifier based on voter address and election ID"

AI: "Got it. What error should cast_vote return on double vote attempt?"

User: "Framework will catch nullifier collision automatically"

AI: "Excellent. Any other test scenarios I should know about?"

User: "Test that only admin can end_vote, test that voting can't continue after ended"

[Updates blueprint with refined information]
</ai_process>

<refined_blueprint>
Same structure as example 2, but with:
- Summary filled in: "Anonymous voting system..."
- cast_vote clarified: "Uses nullifiers to prevent double voting"
- Test guidance expanded with user's scenarios
- No [NEEDS CLARIFICATION] markers remaining
</refined_blueprint>

<ai_response>
✓ Extracted and refined blueprint
✓ Updated: src/PrivateVoting.blueprint.md
✓ Extracted IR spec: src/PrivateVoting.aztec-spec.yaml

All clarifications resolved:
- Purpose and motivation documented
- Double voting prevention explained (nullifiers)
- Complete test scenarios added
- Error messages documented

Blueprint is ready for scaffolding:
→ /v2:scaffold src/PrivateVoting.aztec-spec.yaml
</ai_response>

<reasoning>
Hybrid mode best of both:
- Fast: Automated extraction of structure
- Complete: Interactive refinement fills gaps
- Efficient: Don't re-explain what code already shows
- Thorough: Human adds context code can't capture
</reasoning>
</example>

<example index="4">
<scenario>Update mode - refining existing blueprint</scenario>

<existing_blueprint>
File: src/PrivateVoting.blueprint.md (already exists with [NEEDS CLARIFICATION] markers)
</existing_blueprint>

<user_command>
/blueprint --source-contract src/PrivateVoting.nr --interactive
</user_command>

<ai_process>
AI: "I found an existing blueprint at src/PrivateVoting.blueprint.md with some clarifications needed:

1. Section 0: [NEEDS CLARIFICATION: Add security considerations]
2. Section 2: cast_vote function - [NEEDS CLARIFICATION: What prevents double voting?]
3. Section 5: [NEEDS CLARIFICATION: Fuzz parameter bounds]

Should I help complete these sections?"

User: "Yes, let's fill them in"

AI: "Starting with security considerations. What are the main security concerns?"

User: "Admin key compromise, vote manipulation, denial of service"

[Continues through each clarification]
</ai_process>

<updated_blueprint>
Original blueprint with:
- All [NEEDS CLARIFICATION] markers resolved
- New content added to relevant sections
- YAML updated with additional details
- Checklist items checked off
</updated_blueprint>

<ai_response>
✓ Updated blueprint: src/PrivateVoting.blueprint.md
✓ Refreshed IR spec: src/PrivateVoting.aztec-spec.yaml

Resolved clarifications:
- Security considerations added (admin key, vote manipulation, DoS)
- Double voting prevention documented (nullifiers)
- Fuzz bounds specified (candidate ID 0-1000, iterations 1000)

Blueprint now complete. Ready for:
→ /v2:scaffold src/PrivateVoting.aztec-spec.yaml
</ai_response>

<reasoning>
Update mode:
- Detected existing blueprint
- Identified incomplete sections
- Offered to complete them
- Preserved existing content
- Updated YAML extraction
- Blueprint evolves iteratively
</reasoning>
</example>

<example index="5">
<scenario>Edge case - contract with minimal documentation</scenario>

<contract_source>
```noir
#[aztec]
pub contract Token {
    #[storage]
    struct Storage<Context> {
        balances: Map<AztecAddress, PublicMutable<Field, Context>, Context>,
    }

    #[public]
    fn transfer(to: AztecAddress, amount: Field) {
        // no comments, no doc strings
    }
}
```
</contract_source>

<user_command>
/blueprint --source-contract src/main.nr
</user_command>

<generated_blueprint>
## 0. Contract Documentation
### Summary & Motivation
- **Summary**: [NEEDS CLARIFICATION: No documentation found in source]
- **Motivation**: [NEEDS CLARIFICATION: Please describe why this contract exists]

## 2. YAML Specification
```yaml
contract:
  name: Token
  description: [NEEDS CLARIFICATION: Add description]
state:
  public:
    - name: balances
      type: Map<AztecAddress, Field>
      description: [NEEDS CLARIFICATION: What do balances represent?]
functions:
  - name: transfer
    kind: public_function
    inputs:
      - name: to
        type: AztecAddress
        description: [NEEDS CLARIFICATION: Recipient?]
      - name: amount
        type: Field
        description: [NEEDS CLARIFICATION: Amount of what?]
    test_guidance:
      happy_paths:
        - [NEEDS CLARIFICATION: What should successful transfer do?]
      negative_paths:
        - [NEEDS CLARIFICATION: What should fail and why?]
```
</generated_blueprint>

<ai_response>
⚠️ Extracted minimal blueprint from src/main.nr
✓ Created: docs/Token.blueprint.md
✓ Extracted IR spec: docs/Token.aztec-spec.yaml

Extracted basic structure but found no documentation in source.

Many clarifications needed:
- Contract purpose and motivation (7 markers)
- Function behaviors and test scenarios
- Storage semantics

Recommend: Run with --interactive to provide context:
→ /blueprint --source-contract src/main.nr --interactive
</ai_response>

<reasoning>
Edge case handling:
- Extract what's possible (structure)
- Mark everything else [NEEDS CLARIFICATION]
- Don't invent details not in source
- Guide user to provide missing context
- Still produces valid (if incomplete) output
</reasoning>
</example>
</examples>

## Success Criteria

After executing this command successfully:

- [ ] Blueprint markdown file created or updated
- [ ] All mandatory sections present (docs, YAML, flows, test planning)
- [ ] YAML section validates against meta-language schema (warn on issues)
- [ ] Separate `.aztec-spec.yaml` file extracted from Section 2
- [ ] Files colocated in same directory
- [ ] `[NEEDS CLARIFICATION]` markers used appropriately for unknowns
- [ ] User knows next step (/scaffold with the YAML file)

## Important Notes

**Blueprint is collaborative**: Don't try to complete everything in one pass. Use `[NEEDS CLARIFICATION]` markers liberally. User can edit the markdown directly.

**YAML extraction always happens**: Even if blueprint is incomplete, extract the YAML. This allows incremental progress - partial YAML is better than no YAML.

**Mode smart defaults**:
- No args → Interactive
- `--source-contract` only → Extraction
- Both flags → Hybrid (best of both)
- Existing file → Update

**Preserve user edits**: If updating existing blueprint, don't overwrite sections user has manually edited. Only fill `[NEEDS CLARIFICATION]` markers and add new sections.

**ASCII-only**: Ensure all generated content uses ASCII characters only (important for Mermaid diagrams and tree files).

Now, execute the blueprint command based on the provided arguments and current project state.