# Agent Briefing: V2 Implementation

**Purpose:** Comprehensive briefing for an AI agent to implement the V2 command architecture
**Target Agent:** General-purpose coding agent with access to read/write files
**Expected Duration:** 5 weeks of work
**Output:** Complete V2 system with rules, templates, and commands

---

## Your Mission

You are tasked with implementing the V2 Intermediate Representation-Driven Development system for Aztec Noir contract scaffolding and testing. This system separates design (IR) from implementation through a layered architecture with decoupled rules.

---

## Context Files You Must Read (In Order)

### 1. **Philosophy & Architecture** (Read First)
```
Location: .claude/commands/v2/README.md
Purpose: Understand WHY we're building this and the core principles
Key Sections:
- The abstraction layer approach
- How IR enables decoupling
- The two modes (Standard vs TDD)
- Why decoupling matters for fast-moving languages
Action: Read completely before starting any work
```

### 2. **Design Specification**
```
Location: docs/V2_ARCHITECTURE_DESIGN.md
Purpose: Detailed technical design of all components
Key Sections:
- Design Principles (separation of concerns)
- Architecture Overview (commands, rules, templates)
- Command Specifications (/v2:scaffold, /v2:implement, /v2:validate)
- Rules vs Instructions Separation
- File Organization
Action: Reference throughout implementation
```

### 3. **Implementation Plan**
```
Location: docs/V2_IMPLEMENTATION_ROADMAP.md
Purpose: Week-by-week breakdown of tasks
Key Sections:
- Week 1: Extract rules from documentation
- Week 2: Implement /v2:scaffold
- Week 3: Implement /v2:implement
- Week 4: Implement /v2:validate & polish
- Week 5: Test on multiple contracts
Action: Follow this sequence strictly
```

### 4. **Golden Reference** (Your Source Material)
```
Location: docs/GOLDEN_TEST_REFERENCE.md
Purpose: Working patterns that prove the approach works
Key Sections:
- Pattern 1: Shared Setup Helper (utils.nr)
- Pattern 2: Test File Structure
- Pattern 3: Reading Storage
- Pattern 4: Calling Functions
- Pattern 5: Multi-Account Tests
- Pattern 6: Revert Tests
- Pattern 7: Variable Mutability
- Pattern 8: Test Function Naming
Action: Extract all patterns into rule files
```

### 5. **Lessons Learned** (Avoid These Mistakes)
```
Location: docs/BTT_SCAFFOLD_LESSONS_LEARNED.md
Purpose: What went wrong in V1 and how to prevent it
Key Sections:
- Issue #1: Wrong TestEnvironment API (CRITICAL)
- Issue #2: Ambiguous scaffolding philosophy
- Issue #3: Missing Aztec test patterns
- Issue #4: Guessed error messages
- Issue #5: Generic contract name handling
- Issue #6: Import optimization
Action: Use this as "what NOT to do" checklist
```

### 6. **Current Working Implementation**
```
Location: src/test/*.nr
Purpose: Actual working code that V2 should generate
Files to Study:
- src/test/utils.nr (shared setup pattern)
- src/test/private_voting_constructor_test.nr (test structure)
- src/test/private_voting_cast_vote_test.nr (complex tests)
- src/test/private_voting_end_vote_test.nr (revert tests)
Action: Extract templates from these files
```

### 7. **Contract Source** (For Contract Scaffolding)
```
Location: src/main.nr
Purpose: Example of what contract scaffolds should look like
Action: Create contract scaffolding templates based on this
```

### 8. **Intermediate Representation Example**
```
Location: src/PrivateVoting.aztec-spec.yaml
Purpose: The IR format that drives everything
Key Sections:
- metadata
- contract
- roles
- state
- functions (with test_guidance)
- invariants
Action: Understand how to parse and use this format
```

---

## Your Task Breakdown

### Phase 1: Setup & Planning (Day 1)

