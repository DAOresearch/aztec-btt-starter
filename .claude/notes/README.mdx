# BTT Development System

Intermediate Representation (IR) driven development for Aztec Noir contracts. Design contracts in YAML/Markdown, generate scaffolds and tests automatically, maintain consistency as APIs evolve.

---

## Core Concepts

### Intermediate Representation (IR)

Describe your contract conceptually - what it does, not how. No syntax, no framework details.

**Example IR** (`PrivateVoting.aztec-spec.yaml`):
```yaml
contract:
  name: PrivateVoting
  description: Anonymous voting with public tallies

state:
  public:
    - name: admin
      type: AztecAddress
      visibility: read_only
    - name: tally_for
      type: Map<Field, Field>
      visibility: mutable

functions:
  - name: constructor
    kind: public_function
    initializer: true
    inputs:
      - name: admin_address
        type: AztecAddress
    test_guidance:
      happy_paths:
        - "Valid admin address initializes contract"
      negative_paths:
        - "Cannot re-initialize after deployment"

  - name: cast_vote
    kind: private_function
    inputs:
      - name: candidate
        type: Field
    test_guidance:
      happy_paths:
        - "Valid vote increments candidate tally by 1"
      negative_paths:
        - "Voter who already voted is rejected"
```

**Key point**: IR describes behavior and structure without Noir syntax or Aztec APIs.

---

### Commands

Four commands that form the development pipeline:

#### `/blueprint [--source-contract <path>] [--interactive]`
Creates collaborative design document (the blueprint):
- Generates human-readable markdown with contract design
- Contains YAML IR specification in Section 2
- Extracts separate `.aztec-spec.yaml` file for scaffolding
- Three modes: Interactive (conversation), Extraction (from code), Hybrid (both)
- Collaborative: User and AI refine together using `[NEEDS CLARIFICATION]` markers

**Smart detection**: Updates existing blueprints, fills incomplete sections.

