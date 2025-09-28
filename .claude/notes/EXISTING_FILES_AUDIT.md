# Existing Files Audit for V3 Migration

**Date:** 2025-09-28
**Purpose:** Document what exists and what needs updating for V3

---

## Files Reviewed

1. `/Users/abuusama/repos/aztec/starters/aztec-btt-starter/.claude/memory/yaml-meta-language.md`
2. `/Users/abuusama/repos/aztec/starters/aztec-btt-starter/.claude/memory/constitution.md`
3. `/Users/abuusama/repos/aztec/starters/aztec-btt-starter/.claude/templates/blueprint-template.md`
4. `/Users/abuusama/repos/aztec/starters/aztec-btt-starter/.claude/commands/notes/ANALYSIS.md` (already reviewed)

---

## 1. yaml-meta-language.md

**Location:** `.claude/memory/yaml-meta-language.md`
**Status:** Needs V3 updates

### What's Good
- Comprehensive field documentation
- Examples provided
- Clear structure

### What Needs Updating for V3

#### Remove Non-IR Fields (Task 1.1)
**Lines 18-30:** Top-level structure includes fields that should NOT be in IR:

**REMOVE:**
```yaml
documentation: { ... }      # → Goes in blueprint.md narrative
notes: [ ... ]              # → Goes in blueprint.md narrative
sequence_diagrams: [ ... ]  # → Generated in Stage 4, goes in blueprint.md
btt_seed: { ... }           # → Generated from IR, not part of IR
annotations: { ... }        # → Implementation detail
```

**KEEP:**
```yaml
version: 0.1
metadata: { ... }
contract: { ... }
roles: [ ... ]
state: { ... }
events: [ ... ]            # (if used for event emissions)
functions: [ ... ]
flows: [ ... ]
invariants: [ ... ]
external: { ... }
```

#### Update Field Documentation (Task 1.2)
Add "Used By" section to each field showing which commands consume it.

Example:
```markdown
### `functions`
**Used By:**
- blueprint (Stage 2) - generates function descriptions
- scaffold - generates function stubs
- implement - fills function TODOs
- validate - checks function correctness
```

#### Add V3 Context
**New section to add:**
```markdown
## V3 Architecture Notes

### Blueprint vs IR
- **Blueprint.md:** Human-readable documentation with narrative explanations
- **.aztec-spec.yaml:** Machine-readable IR extracted from blueprint
- Sequence diagrams live in blueprint.md, NOT in IR YAML

### When IR is Generated
IR is extracted in Stage 5 (Finalization) of the blueprint command.

### IR Purpose
Pure architecture specification - WHAT the contract does, not HOW it's implemented.
```

---

## 2. constitution.md

**Location:** `.claude/memory/constitution.md`
**Status:** Needs V3 updates

### What's Good
- Clear principles
- TDD mandate
- Privacy-first approach
- Workflow phases

### What Needs Updating for V3

#### Add V3 Architecture Principles
**New section after "Core Principles":**

```markdown
### VIII. Staged Blueprint Development
Blueprint generation follows 5-stage approval process:
1. Interview/Discovery - conversational requirements gathering
2. Initial Design - present architecture
3. Iteration - refine based on feedback
4. Diagrams - visual validation
5. Finalization - extract IR

Each stage requires user approval before proceeding. No stage skipping.

### IX. Exemplar-Based Development
All generated code MUST reference authoritative exemplars:
- Tier 0: docs_example_contract (ALWAYS read first)
- Tier 1-3: Complexity-appropriate contracts
- Never invent patterns - always cite exemplar source
```

#### Update Development Workflow
**Phase 2: Specification** becomes:

```markdown
### Phase 2: Blueprint Generation (Staged)
- Stage 1: Conduct interview to understand requirements
- Stage 2: Generate initial design in blueprint.md
- Stage 3: Iterate on design with user feedback
- Stage 4: Generate sequence diagrams
- Stage 5: Extract IR to .aztec-spec.yaml
- User approves at each stage gate
```

#### Add V3 File Artifacts Section
**New section:**