**Read all context files in order:**
1. V2 README (philosophy)
2. Architecture Design (technical spec)
3. Implementation Roadmap (your plan)
4. Golden Reference (patterns to extract)
5. Lessons Learned (mistakes to avoid)
6. Working code (src/test/*.nr)

**After reading, create:**
```
docs/AGENT_IMPLEMENTATION_NOTES.md
```

Include:
- Your understanding of the architecture
- Questions or concerns
- Modified plan if needed
- Checklist of deliverables

---

### Phase 2: Extract Rules (Week 1)

**Goal:** Create 6 rule files in `~/.claude/memory/rules/`

**Critical Instructions:**
- Do NOT duplicate content between files
- Each rule file has ONE responsibility
- Use anchor links (#section-name) for cross-references
- Every pattern needs: ✅ Correct example, ❌ Wrong example, Validation criteria

#### Task 1.1: Create Rule Files Directory Structure
```bash
mkdir -p ~/.claude/memory/rules
touch ~/.claude/memory/rules/README.md
touch ~/.claude/memory/rules/generation-rules.md
touch ~/.claude/memory/rules/scaffolding-templates.md
touch ~/.claude/memory/rules/implementation-patterns.md
touch ~/.claude/memory/rules/btt-tree-rules.md
touch ~/.claude/memory/rules/test-naming-conventions.md
touch ~/.claude/memory/rules/error-message-discovery.md
```

#### Task 1.2: Extract Implementation Patterns
**Source:** `docs/GOLDEN_TEST_REFERENCE.md` Patterns 1-8
**Output:** `~/.claude/memory/rules/implementation-patterns.md`

**Must include:**
- TestEnvironment API (from Pattern 1)
  - Exact method names: `create_light_account()`, `deploy()`
  - Forbidden names: `create_account()`, `deploy_self()`
- Storage reading patterns (from Pattern 3)
  - Public fields
  - Map storage with `derive_storage_slot_in_map`
- Function call patterns (from Pattern 4)
  - `env.call_public()`
  - `env.call_private()`
- Revert test patterns (from Pattern 6)
- Variable mutability rules (from Pattern 7)

**Format each pattern as:**
```markdown
## Pattern Name {#anchor-id}

**When to use:** [Description]

**Correct Example:**
```noir
[Working code from golden reference]
```

**Wrong Example:**
```noir
[Common mistake from lessons learned]
```

**Validation:**
- [ ] Check 1
- [ ] Check 2
```

#### Task 1.3: Extract Scaffolding Templates
**Source:** `src/test/*.nr` actual file structures
**Output:** `~/.claude/memory/rules/scaffolding-templates.md`

**Must include:**
- Test file header template (BTT tree comment block)
- Import section template
- Section header template
- Test function template (success path)
- Test function template (revert path)
- Utils.nr template

**Use `{{VARIABLE}}` notation for placeholders:**
```noir
use crate::{{{CONTRACT_NAME}}, test::utils};

#[test]
unconstrained fn test_{{condition}}_{{action}}() {
    let (mut env, {{contract_address_var}}, admin) = utils::setup();
    // TODO: {{guidance}}
}
```

#### Task 1.4: Extract Generation Rules
**Source:** `docs/V2_ARCHITECTURE_DESIGN.md` + IR spec
**Output:** `~/.claude/memory/rules/generation-rules.md`

**Must include:**
- How to parse IR (workbook/YAML)
- How to map IR functions → function signatures
- How to map IR storage → storage declarations
- How to map IR roles → access control
- How to map IR test_guidance → test stubs
- How to generate tree from IR

#### Task 1.5: Extract Tree Rules
**Source:** `docs/BTT_SCAFFOLD_LESSONS_LEARNED.md` + `src/PrivateVoting.tree`
**Output:** `~/.claude/memory/rules/btt-tree-rules.md`

**Must include:**
- ASCII-only characters (NO Unicode box drawing)
- Node types (When/Given/It should)
- Indentation rules
- Branch structure
- How to preserve manual edits

#### Task 1.6: Extract Naming Conventions
**Source:** `docs/GOLDEN_TEST_REFERENCE.md` Pattern 8 + Lessons Learned Issue #5
**Output:** `~/.claude/memory/rules/test-naming-conventions.md`

**Must include:**
- Contract address variable naming (PascalCase → snake_case + `_contract_address`)
- Function naming (`test_{condition}_{action}[_reverts]`)
- File naming (`{contract_snake}_{function_snake}_test.nr`)
- Module naming
- Conversion algorithm with examples

#### Task 1.7: Extract Error Discovery
**Source:** `docs/GOLDEN_TEST_REFERENCE.md` Pattern 6 + Lessons Learned Issue #4
**Output:** `~/.claude/memory/rules/error-message-discovery.md`

**Must include:**
- Strategy 1: Parse contract source for assert messages
- Strategy 2: Common Aztec framework errors table
- Strategy 3: Discovery process (placeholder → run → update)
- Priority of strategies

#### Task 1.8: Create Rules README
**Output:** `~/.claude/memory/rules/README.md`

**Must include:**
- Index of all rule files with descriptions
- How commands reference rules
- How to update rules when API changes
- Cross-reference guide
- Version compatibility notes

---

### Phase 3: Create Templates (Week 1)

**Goal:** Create 3 template files in `~/.claude/templates/aztec/`

#### Task 3.1: Create Templates Directory
```bash
mkdir -p ~/.claude/templates/aztec
touch ~/.claude/templates/aztec/utils.nr.template
touch ~/.claude/templates/aztec/test-file.nr.template
touch ~/.claude/templates/aztec/test-function.nr.template
```

#### Task 3.2: Create Utils Template
**Source:** `src/test/utils.nr`
**Output:** `~/.claude/templates/aztec/utils.nr.template`

**Replace specific values with variables:**
```noir
use dep::aztec::{
    protocol_types::address::AztecAddress, test::helpers::test_environment::TestEnvironment,
};

use crate::{{CONTRACT_NAME}};

pub unconstrained fn setup() -> (TestEnvironment, AztecAddress, AztecAddress) {
    let mut env = TestEnvironment::new();

    let admin = env.create_light_account();

    let initializer_call_interface = {{CONTRACT_NAME}}::interface().constructor(admin);
    let {{contract_address_var}} =
        env.deploy("{{CONTRACT_NAME}}").with_public_initializer(admin, initializer_call_interface);

    (env, {{contract_address_var}}, admin)
}
```

**Document variables:**
```
Variables:
- {{CONTRACT_NAME}}: PascalCase contract name (e.g., PrivateVoting)
- {{contract_address_var}}: snake_case + _contract_address (e.g., voting_contract_address)
```

#### Task 3.3: Create Test File Template
**Source:** `src/test/private_voting_end_vote_test.nr` (simplest example)
**Output:** `~/.claude/templates/aztec/test-file.nr.template`

**Include:**
- BTT tree comment header
- Imports
- Section headers
- Function stubs with TODOs

#### Task 3.4: Create Test Function Template
**Source:** Test functions from golden reference
**Output:** `~/.claude/templates/aztec/test-function.nr.template`

**Two variants:**
1. Success path template
2. Revert path template (with `should_fail_with`)

---

### Phase 4: Implement `/v2:scaffold` (Week 2)

**Goal:** Create working scaffold command

#### Task 4.1: Create Command File
**Location:** `.claude/commands/v2/scaffold.md`

**Structure:**
```markdown
# /v2:scaffold

## Command Description
[Brief description]

## Arguments
[Detailed arg specs]

## Prerequisites
[What must exist before running]

## Workflow

### Step 1: Parse Arguments
- Validate --input file exists
- Set defaults for optional args

### Step 2: Load IR
- Read workbook or YAML
- Apply rules from: ~/.claude/memory/rules/generation-rules.md
- Normalize to internal model

### Step 3: Check Contract Exists
- Look for src/main.nr
- If exists: Skip contract scaffolding
- If not exists: Proceed with contract scaffolding

### Step 4: Generate Contract Scaffold (if needed)
- Apply rules from: ~/.claude/memory/rules/generation-rules.md#contract-generation
- Apply template from: ~/.claude/templates/aztec/contract.nr.template
- Output: src/main.nr with TODOs

### Step 5: Generate Tree (internal)
- Apply rules from: ~/.claude/memory/rules/btt-tree-rules.md
- Output: src/{{ContractName}}.tree

### Step 6: Generate Test Scaffolds
- Apply rules from: ~/.claude/memory/rules/generation-rules.md#test-generation
- Apply naming from: ~/.claude/memory/rules/test-naming-conventions.md
- Apply template from: ~/.claude/templates/aztec/test-file.nr.template
- Output: src/test/utils.nr
- Output: src/test/{{contract}}_{{function}}_test.nr (multiple files)
- Output: src/test.nr (module declarations)

### Step 7: Validate Structure
- Check all files created
- Check files compile (dry-run)

### Step 8: Output Summary
- List files created
- Show next steps

## Error Handling
[Common errors and solutions]

## Examples
[Usage examples]
```

**CRITICAL:**
- Command should NOT contain patterns (only workflow)
- All patterns referenced from rule files
- All templates referenced from template files
- No duplication of content

#### Task 4.2: Test on PrivateVoting
```bash
# Remove existing tests
rm -rf src/test/*

# Run scaffold
/v2:scaffold --input src/PrivateVoting.aztec-spec.yaml

# Validate output
- src/test/utils.nr exists and compiles
- 5 test files exist
- All have TODOs
- All compile
```

**Compare output to original src/test/*.nr:**
- Structure should match
- Variable names should match
- TODOs should be in correct places

---

### Phase 5: Implement `/v2:implement` (Week 3)

**Goal:** Create implementation command with pattern matching

#### Task 5.1: Create Command File
**Location:** `.claude/commands/v2/implement.md`

**Key Sections:**
- Pattern matching algorithm
- Contract analysis (extract storage, functions, errors)
- TODO identification
- Implementation generation
- Modes (standard, TDD, contract-only)

#### Task 5.2: Implement Pattern Matching
**Algorithm:**
```
For each TODO:
1. Parse branch comment → Extract intent
   "It should set X to Y" → Storage write check pattern
   "It should revert with ERROR" → Revert pattern

2. Analyze contract → Find context
   Extract: storage layout, function names, error messages

3. Match pattern → Select template
   Use: ~/.claude/memory/rules/implementation-patterns.md

4. Extract parameters → Fill template
   Field names, function names, values from IR

5. Generate code → Replace TODO
   Output: Working implementation

6. Validate → Check correctness
   Does it compile? Does it make sense?
```

#### Task 5.3: Test on PrivateVoting
```bash
# Start with scaffolds (regenerated with TODOs)
/v2:scaffold --input src/PrivateVoting.aztec-spec.yaml --force

# Implement
/v2:implement

# Validate
bun run compile
bun run test

# Expected: 16/16 tests passing
```

**Compare output to docs/GOLDEN_TEST_REFERENCE.md:**
- Implementations should match patterns
- All tests should pass
- No manual corrections needed

---

### Phase 6: Implement `/v2:validate` (Week 4)

**Goal:** Create validation and auto-fix command

#### Task 6.1: Create Command File
**Location:** `.claude/commands/v2/validate.md`

**Features:**
- Compile checking (run `bun run compile`)
- Test execution (run `bun run test`)
- Error categorization (critical vs warning)
- Coverage analysis
- Fix suggestions

#### Task 6.2: Implement Auto-Fixes
- Unused import warnings → Suggest removal
- Wrong error messages → Extract from actual error
- Missing imports → Suggest additions

---

### Phase 7: Create Contract Scaffolding (Week 2-3)

**Goal:** Enable scaffolding contracts from IR

#### Task 7.1: Create Contract Template
**Source:** `src/main.nr`
**Output:** `~/.claude/templates/aztec/contract.nr.template`

**Template structure:**
```noir
use dep::aztec::macros::aztec;

#[aztec]
pub contract {{CONTRACT_NAME}} {
    use dep::aztec::{
        {{#each imports}}
        {{this}},
        {{/each}}
    };

    #[storage]
    struct Storage<Context> {
        {{#each storage_fields}}
        {{name}}: {{type}}<{{params}}, Context>,
        {{/each}}
    }

    {{#each functions}}
    #[{{visibility}}]
    {{#if is_initializer}}#[initializer]{{/if}}
    fn {{name}}({{params}}) {
        // TODO: Implement {{name}}
        // From IR: {{description}}
        {{#if test_guidance}}
        // Test guidance:
        {{#each test_guidance.happy_paths}}
        // - {{this}}
        {{/each}}
        {{/if}}
    }
    {{/each}}
}
```

#### Task 7.2: Create Contract Scaffolding Rules
**Output:** `~/.claude/memory/rules/contract-scaffolding-rules.md`

**Must include:**
- How to map IR storage → Aztec storage types
- How to map IR functions → function signatures with attributes
- How to map IR roles → access control patterns
- How to generate imports from IR
- TODO placement and guidance

---

### Phase 8: Test on Multiple Contracts (Week 5)

**Goal:** Validate system works across different contract types

#### Task 8.1: Create Simple Token Contract
**Steps:**
1. Write IR (workbook) for basic token
2. Run `/v2:scaffold`
3. Run `/v2:implement --tdd`
4. Validate all tests pass

**Success Criteria:**
- Scaffolds generate correctly
- Pattern matching works
- Tests pass
- No manual corrections

#### Task 8.2: Create Complex DAO Contract
**Steps:**
1. Write IR for multi-role DAO
2. Run `/v2:scaffold`
3. Run `/v2:implement`
4. Handle edge cases

**Success Criteria:**
- Complex access control patterns work
- Multi-account tests work
- State dependencies handled

#### Task 8.3: Create Library (Non-Contract)
**Steps:**
1. Write IR for pure Noir functions
2. Run `/v2:scaffold`
3. Should detect library vs contract
4. Use different templates

**Success Criteria:**
- Detects library correctly
- No TestEnvironment usage
- Pure function tests

---

## Critical Requirements

### Must-Have Quality Standards

1. **No Pattern Duplication**
   - Commands reference rules, never duplicate
   - Rules are single source of truth
   - Templates are in template files, not commands

2. **Cross-References Work**
   - All `#anchor-id` links functional
   - Rule files reference each other correctly
   - Commands reference rules with correct paths

3. **Validation at Each Stage**
   - After each phase, validate output
   - Compare to golden reference
   - Run compilation and tests

4. **Documentation**
   - Every rule file has clear examples
   - Every template has variable documentation
   - Every command has usage examples

5. **Avoid V1 Mistakes**
   - NO wrong API methods (create_account → create_light_account)
   - NO Unicode in tree comments
   - NO ambiguous TODO guidance
   - NO guessed error messages
   - NO variable name mistakes (contract → contract_address)

---

## Validation Checklist

After each phase, verify:

### Phase 1 Completion:
- [ ] 7 rule files exist in `~/.claude/memory/rules/`
- [ ] Rules README exists with index
- [ ] All patterns from golden reference extracted
- [ ] All cross-references work
- [ ] No content duplication

### Phase 2 Completion:
- [ ] 3 template files exist in `~/.claude/templates/aztec/`
- [ ] All variables documented
- [ ] Templates compile when variables filled

### Phase 3 Completion:
- [ ] `/v2:scaffold` command exists
- [ ] Command references rules correctly
- [ ] Running on PrivateVoting produces correct output
- [ ] Output compiles
- [ ] Structure matches golden reference

### Phase 4 Completion:
- [ ] `/v2:implement` command exists
- [ ] Pattern matching works
- [ ] Running on PrivateVoting produces working tests
- [ ] 16/16 tests pass
- [ ] No manual corrections needed

### Phase 5 Completion:
- [ ] `/v2:validate` command exists
- [ ] Detects compilation errors
- [ ] Runs tests
- [ ] Suggests fixes

### Phase 6 Completion:
- [ ] Contract scaffolding works
- [ ] Can generate contract from IR
- [ ] TDD mode works

### Phase 7 Completion:
- [ ] Tested on 3 different contracts
- [ ] All pass validation
- [ ] No command changes needed

---

## Output Deliverables

### At End of Week 1:
```
~/.claude/memory/rules/
├── README.md
├── generation-rules.md
├── scaffolding-templates.md
├── implementation-patterns.md
├── btt-tree-rules.md
├── test-naming-conventions.md
└── error-message-discovery.md

~/.claude/templates/aztec/
├── utils.nr.template
├── test-file.nr.template
├── test-function.nr.template
└── contract.nr.template
```

### At End of Week 2:
```
.claude/commands/v2/
├── README.md (already exists)
└── scaffold.md
```

### At End of Week 3:
```
.claude/commands/v2/
├── README.md
├── scaffold.md
└── implement.md
```

### At End of Week 4:
```
.claude/commands/v2/
├── README.md
├── scaffold.md
├── implement.md
└── validate.md
```

### At End of Week 5:
```
docs/
├── V2_TEST_RESULTS.md (new - validation report)
└── V2_MIGRATION_GUIDE.md (new - how to use V2)
```

---

## Success Metrics

**The system is successful if:**

1. **Running on PrivateVoting produces golden reference output**
   - `/v2:scaffold` generates same structure
   - `/v2:implement` generates same implementations
   - 16/16 tests pass
   - Zero manual corrections

2. **Rules are reusable and maintainable**
   - Can update Aztec API by editing one file
   - Can regenerate all code from updated rules
   - No command changes needed for API updates

3. **Works on new contracts**
   - Simple token: scaffolds and implements correctly
   - Complex DAO: handles multi-role, state dependencies
   - Library code: detects and uses correct templates

4. **Quality is measurable**
   - Compilation success rate: 100%
   - Test pass rate: 100% (when patterns match)
   - Manual correction rate: 0%

---

## Communication Protocol

### Questions and Concerns
If you encounter issues or have questions:
1. Document in `docs/AGENT_IMPLEMENTATION_NOTES.md`
2. Include: issue description, proposed solution, alternatives considered
3. Continue with clear plan or wait for human input if blocked

### Progress Updates
After each major task:
1. Update implementation notes with status
2. List completed items
3. List next items
4. Note any deviations from plan

### Final Report
At end of implementation:
1. Create `docs/V2_IMPLEMENTATION_COMPLETE.md`
2. Include: what was built, what works, what needs refinement
3. Include: validation results (all tests)
4. Include: lessons learned for future improvements

---

## Getting Started

### First Actions (Day 1):

1. **Read all context files in order** (2-3 hours)
   - V2 README
   - Architecture Design
   - Implementation Roadmap
   - Golden Reference
   - Lessons Learned
   - Working code examples

2. **Create your notes** (30 minutes)
   ```bash
   touch docs/AGENT_IMPLEMENTATION_NOTES.md
   ```
   Document:
   - Your understanding
   - Any questions
   - Modified plan if needed

3. **Start Phase 1** (Week 1)
   - Create directory structure
   - Start with `implementation-patterns.md`
   - Extract from golden reference

4. **Validate frequently**
   - After each rule file, review it
   - Check cross-references work
   - Ensure no duplication

### Timeline:
- **Week 1:** Rules + Templates
- **Week 2:** `/v2:scaffold` command
- **Week 3:** `/v2:implement` command
- **Week 4:** `/v2:validate` command + polish
- **Week 5:** Test on multiple contracts

---

## Important Reminders

1. **Focus on one layer at a time**
   - Don't mix concerns
   - Complete one phase before moving to next

2. **Follow the golden reference exactly**
   - It's the proof that this works
   - Don't deviate from proven patterns

3. **Preserve decoupling**
   - Commands = workflow only
   - Rules = patterns only
   - Templates = structure only

4. **Test constantly**
   - After each rule file
   - After each command
   - On PrivateVoting contract

5. **Document everything**
   - Why you made choices
   - What patterns you extracted
   - How to use what you built

---

**Good luck! The architecture is sound, the patterns are proven, and the plan is clear. You've got this. 🚀**

---

## Reference Quick Links

- Philosophy: `.claude/commands/v2/README.md`
- Architecture: `docs/V2_ARCHITECTURE_DESIGN.md`
- Roadmap: `docs/V2_IMPLEMENTATION_ROADMAP.md`
- Golden Reference: `docs/GOLDEN_TEST_REFERENCE.md`
- Lessons Learned: `docs/BTT_SCAFFOLD_LESSONS_LEARNED.md`
- Working Tests: `src/test/*.nr`
- Working Contract: `src/main.nr`
- IR Example: `src/PrivateVoting.aztec-spec.yaml`

**Total Context: ~200 KB of comprehensive documentation**

**End of Briefing**