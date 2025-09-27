# V2 Architecture Design Plan

**Date:** 2025-09-27
**Purpose:** Design new command architecture based on lessons learned
**Status:** Design Phase - Not Yet Implemented

---

## Table of Contents

1. [Design Principles](#design-principles)
2. [Architecture Overview](#architecture-overview)
3. [Command Specifications](#command-specifications)
4. [Rules vs Instructions Separation](#rules-vs-instructions-separation)
5. [File Organization](#file-organization)
6. [Workflow Design](#workflow-design)
7. [Implementation Plan](#implementation-plan)

---

## Design Principles

### 1. Separation of Concerns

**Problem (V1):**
Commands mixed workflow instructions with implementation rules, making them:
- Hard to maintain (rules scattered throughout instructions)
- Hard to reuse (patterns buried in prose)
- Hard to update (one change requires editing entire command)

**Solution (V2):**
```
Commands (Workflow)              Rules (Patterns)
├── What to do                   ├── How to do it
├── When to do it                ├── Why it matters
├── Order of operations          ├── Examples
└── User interactions            └── Validation
```

**Example:**
```markdown
# Command (workflow)
1. Read workbook
2. Apply tree generation rules from `~/.claude/memory/rules/btt-tree-rules.md`
3. Generate tree file
4. Show tree to user for approval

# Rules file (patterns)
## Tree Node Naming Rules
- Condition nodes: Start with "When" or "Given"
- Action nodes: Start with "It should"
- Use plain ASCII only (no Unicode)
...
```

---

### 2. Progressive Disclosure

**Problem (V1):**
Single scaffold command tried to do too much, leading to ambiguity about what to generate.

**Solution (V2):**
Three-stage workflow with clear boundaries:

```
Stage 1: Generate Tree + Scaffold Structure
   ↓ (User reviews tree)
Stage 2: Generate TODO Stubs
   ↓ (User reviews scaffolds, may implement manually)
Stage 3: Generate Full Implementations (optional)
```

Each stage is reversible and reviewable.

---

### 3. Validation Gates

**Problem (V1):**
No opportunity to review before moving to next step.

**Solution (V2):**
Built-in checkpoints:

```
[gen-and-scaffold]
   ↓
Tree generated → PAUSE → User approves?
   ↓ YES
Scaffolds generated → DONE

[implement] (separate command)
   ↓
Scaffolds exist? → Read patterns → Generate implementations
```

---

### 4. Pattern Library

**Problem (V1):**
Patterns were examples in prose, not reusable rules.

**Solution (V2):**
Centralized pattern library in `~/.claude/memory/rules/`:

```
rules/
├── aztec-test-patterns.md       # How to write Aztec tests
├── btt-tree-rules.md            # How to structure trees
├── test-naming-conventions.md   # Naming rules
└── error-message-discovery.md   # How to find error messages
```

Commands reference these rules, don't duplicate them.

---

## Architecture Overview

### High-Level Flow

```
Input: Workbook.md or Spec YAML
   ↓
[Command 1: gen-and-scaffold]
   ├─→ Read input
   ├─→ Apply tree rules → Generate .tree file
   ├─→ Show tree to user
   ├─→ If approved: Apply scaffold rules → Generate test files (TODOs only)
   └─→ Output: .tree + test scaffolds
   ↓
[Command 2: implement] (optional)
   ├─→ Read scaffolds
   ├─→ Read contract source
   ├─→ Apply implementation patterns from rules
   ├─→ Generate full test implementations
   └─→ Output: Complete tests
   ↓
[Validation]
   ├─→ bun run compile
   └─→ bun run test
```

---

### Component Breakdown

#### Components
1. **Commands** (workflow orchestration)
   - `/v2:gen-and-scaffold` - Generate tree + scaffolds
   - `/v2:implement` - Fill in implementations
   - `/v2:validate` - Run compile + test

2. **Rules** (pattern definitions)
   - Tree generation rules
   - Scaffold structure rules
   - Implementation pattern rules
   - Validation rules

3. **Templates** (code skeletons)
   - utils.nr template
   - test file template
   - test function template

4. **Validators** (quality checks)
   - Tree syntax validator
   - Scaffold completeness validator
   - Implementation correctness validator

---

## Command Specifications

### Command 1: `/v2:gen-and-scaffold`

#### Purpose
Generate BTT tree from workbook/spec, optionally scaffold test structure with TODO stubs.

#### Signature
```bash
/v2:gen-and-scaffold [options]
```

#### Options
```
--input <path>              Path to workbook.md or .aztec-spec.yaml
--output-tree <path>        Tree file output (default: derive from input)
--scaffold [true|false]     Also generate scaffolds (default: true)
--interactive [true|false]  Pause for approval after tree (default: true)
--output-dir <path>         Test directory (default: src/test/)
```

#### Workflow
```
1. Parse Arguments
   └─→ Validate input file exists

2. Load Input
   └─→ Read workbook or YAML spec
   └─→ Normalize to internal model

3. Generate Tree
   └─→ Apply rules from: ~/.claude/memory/rules/btt-tree-rules.md
   └─→ Build hierarchical tree structure
   └─→ Write .tree file

4. Interactive Gate (if --interactive)
   └─→ Display tree to user
   └─→ Ask: "Approve tree? (yes/no/edit)"
   └─→ If 'no': Exit
   └─→ If 'edit': Wait for user to edit tree file
   └─→ If 'yes': Continue

5. Generate Scaffolds (if --scaffold)
   └─→ Apply rules from: ~/.claude/memory/rules/scaffold-structure-rules.md
   └─→ Generate utils.nr (shared setup)
   └─→ Generate test files (one per function)
   └─→ All tests have TODOs only (no implementation)
   └─→ Write test.nr (module declarations)

6. Validate (dry-run)
   └─→ Check files compile (should compile with TODOs)
   └─→ Report status

7. Output Summary
   └─→ Files created
   └─→ Next steps (run /v2:implement or implement manually)
```

#### Key Behaviors

**Tree Generation:**
- Follows BTT grammar (When/Given/It should)
- ASCII-only characters
- One tree per contract function
- Preserves manual edits if tree exists

**Scaffold Generation:**
- Minimal stubs with `assert(false, "TODO: implement")`
- Correct imports (from rules)
- Correct function signatures (`unconstrained fn`)
- Correct variable names (from naming conventions)
- Branch path comments
- Section headers

**Does NOT:**
- Generate implementations
- Fill in test logic
- Guess at storage reads or function calls
- Make assumptions about contract behavior

---

### Command 2: `/v2:implement`

#### Purpose
Generate full test implementations from scaffolds using pattern library.

#### Signature
```bash
/v2:implement [options]
```

#### Options
```
--test-dir <path>           Test directory (default: src/test/)
--contract <path>           Contract source file (for analysis)
--functions <names>         Only implement these functions (default: all)
--pattern-mode <mode>       Pattern matching strategy (default: conservative)
--dry-run                   Show what would be generated
```

#### Workflow
```
1. Parse Arguments
   └─→ Validate test directory exists
   └─→ Validate contract source exists

2. Analyze Existing Scaffolds
   └─→ Read all *_test.nr files
   └─→ Identify TODOs vs implemented tests
   └─→ Parse tree comments to understand intent

3. Analyze Contract Source
   └─→ Extract function signatures
   └─→ Extract storage layout
   └─→ Extract error messages from asserts
   └─→ Identify public vs private functions

4. Pattern Matching
   └─→ Apply rules from: ~/.claude/memory/rules/aztec-test-patterns.md
   └─→ For each TODO test:
       ├─→ Parse branch description
       ├─→ Match to pattern (storage read, function call, revert, etc.)
       ├─→ Extract parameters (field names, function names, error messages)
       └─→ Generate implementation using pattern template

5. Generate Implementations
   └─→ For each matched pattern:
       ├─→ Generate setup code
       ├─→ Generate action code (function calls)
       ├─→ Generate assertion code (storage checks)
       └─→ Replace TODO with implementation

6. Preserve Existing Code
   └─→ Never overwrite already-implemented tests
   └─→ Only fill in TODOs

7. Validate
   └─→ bun run compile (must pass)
   └─→ bun run test (may fail - tests need to be correct)

8. Output Summary
   └─→ Tests implemented
   └─→ Tests skipped (already implemented)
   └─→ Tests failed (couldn't match pattern)
   └─→ Validation status
```

#### Pattern Matching Strategies

**Conservative (default):**
- Only generate for high-confidence patterns
- Leave ambiguous tests as TODOs
- Example: "It should set X to Y" → Storage read pattern

**Aggressive:**
- Attempt to generate for all patterns
- May produce incorrect tests
- Requires more validation

**Manual:**
- Don't generate implementations
- Only validate structure

#### Key Behaviors

**Pattern Recognition:**
Matches tree branch descriptions to implementation patterns:

| Branch Description | Pattern | Generated Code |
|-------------------|---------|----------------|
| "It should set X to true" | Storage write check | Read storage, assert_eq |
| "It should increment X by 1" | Map increment check | Read map, assert count |
| "It should revert with ERROR" | Revert test | Call function, expect failure |
| "It should emit EVENT" | Event check | Call function, check events |

**Does NOT:**
- Implement tests without pattern match
- Guess at correct values
- Assume contract logic
- Override existing implementations

---

### Command 3: `/v2:validate` (Bonus)

#### Purpose
Run compilation and tests, compare to expected outcomes.

#### Signature
```bash
/v2:validate [options]
```

#### Options
```
--fix-imports               Auto-fix unused import warnings
--update-errors             Update error messages in should_fail_with
--report <path>             Save validation report
```

#### Workflow
```
1. Run Compilation
   └─→ bun run compile
   └─→ Capture errors and warnings

2. Analyze Compilation Results
   └─→ Critical errors: Report and stop
   └─→ Warnings: Categorize (unused imports, etc.)
   └─→ Offer fixes for common issues

3. Run Tests
   └─→ bun run test
   └─→ Capture pass/fail results

4. Analyze Test Results
   └─→ Expected failures (TODOs): OK
   └─→ Unexpected failures: Report details
   └─→ Wrong error messages: Offer to update

5. Generate Report
   └─→ Summary statistics
   └─→ Issues found
   └─→ Suggested fixes
   └─→ Coverage analysis

6. Interactive Fixes (optional)
   └─→ Auto-fix unused imports
   └─→ Update error messages from actual errors
   └─→ Re-run validation
```

---

## Rules vs Instructions Separation

### Principle

**Commands (Instructions):**
- WHAT to do
- WHEN to do it
- ORDER of operations
- USER interactions
- ERROR handling

**Rules (Knowledge):**
- HOW to do it correctly
- WHY it matters
- EXAMPLES of correct patterns
- ANTI-PATTERNS to avoid
- VALIDATION criteria

---

### Example Separation

#### Before (V1): Everything in Command
```markdown
# /ds:2-scaffold

...

## TestEnvironment API

You must use these exact methods:
- env.create_light_account()
- env.deploy("ContractName")

Example:
```noir
let admin = env.create_light_account();
```

Why: Using create_account() will fail...
```

**Problems:**
- Rules buried in instructions
- Hard to reference from other commands
- Hard to update (must edit command)
- Can't validate against rules programmatically

---

#### After (V2): Separated

**Command File:** `~/.claude/commands/v2/gen-and-scaffold.md`
```markdown
# /v2:gen-and-scaffold

## Step 5: Generate Scaffolds

1. Read utils.nr template from rules
2. Apply TestEnvironment API rules from:
   `~/.claude/memory/rules/aztec-test-patterns.md#testenv-api`
3. Apply variable naming rules from:
   `~/.claude/memory/rules/test-naming-conventions.md`
4. Generate utils.nr
5. Validate against rules
```

**Rules File:** `~/.claude/memory/rules/aztec-test-patterns.md`
```markdown
# Aztec Test Patterns

## TestEnvironment API {#testenv-api}

### Required Methods

**Account Creation:**
```noir
let account = env.create_light_account();
```
❌ FORBIDDEN: `create_account()`, `create_user()`

**Contract Deployment:**
```noir
let address = env.deploy("ContractName")
    .with_public_initializer(admin, interface);
```
❌ FORBIDDEN: `deploy_self()`, `deploy_contract()`

### Why These Methods

The Aztec TestEnvironment has specific method names...

### Validation

Check generated code contains:
- [ ] `create_light_account()` (not `create_account`)
- [ ] `deploy("Name")` (not `deploy_self`)
```

**Benefits:**
- Rules are reusable across commands
- Rules are version-controlled separately
- Rules can be validated programmatically
- Rules can be referenced by line (#testenv-api)
- Commands stay focused on workflow

---

## File Organization

### Current Structure (V1)
```
~/.claude/commands/
└── ds/
    ├── 1-treegen.md
    └── 2-scaffold.md
```

### Proposed Structure (V2)

```
~/.claude/
├── commands/
│   └── v2/
│       ├── gen-and-scaffold.md          # Combined tree + scaffold workflow
│       ├── implement.md                 # Implementation generator
│       └── validate.md                  # Validation runner
├── memory/
│   ├── aztec-noir-meta-language.yaml    # (existing) Contract spec schema
│   ├── constitution.md                  # (existing) Project principles
│   └── rules/                           # ⭐ NEW: Pattern library
│       ├── README.md                    # Rules index and usage guide
│       ├── btt-tree-rules.md           # How to generate trees
│       ├── scaffold-structure-rules.md  # How to structure scaffolds
│       ├── aztec-test-patterns.md      # Aztec-specific test patterns
│       ├── test-naming-conventions.md  # Naming rules for tests
│       ├── error-message-discovery.md  # How to find error messages
│       └── validation-checklists.md    # Quality criteria
└── templates/                           # ⭐ NEW: Code templates
    └── aztec/
        ├── utils.nr.template            # Shared setup template
        ├── test-file.nr.template        # Test file structure
        └── test-function.nr.template    # Individual test template
```

---

### Rules Directory Structure

#### `~/.claude/memory/rules/README.md`
```markdown
# BTT Test Generation Rules

This directory contains reusable patterns and rules for generating
Aztec Noir contract tests using the Branching Tree Technique.

## Rule Files

1. **btt-tree-rules.md** - Tree structure and syntax
2. **scaffold-structure-rules.md** - Test file organization
3. **aztec-test-patterns.md** - Aztec-specific patterns
4. **test-naming-conventions.md** - Naming conventions
5. **error-message-discovery.md** - Finding error messages
6. **validation-checklists.md** - Quality criteria

## Usage

Commands reference rules using file paths:
```
Apply rules from: ~/.claude/memory/rules/aztec-test-patterns.md
```

## Maintenance

When patterns change:
1. Update rule file
2. Commands automatically use new rules
3. No need to update command files
```

---

#### `~/.claude/memory/rules/aztec-test-patterns.md`

```markdown
# Aztec Test Patterns

**Purpose:** Reusable patterns for writing Aztec Noir contract tests
**Referenced by:** /v2:implement, /v2:gen-and-scaffold
**Last updated:** 2025-09-27

---

## TestEnvironment API {#testenv-api}

[Exact API patterns from Golden Reference]

---

## Storage Reading Patterns {#storage-patterns}

### Public Field Pattern {#storage-public-field}

[Pattern from Golden Reference Pattern 3]

### Map Storage Pattern {#storage-map}

[Pattern from Golden Reference Pattern 3]

---

## Function Call Patterns {#function-calls}

[Patterns from Golden Reference Pattern 4]

---

## Revert Test Pattern {#revert-tests}

[Pattern from Golden Reference Pattern 6]

---

## Validation

Each pattern includes:
- ✅ Correct example
- ❌ Incorrect example
- Validation criteria
- Common mistakes
```

---

#### `~/.claude/memory/rules/test-naming-conventions.md`

```markdown
# Test Naming Conventions

**Purpose:** Consistent naming across all generated tests
**Referenced by:** /v2:gen-and-scaffold, /v2:implement

---

## Variable Naming {#variable-naming}

### Contract Address Variables {#contract-address-vars}

**Rule:** Convert PascalCase to snake_case + `_contract_address`

**Examples:**
| Contract | Variable |
|----------|----------|
| PrivateVoting | voting_contract_address |
| TokenContract | token_contract_address |

**Algorithm:**
[From Lessons Learned]

---

## Function Naming {#function-naming}

**Pattern:** `test_{condition}_{action}[_reverts]`

[From Golden Reference]

---

## File Naming {#file-naming}

**Pattern:** `{contract_snake}_{function_snake}_test.nr`

[Examples]
```

---

## Workflow Design

### User Journey: Complete Workflow

```
1. User writes contract: src/main.nr

2. User creates workbook: src/ContractName.workbook.md
   └─→ Documents: purpose, functions, test scenarios

3. User runs: /v2:gen-and-scaffold --input src/ContractName.workbook.md
   ├─→ Command reads workbook
   ├─→ Command applies rules to generate tree
   ├─→ Command shows tree: src/ContractName.tree
   └─→ Command asks: "Approve tree?"

4. User reviews tree
   ├─→ Option A: Approve → Continue
   ├─→ Option B: Edit tree manually → Re-approve
   └─→ Option C: Reject → Exit, fix workbook

5. Command generates scaffolds (if approved)
   ├─→ Creates: src/test/utils.nr
   ├─→ Creates: src/test/contract_function_test.nr (multiple files)
   ├─→ Creates: src/test.nr
   └─→ All tests have TODOs only

6. Validation
   ├─→ Run: bun run compile (should pass)
   └─→ Run: bun run test (fails with TODO messages - expected)

7. User decision point:
   ├─→ Option A: Implement manually (edit test files)
   └─→ Option B: Run: /v2:implement (auto-generate)

8a. If manual implementation:
    └─→ User fills in TODOs, uses Golden Reference patterns

8b. If auto-generate:
    ├─→ Command reads scaffolds
    ├─→ Command analyzes contract
    ├─→ Command matches patterns
    ├─→ Command generates implementations
    └─→ Command validates

9. Final validation:
   ├─→ Run: /v2:validate
   └─→ All tests pass or have clear failure reasons

10. Done: 16/16 tests (or whatever coverage)
```

---

### Decision Points

#### When to Use Each Command

**Use `/v2:gen-and-scaffold`:**
- Starting new test suite
- Have workbook or spec YAML
- Want scaffolds with TODOs
- Want to review tree before scaffolding

**Use `/v2:implement`:**
- Have scaffolds already
- Want auto-generated implementations
- Trust pattern matching
- Want to save time

**Use `/v2:validate`:**
- After any changes
- Before committing
- To check coverage
- To fix common issues

---

## Implementation Plan

### Phase 1: Extract Rules (Week 1)

#### Tasks
1. ✅ Create `~/.claude/memory/rules/` directory
2. ✅ Extract patterns from Golden Reference → rules files
3. ✅ Extract naming conventions → rules files
4. ✅ Extract validation criteria → rules files
5. ✅ Create rules README with index
6. ✅ Cross-reference rules (link patterns together)

#### Deliverables
- [ ] 6 rule files in `~/.claude/memory/rules/`
- [ ] README with index
- [ ] All patterns from Golden Reference extracted
- [ ] All lessons from Lessons Learned extracted

---

### Phase 2: Create Templates (Week 1)

#### Tasks
1. ✅ Create `~/.claude/templates/aztec/` directory
2. ✅ Extract utils.nr template from Golden Reference
3. ✅ Extract test file template
4. ✅ Extract test function templates (success, revert)
5. ✅ Add template variables documentation

#### Deliverables
- [ ] 3 template files
- [ ] Template variable guide
- [ ] Template usage examples

---

### Phase 3: Implement `/v2:gen-and-scaffold` (Week 2)

#### Tasks
1. ✅ Create command file: `~/.claude/commands/v2/gen-and-scaffold.md`
2. ✅ Reference rules files (don't duplicate patterns)
3. ✅ Implement tree generation step
4. ✅ Implement interactive approval gate
5. ✅ Implement scaffold generation step
6. ✅ Test on PrivateVoting contract

#### Validation Criteria
- [ ] Generates correct tree (ASCII only)
- [ ] Waits for user approval
- [ ] Generates compilable scaffolds
- [ ] All scaffolds have TODOs only
- [ ] Matches Golden Reference structure
- [ ] No API method errors

---

### Phase 4: Implement `/v2:implement` (Week 3)

#### Tasks
1. ✅ Create command file: `~/.claude/commands/v2/implement.md`
2. ✅ Implement pattern matching engine
3. ✅ Implement code generation from patterns
4. ✅ Implement preservation of existing code
5. ✅ Test on PrivateVoting scaffolds

#### Validation Criteria
- [ ] Correctly identifies TODOs
- [ ] Matches patterns accurately
- [ ] Generates correct implementations
- [ ] Never overwrites existing code
- [ ] Output matches Golden Reference
- [ ] All tests pass or fail correctly

---

### Phase 5: Implement `/v2:validate` (Week 4)

#### Tasks
1. ✅ Create command file: `~/.claude/commands/v2/validate.md`
2. ✅ Implement compilation checking
3. ✅ Implement test running
4. ✅ Implement error message extraction
5. ✅ Implement auto-fix suggestions

#### Validation Criteria
- [ ] Detects compilation errors
- [ ] Categorizes warnings
- [ ] Runs tests correctly
- [ ] Identifies error message mismatches
- [ ] Suggests correct fixes
- [ ] Can auto-apply fixes

---

### Phase 6: Test on Multiple Contracts (Week 5)

#### Test Contracts
1. **PrivateVoting** (existing - validation)
2. **Simple Token** (basic ERC20-like)
3. **Complex DAO** (multiple functions, roles)
4. **Library Code** (non-contract Noir)

#### Success Criteria
- [ ] All contracts generate correct scaffolds
- [ ] Pattern matching works across different contracts
- [ ] Variable naming works for all contract names
- [ ] No manual corrections needed
- [ ] All tests pass or have clear TODO reasons

---

## Success Metrics

### Quantitative Goals

| Metric | V1 (Current) | V2 (Target) |
|--------|--------------|-------------|
| Compilation errors | 2 (API issues) | 0 |
| Manual corrections | ~5 per contract | 0 |
| Time to scaffold | 5 min + 10 min fixes | 2 min total |
| Pattern reusability | 0% (embedded) | 100% (extracted) |
| Command maintainability | Low (all in command) | High (separated) |

### Qualitative Goals

- ✅ Clear separation of concerns
- ✅ Reusable pattern library
- ✅ Progressive workflow with validation gates
- ✅ Self-documenting rules
- ✅ Easy to update (change rules, not commands)
- ✅ Scales to new contract types

---

## Risk Analysis

### Risks & Mitigations

#### Risk 1: Pattern Matching Too Complex
**Impact:** High - Core feature of /v2:implement
**Mitigation:**
- Start conservative (only high-confidence patterns)
- Manual fallback always available
- Iteratively improve pattern library

#### Risk 2: Rules Out of Sync with Commands
**Impact:** Medium - Commands might not follow latest rules
**Mitigation:**
- Version rules files
- Commands reference specific rule versions
- Validation checks rules used vs rules available

#### Risk 3: Too Many Files to Maintain
**Impact:** Low - More files but better organized
**Mitigation:**
- Clear README in rules directory
- Cross-reference rules
- Single source of truth for each pattern

---

## Next Steps

### Immediate Actions (Today)

1. ✅ Create directory structure:
   ```bash
   mkdir -p ~/.claude/commands/v2
   mkdir -p ~/.claude/memory/rules
   mkdir -p ~/.claude/templates/aztec
   ```

2. ✅ Extract first rule file:
   - Start with `aztec-test-patterns.md`
   - Copy from Golden Reference
   - Format as reusable rules

3. ✅ Create first template:
   - `utils.nr.template`
   - With variable placeholders

4. ✅ Draft `/v2:gen-and-scaffold` command:
   - References rules, doesn't duplicate
   - Clear workflow steps
   - Validation gates

### This Week

1. Complete all rule files extraction
2. Complete all templates
3. Implement `/v2:gen-and-scaffold`
4. Test on PrivateVoting

### Next Week

1. Implement `/v2:implement`
2. Test pattern matching
3. Validate against Golden Reference

---

**End of Design Document**

This design provides the blueprint for V2 implementation based on all lessons learned from V1.