```markdown
## V3 File Artifacts

### Generated Files
- `docs/blueprint.md` - Human documentation with narrative
- `specs/<contract>.aztec-spec.yaml` - Machine-readable IR
- `src/main.nr` - Contract scaffold (from scaffold command)
- `src/test/*.nr` - Test scaffolds (from scaffold command)
- `.tree` - BTT structure (optional)

### Artifact Purposes
- Blueprint: Human reads to understand design
- IR: Machine consumes to generate code
- Scaffold: TODO-focused implementation targets
```

#### Update Technical Standards
**Add after "Aztec Framework Standards":**

```markdown
### V3 Command Standards
- Blueprint uses staged generation (5 stages)
- Always reference docs_example_contract first
- Use tier-appropriate exemplars (escrow/voting/token)
- Environment variables: $AZTEC_MONOREPO, $DOCS_CONTRACT, $APP_CONTRACTS
- IR YAML is pure architecture (no artifacts)
```

---

## 3. blueprint-template.md

**Location:** `.claude/templates/blueprint-template.md`
**Status:** Needs V3 updates

### What's Good
- Clear section structure
- YAML section for extraction
- Test planning section
- Review checklist

### What Needs Updating for V3

#### Update Header
**Lines 1-9:** Add stage tracking

```markdown
---
title: "Noir Contract Specification Blueprint: [CONTRACT OR FEATURE]"
contract_path: "[src/contracts/.../*.nr]"
spec_yaml: "[specs/<CONTRACT>.aztec-spec.yaml]"
tree_file: "[tests/specs/.../*.tree]"
created: "[DATE]"
status: "Draft"
blueprint_stage: "Finalized"  # NEW
input_context: "$ARGUMENTS"
---
```

#### Rename/Reorder Sections
**Current Section 1:** "Collaboration Notes" → **New Section 1:** "Interview Notes"

**Add note:**
```markdown
## 1. 🗣️ Interview Notes
Summary of Stage 1 discovery conversation:
- Key requirements identified
- User responses to clarifying questions
- AI suggestions considered
- Final shared understanding
```

#### Update Section 2 (YAML)
**Remove non-IR fields from template:**

```yaml
version: 0.1
metadata:
  id: [unique-id]
  created: [DATE]
  owners: [[teams or handles]]
contract:
  name: [ContractName]
  type: [contract|library|module|component]
  path: [src/contracts/...]
  aztec_kind: [public_contract|private_contract|hybrid|kernel_module]
  description: [one-liner]
roles:
  - name: [Role]
    description: [Responsibility]
    privileges: [actions]
    constraints: [requirements]
state:
  public:
    - name: [field_name]
      type: [PublicMutable<T, Context> | ...]
      description: [purpose]
  private:
    - name: [field_name]
      type: [PrivateMutable<Note, Context> | ...]
      description: [purpose]
functions:
  - name: [function_name]
    kind: [private_function|public_function|utility]
    visibility: [private|public|internal]
    mutability: [pure|view|state_changing]
    description: [behavior]
    inputs: []
    outputs: []
    state_effects:
      reads: []
      writes: []
      nullifiers: []
      enqueues: []
    test_guidance:
      happy_paths: []
      negative_paths: []
      fuzz_properties: []
flows:
  - name: [flow_name]
    description: [purpose]
    trigger: [initiator]
    stages:
      - step: 1
        function: [function_name]
        visibility: [private|public]
        actor: [role]
invariants:
  - id: [INV-001]
    description: [invariant statement]
    scope: [global|per_function]
    enforcement:
      checked_in: [function_names]
external: {}
events: []
```

**REMOVED:**
- `notes:` field (use narrative in blueprint)
- `sequence_diagrams:` (now in Section 4, not in IR)
- `annotations:` (implementation detail)

#### Update Section 4 (Sequence Diagrams)
**Add note about stage:**

```markdown
## 4. 📈 Sequence Diagrams
**Generated in Stage 4** - Visual validation of flows.

For each behavior flow, provide inline Mermaid diagrams...
```

#### Update Review Checklist
**Add V3 stage tracking:**

```markdown
## ✅ Review & Acceptance Checklist

### Stage Completion
- [ ] Stage 1: Interview completed
- [ ] Stage 2: Initial design presented
- [ ] Stage 3: Iterations approved
- [ ] Stage 4: Diagrams generated
- [ ] Stage 5: IR extracted to .aztec-spec.yaml

### Content Quality
...
```

#### Update AI Notes Section
**Lines 156-163:** Update workflow description

```markdown
## 📝 Notes for AI Assistant

**V3 Staged Workflow**:

**Stage 1: Interview/Discovery**
- Ask clarifying questions
- Suggest considerations
- Build shared understanding

**Stage 2: Initial Design**
- Read docs_example_contract first
- Select tier-appropriate exemplar
- Generate this blueprint.md

**Stage 3: Iteration**
- User reviews and provides feedback
- Update blueprint based on feedback
- Loop until approved

**Stage 4: Generate Diagrams**
- Create Mermaid sequence diagrams
- Add to Section 4
- User approves diagrams

**Stage 5: Finalization**
- Extract Section 2 YAML
- Save to specs/<CONTRACT>.aztec-spec.yaml
- Save blueprint.md
- Both files ready for next steps

**Next Command:**
/v3:scaffold specs/<CONTRACT>.aztec-spec.yaml
```

---

## 4. ANALYSIS.md

**Location:** `.claude/commands/notes/ANALYSIS.md`
**Status:** Already V3-ready ✅

### What's Already Done
- 4-tier exemplar system documented
- docs_example_contract as Tier 0
- Environment variable strategy
- Attribute taxonomy
- Scaffold design patterns

### No Changes Needed
This document is V3-specific and serves as reference for implementation.

---

## Summary of Updates Needed

### High Priority (Phase 1)
1. **yaml-meta-language.md:**
   - Remove non-IR fields from top-level structure
   - Add "Used By" to each field
   - Add V3 architecture context section

2. **constitution.md:**
   - Add Staged Blueprint principle (VIII)
   - Add Exemplar-Based Development principle (IX)
   - Update Phase 2 workflow
   - Add V3 file artifacts section
   - Add V3 command standards

3. **blueprint-template.md:**
   - Add blueprint_stage to header
   - Rename Section 1 to "Interview Notes"
   - Remove non-IR fields from YAML template
   - Update Section 4 with stage note
   - Add stage tracking to checklist
   - Rewrite AI Notes with 5-stage workflow

### Medium Priority (Phase 2)
- Update all V3 command files to reference these updated foundation docs
- Ensure consistency across all references

### Low Priority (Phase 3)
- Add examples from real contracts (escrow, voting, token)
- Add troubleshooting sections
- Add FAQ sections

---

## Action Items

Based on this audit, the V3_TASKS.md should be updated to include:

**New Task 0.1: Update Foundation Documents**
- File: yaml-meta-language.md
- Remove non-IR fields
- Add Used By sections
- Add V3 context

**New Task 0.2: Update Constitution**
- File: constitution.md
- Add V3 principles
- Update workflow phases
- Add file artifacts section

**New Task 0.3: Update Blueprint Template**
- File: blueprint-template.md
- Update for staged approach
- Remove non-IR fields
- Add stage tracking

These should be done BEFORE implementing V3 commands, as commands reference these foundation documents.

---

**End of Audit**