#### `/scaffold <spec-file>`
Generates code structure from IR:
- Contract scaffold (if contract doesn't exist) with TODOs
- Test scaffolds with BTT structure and TODOs
- Utils helper for test setup

**Smart detection**: Detects existing contract and skips scaffolding it.

#### `/implement [function-names]`
Fills TODOs using pattern matching:
- Reads scaffolds and finds TODO markers
- Matches patterns (storage reads, function calls, reverts, nullifiers)
- Generates deterministic implementations
- Optional: specify functions to implement, or leave empty for all

#### `/validate`
Checks code quality and auto-fixes issues:
- Runs compilation and tests
- Auto-fixes: unused imports, error messages
- Reports: remaining TODOs, compilation errors, test failures
- Suggests next actions

---

### Rules & Templates

**Where Aztec-specific knowledge lives:**

```
.claude/memory/rules/
├── generation-rules.md           # IR → Scaffold mapping
├── implementation-patterns.md    # TODO → Code patterns
├── scaffolding-templates.md      # File structure patterns
├── btt-tree-rules.md            # BTT tree formatting
├── test-naming-conventions.md   # Naming standards
└── error-message-discovery.md   # Error string strategies

.claude/templates/aztec/
├── contract.nr.template         # Contract structure
├── utils.nr.template           # Test setup helper
├── test-file.nr.template       # Test file structure
└── test-function.nr.template   # Individual test structure
```

**Why this matters**: When Aztec APIs change, update rules once - commands stay the same. Regenerate code with new patterns instantly.

---

## Quick Start

### New Contract (From Idea to Code)

```bash
# 1. Create blueprint through conversation
/blueprint

# AI: "What's the contract's purpose?"
# You: "Private voting with public tallies"
# AI: "What functions?" ...
# [Interactive design conversation]

# Output:
# ✓ docs/PrivateVoting.blueprint.md (human-readable design)
# ✓ docs/PrivateVoting.aztec-spec.yaml (machine-readable IR)

# 2. Generate scaffolds
/scaffold docs/PrivateVoting.aztec-spec.yaml

# Output:
# ✓ src/main.nr (contract with TODOs)
# ✓ src/test/utils.nr
# ✓ src/test/*_test.nr (tests with TODOs)

# 3. Implement TODOs
/implement

# Output:
# ✓ Tests implemented with patterns
# ✓ Contract remains as TODO (or implement it too)

# 4. Validate
/validate

# Output:
# ✓ Compilation status
# ✓ Test results
# ✓ Auto-fixes applied
```

### Add Tests to Existing Contract

```bash
# 1. Extract blueprint from existing contract
/blueprint --source-contract src/main.nr

# Output:
# ✓ docs/PrivateVoting.blueprint.md (extracted structure)
# ✓ docs/PrivateVoting.aztec-spec.yaml (IR from code)
# ⚠ Some [NEEDS CLARIFICATION] markers added

# 2. (Optional) Refine blueprint interactively
/blueprint --source-contract src/main.nr --interactive

# 3. Generate test scaffolds only
/scaffold docs/PrivateVoting.aztec-spec.yaml
# (Detects existing contract, skips it)

# 4. Implement tests
/implement

# 5. Validate
/validate
```

---

## How It Works

### Pipeline

```
[/blueprint] Interactive or Extraction
    ↓
Blueprint.md (human-readable design)
    ↓ (auto-extracts Section 2)
Contract.aztec-spec.yaml (IR)
    ↓
[/scaffold] Reads IR + Rules/Templates
    ↓
Scaffolds (Contract + Tests with TODOs)
    ↓
[/implement] Pattern matching + Rules
    ↓
Implemented Code
    ↓
[/validate] Compile + Test + Auto-fix
    ↓
Working Contract
```

### Pattern-Driven Implementation

When `/implement` finds a TODO, it:
1. Analyzes context (branch comment, test guidance, contract source)
2. Matches to pattern (storage read, function call, revert test, etc.)
3. Generates code using pattern from `implementation-patterns.md`
4. Maintains naming conventions and formatting

**Patterns include**:
- Storage reads (public fields, maps)
- Function calls (public, private)
- Multi-account scenarios
- Revert tests with error discovery
- Nullifier enforcement (duplicate call detection)

**If no pattern matches**: Leaves TODO with explanatory comment for manual implementation.

---

## Command Reference

### `/blueprint [--source-contract <path>] [--interactive] [--output <path>]`
```bash
# Interactive mode (conversation)
/blueprint

# Extraction mode (from existing contract)
/blueprint --source-contract src/main.nr

# Hybrid mode (extract then refine)
/blueprint --source-contract src/main.nr --interactive

# Custom output location
/blueprint --output docs/MyContract.blueprint.md
```

Creates or updates:
- Blueprint markdown (`Contract.blueprint.md`) - collaborative design doc
- IR specification (`Contract.aztec-spec.yaml`) - auto-extracted from Section 2

**Modes**:
- **Interactive**: Conversational design from scratch
- **Extraction**: Auto-generate from existing contract code
- **Hybrid**: Extract structure, then refine through conversation
- **Update**: Detects existing blueprint, fills `[NEEDS CLARIFICATION]` markers

**Key features**:
- Collaborative editing (user can edit markdown directly)
- Progressive refinement (doesn't need to be complete)
- YAML validation (warns about missing required fields)
- Smart output locations (colocates files)

---

### `/scaffold <spec-file>`
```bash
/scaffold docs/Contract.aztec-spec.yaml
```

Generates:
- Contract scaffold (if `src/main.nr` doesn't exist)
- BTT tree file (`src/Contract.tree`)
- Test utils (`src/test/utils.nr`)
- Test files (`src/test/*_test.nr`)

All files have TODO markers for implementation guidance.

---

### `/implement [function-names]`
```bash
# Implement all TODOs
/implement

# Implement specific functions only
/implement cast_vote end_vote
```

Fills TODO markers with:
- Storage read assertions
- Function calls with proper accounts
- Error messages (from contract source or framework)
- Revert test patterns
- Nullifier collision tests

Compiles code after implementation to catch errors.

---

### `/validate`
```bash
/validate
```

Runs:
1. Compilation check
2. Test execution
3. Error analysis
4. Auto-fixes (unused imports, error messages)
5. TODO audit

Reports:
- Compilation status (pass/warnings/errors)
- Test results (passed/failed counts)
- Applied fixes
- Remaining TODOs with actionable suggestions

---

## Rules Update Workflow

When Aztec APIs change (e.g., `env.create_account()` → `env.create_light_account()`):

```bash
# 1. Update patterns in one file
# Edit: .claude/memory/rules/implementation-patterns.md
# Change: create_account() → create_light_account()

# 2. Regenerate code uses new patterns automatically
/scaffold docs/Contract.aztec-spec.yaml
/implement

# Done - all new code uses updated API
```

**Commands never change** - they just apply rules. Update rules, not commands.

---

## File Structure

After running the system:

```
src/
├── main.nr                      # Contract (generated or existing)
├── Contract.tree                # BTT tree (internal artifact)
└── test/
    ├── utils.nr                 # Shared test setup
    ├── constructor_test.nr      # Per-function test files
    ├── cast_vote_test.nr
    └── end_vote_test.nr

docs/
├── Contract.blueprint.md        # Human-readable design doc (collaborative)
└── Contract.aztec-spec.yaml     # Machine-readable IR (auto-extracted)

.claude/
├── memory/rules/                # Aztec-specific knowledge
├── templates/
│   ├── aztec/                  # Code structure templates
│   └── blueprint-template.md   # Blueprint template
└── commands/v2/                 # Command implementations
```

---

## Key Points

1. **Blueprint first** - Design collaboratively before code generation
2. **IR is source of truth** - YAML extracted from blueprint drives everything
3. **Rules isolate syntax** - Aztec APIs live in rules, not commands
4. **Pattern-driven** - Implementations come from patterns, not guessing
5. **Smart defaults** - Commands detect project state and do the right thing
6. **Validation loop** - Auto-fix common issues, report remaining work

---

## What This Gives You

- **Consistency**: Same IR + rules = same output (always)
- **Speed**: Minutes from idea to working code with tests
- **Maintainability**: Update rules once when APIs change
- **Quality**: Pattern-driven code follows best practices
- **Clarity**: Review design (IR) separately from implementation

---

For detailed information, see:
- `.claude/memory/rules/` - All generation and implementation rules
- `.claude/templates/` - Blueprint and code structure templates
- `.claude/commands/v2/` - Command implementations (`blueprint.md`, `scaffold.md`, `implement.md`, `validate.md`)