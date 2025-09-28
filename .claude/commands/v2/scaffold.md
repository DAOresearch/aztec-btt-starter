---
description: Generate Aztec Noir scaffolds from IR specification
argument-hint: <spec-file>
allowed-tools: Read, Write, Edit, Glob, Grep
---

You are implementing the V2 scaffold command for IR-driven Aztec Noir development. Your task is to generate complete contract and test scaffolds from an Intermediate Representation (IR) specification file, producing TODO-focused structure without implementation logic.

<context>
<generation_rules>
# Generation Rules
Defines how to transform Aztec IR (workbook/YAML) into contract scaffolds, test trees, and TODO-focused test files. Commands must reference these rules rather than embedding logic.

---

## IR Loading & Normalization {#ir-normalization}

**When to use:** Immediately after reading workbook (`.md`) or YAML (`.aztec-spec.yaml`) inputs.

**Correct Example:**
- Parse YAML into structured objects (`metadata`, `contract`, `functions`, `state`, `test_guidance`).
- Normalize workbook sections into the same schema (e.g., headings → arrays).

**Wrong Example:**
- Treat workbook text as free-form strings without converting to structured fields.

**Validation:**
- [ ] Required fields: `contract.name`, `functions[].name`, `functions[].kind`, `state.public`.
- [ ] Optional sections default to empty arrays/maps (e.g., missing `test_guidance` yields empty lists).
- [ ] Preserve ordering supplied in IR; later stages rely on index positions.

---

## Contract Scaffold Mapping {#contract-mapping}

**When to use:** Generating `src/main.nr` when contract implementation is absent or TDD mode demands fresh skeleton.

**Correct Example:**
```text
Function: cast_vote (private_function)
→ Attributes: #[private]
→ Parameters: candidate: Field (origin: private)
→ TODO block includes test guidance summary.
```

**Wrong Example:**
```text
Generated function signature omits visibility attribute or misorders parameters.
```

**Rules:**
- Map `kind` to attribute flags:
  - `public_function` → `#[public]`
  - `private_function` → `#[private]`
  - `internal/public_internal` → include `#[internal]` if IR marks internal visibility.
  - `unconstrained_function` → `#[utility]` plus `#[public]` when IR indicates external access.
- `mutability` guides TODO comment wording (`state_changing` vs `view`).
- Parameters: maintain order and types exactly as defined in IR; include origin-specific notes in TODO comment if relevant.
- Storage: iterate `state.public` to produce struct entries using Aztec storage wrapper types (`PublicMutable`, `PublicImmutable`, `Map<...>`). Use `docs/V2_ARCHITECTURE_DESIGN.md` mappings.

**Validation:**
- [ ] Each function has attributes matching IR `kind`/`mutability`.
- [ ] Constructor flagged with `#[initializer]` when IR `roles_allowed` includes `deployer` and metadata identifies initializer.
- [ ] TODO section cites happy/negative guidance when available (see `scaffolding-templates.md#utils-template`).

---

## Storage Layout Mapping {#storage-mapping}

**When to use:** Populating `Storage<Context>` struct in contract scaffold.

**Correct Example:**
```
state.public:
  - name: vote_ended
    type: bool
    visibility: mutable
→ Storage entry: vote_ended: PublicMutable<bool, Context>
```

**Wrong Example:**
- Using primitive types (`bool`) directly without Aztec wrappers.

**Rules:**
- `visibility: mutable` → `PublicMutable<Type, Context>`.
- `visibility: read_only` → `PublicImmutable<Type, Context>`.
- `type: Map<Key, Value>` → `Map<ValueType, PublicMutable<ValueType, Context>, Context>` (match existing contract patterns).
- Include inline comments from IR `description` when available.

**Validation:**
- [ ] Every public state entry has matching wrapper type.
- [ ] Map entries include both key and value type conversions.
- [ ] Order of fields matches IR listing for determinism.

---

## Test Tree Generation {#tree-generation}

**When to use:** Building `.tree` files prior to scaffold generation.

**Rules:**
- Create root node `ContractName::function_name` for each IR function.
- Branches:
  - Happy paths (`test_guidance.happy_paths`) → `When ...` / `It should ...` pairs.
  - Negative paths (`test_guidance.negative_paths`) → include `revert` phrasing when applicable.
- Apply ASCII normalization per `btt-tree-rules.md#ascii-only`.

**Validation:**
- [ ] Every IR function with guidance produces a tree section.
- [ ] Branch count equals total guidance statements.
- [ ] Absence of guidance triggers placeholder branch flagged for manual completion.

---

## Test Scaffold Generation {#test-scaffolds}

**When to use:** Converting tree and IR metadata into Noir test files with TODOs.

**Pipeline:**
1. Use tree branches for section headers and test counts (`scaffolding-templates.md#section-header`).
2. Derive test names via `test-naming-conventions.md#tokenization`.
3. Populate TODO guidance from IR text; inject placeholder error strings referencing `error-message-discovery.md` when necessary.

**Validation:**
- [ ] Each test includes branch trace comment.
- [ ] Map imports enabled when IR state effects involve maps.
- [ ] Generated `utils.nr` aligns with constructor signature and account requirements.

---

## Post-Generation Validation {#validation}

**When to use:** Immediately after all scaffolds generated, before reporting to user.

**Critical Checks:**

1. **Import Auto-Fix**
   - Scan all generated test files for `TestEnvironment::` usage
   - Pattern to detect: `TestEnvironment::new()` or similar direct instantiation
   - If found and import missing, add after the `use crate::` line:
     ```noir
     use dep::aztec::test::helpers::test_environment::TestEnvironment;
     ```
   - This fixes the most common compilation error

2. **Compilation Validation**
   - Run: `bun run test` or equivalent
   - Capture output for analysis
   - Expected: Compilation succeeds, tests fail due to TODO/assertions
   - Unexpected: "Could not resolve" errors → auto-fix and retry

3. **Pattern Verification**
   - Check variable naming: `env` (not `mut env`), `contract_address` (not dynamic names)
   - Verify consistent usage across all test files
   - Warn if deviations found (non-blocking)

**Auto-Fix Algorithm:**
```
for each test_file in generated_tests:
    if "TestEnvironment::" in content:
        if "use dep::aztec::test::helpers::test_environment::TestEnvironment" not in content:
            insert import after "use crate::" block
            log "Auto-fixed missing TestEnvironment import in {test_file}"
```

**Validation Pipeline:**
```
Generate Scaffolds
    ↓
Scan for TestEnvironment usage
    ↓
Auto-fix missing imports
    ↓
Run compilation check
    ↓
Report status (✓ success, ⚠️ warnings, ❌ errors)
```

**Error Handling:**
- Import error → Auto-fix → Re-validate → Report
- Syntax error → Report with details → Offer manual fix
- Pattern warning → Report → Continue (non-blocking)

**Validation:**
- [ ] All files compile without syntax errors
- [ ] No "Could not resolve" errors remain
- [ ] Tests fail explicitly (TODO/assert), not from missing imports
- [ ] User informed of any auto-fixes applied
</generation_rules>

<scaffolding_templates>
# Scaffolding Templates

Structural blueprints for generating Aztec Noir test scaffolds. Pair these rules with the concrete templates in `~/.claude/templates/aztec/`.

---

## BTT Comment Header {#btt-comment-header}

**Purpose:** Capture the full branch tree at the top of each test file using ASCII-only characters.

**Template:**
```text
// BTT Tree Specification for {{CONTRACT_NAME}}::{{FUNCTION_NAME}}
// =======================================================
// {{CONTRACT_NAME}}::{{FUNCTION_NAME}}
// {{FUNCTION_SUMMARY}}
//
// {{CONTRACT_NAME}}::{{FUNCTION_NAME}}
// |-- {{BRANCH_1}}
// |   `-- {{OUTCOME_1}}
// `-- {{BRANCH_2}}
//     `-- {{OUTCOME_2}}
```

**Rules:**
- Replace tree drawing characters with ASCII pipes, backticks, and hyphens (no Unicode `├`, `└`, `│`).
- Preserve branch ordering from `.tree` file.
- Use sentence-case descriptions lifted from the tree or IR.

---

## Import Block {#import-block}

**Template:**
```noir
use crate::{{{CONTRACT_NAME}}, test::utils};
{{#if needs_map_import}}
use dep::aztec::protocol_types::storage::map::derive_storage_slot_in_map;
{{/if}}
{{#if uses_test_environment_directly}}
use dep::aztec::test::helpers::test_environment::TestEnvironment;
{{/if}}
```

**Rules:**
- Always import the contract and `test::utils` module together.
- Include map import only when at least one test reads map storage.
- Include TestEnvironment import when test creates it directly (not via utils::setup()).

---

## Test Function (Success) {#test-function-success}

**Template:**
```noir
#[test]
unconstrained fn test_{{CONDITION_TOKEN}}_{{ACTION_TOKEN}}() {
    // Branch: {{CONTRACT_NAME}}::{{FUNCTION_NAME}} -> {{BRANCH_PATH}}
    let (env, contract_address{{#each setup_returns}}, {{this}}{{/each}}) = utils::setup();

    // TODO: {{GUIDANCE_LINE_1}}
    {{#if guidance_line_2}}
    // TODO: {{GUIDANCE_LINE_2}}
    {{/if}}
}
```

**Changes from original**:
- Removed `mut` from `env` (consistency with codebase patterns)
- Standardized to `contract_address` (not dynamic {{contract_address_var}})

---

## Test Function (Revert) {#test-function-revert}

**Template:**
```noir
#[test(should_fail_with = "{{ERROR_MESSAGE}}")]
unconstrained fn test_{{CONDITION_TOKEN}}_{{ACTION_TOKEN}}_reverts() {
    // Branch: {{CONTRACT_NAME}}::{{FUNCTION_NAME}} -> {{BRANCH_PATH}}
    let (env, contract_address{{#each setup_returns}}, {{this}}{{/each}}) = utils::setup();

    // TODO: {{GUIDANCE_LINE_1}}
    // TODO: Update should_fail_with once actual message confirmed
}
```

**Changes from original**:
- Removed `mut` from `env`
- Standardized to `contract_address`
</scaffolding_templates>

<btt_tree_rules>
# BTT Tree Rules

## ASCII-Only Branching {#ascii-only}

**Correct Example:**
```text
|-- When vote is valid
|   `-- It should increment tally
```

**Wrong Example:**
```text
└── When voter has already voted
    └── It should revert
```

**Validation:**
- [ ] Replace Unicode (`├`, `└`, `│`) with ASCII (`|--`, `` `--``).
- [ ] Indentation uses `|   ` for intermediate levels.
- [ ] No non-ASCII characters remain.

---

## Node Types and Ordering

**Rules:**
- Root node: `ContractName::function_name`.
- Condition nodes start with "When" or "Given".
- Outcome nodes start with "It should".
- Order mirrors IR `test_guidance` list order.
</btt_tree_rules>

<templates>
<contract_template>
use dep::aztec::macros::aztec;

#[aztec]
pub contract {{CONTRACT_NAME}} {
    use dep::aztec::{
        {{#each internal_imports}}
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
    {{#if is_initializer}}#[initializer]
    {{/if}}
    fn {{name}}({{params}}){{#if returns}} -> {{returns}}{{/if}} {
        // TODO: Implement {{name}}
        // Description: {{description}}
        {{#if test_guidance}}
        // Test guidance:
        {{#each test_guidance.happy_paths}}
        // - Happy: {{this}}
        {{/each}}
        {{#each test_guidance.negative_paths}}
        // - Negative: {{this}}
        {{/each}}
        {{/if}}
    }
    {{/each}}
}
</contract_template>

<utils_template>
use dep::aztec::{
    protocol_types::address::AztecAddress, test::helpers::test_environment::TestEnvironment,
};

use crate::{{CONTRACT_NAME}};

pub unconstrained fn setup() -> (TestEnvironment, AztecAddress{{#each return_accounts}}, {{this.type}}{{/each}}) {
    let mut env = TestEnvironment::new();

    {{#each setup_accounts}}
    let {{this}} = env.create_light_account();
    {{/each}}

    {{#if initializer_signature}}
    let initializer_call_interface = {{CONTRACT_NAME}}::interface().{{initializer_signature}};
    let {{contract_address_var}} = env
        .deploy("{{CONTRACT_NAME}}")
        .with_public_initializer({{initializer_caller}}, initializer_call_interface);
    {{else}}
    let {{contract_address_var}} = env.deploy("{{CONTRACT_NAME}}");
    {{/if}}

    (env, {{contract_address_var}}{{#each return_accounts}}, {{this.name}}{{/each}})
}
</utils_template>

<test_file_template>
// BTT Tree Specification for {{CONTRACT_NAME}}::{{FUNCTION_NAME}}
// =======================================================
{{#each tree_lines}}
// {{this}}
{{/each}}

use crate::{{{CONTRACT_NAME}}, test::utils};
{{#if needs_map_import}}
use dep::aztec::protocol_types::storage::map::derive_storage_slot_in_map;
{{/if}}

{{#each sections}}
// ============ {{this.title}} ============

{{#each this.tests}}
{{{this}}}

{{/each}}
{{/each}}
</test_file_template>
</templates>

<current_project_state>
{Will be populated when command executes - scan for:
- Does src/main.nr exist?
- What test files exist in src/test/?
- What is the current project structure?}
</current_project_state>
</context>

## Your Task

Generate complete Aztec Noir contract and test scaffolds from the IR specification file at: **$ARGUMENTS**

**Why this matters**: Scaffolds provide TODO-focused structure that separates design (IR) from implementation, enabling systematic development, consistent code generation, and rapid iteration without mixing abstraction layers.

**Expected output**:
- BTT tree file: `src/<ContractName>.tree` with ASCII-normalized branches
- Contract scaffold: `src/main.nr` (only if it doesn't exist) with TODO comments
- Test utils: `src/test/utils.nr` with setup helper based on constructor
- Test scaffolds: `src/test/*_test.nr` files with TODO guidance for each function
- All generated files must compile syntactically (proper imports, types, structure)

## Process

**First, analyze the context by identifying relevant rules**:

1. Read the IR specification file at $ARGUMENTS and parse its structure
2. Check current project state:
   - Does `src/main.nr` exist? (if yes, skip contract scaffold generation)
   - What test files currently exist in `src/test/`?
   - Scan project structure to understand existing organization

3. Quote the applicable rules:
   - Quote IR normalization requirements from generation_rules
   - Quote contract mapping rules for scaffold structure
   - Quote BTT tree rules for ASCII formatting
   - Quote scaffolding templates for file structure

**Then, generate scaffolds systematically**:

1. **Parse and normalize IR**: Read $ARGUMENTS, validate required fields (contract.name, functions[], state), normalize to structured model

2. **Generate BTT tree**:
   - For each function in IR, create root node `ContractName::function_name`
   - Convert test_guidance.happy_paths to "When..." / "It should..." branches
   - Convert test_guidance.negative_paths to revert branches
   - Apply ASCII-only formatting (use `|--` and `` `--``, no Unicode)
   - Write to `src/<ContractName>.tree`

3. **Generate contract scaffold** (only if `src/main.nr` doesn't exist):
   - Use contract_template with proper attributes for each function
   - Map IR storage fields to Aztec wrappers (PublicMutable, Map, etc.)
   - Include TODO comments with test guidance excerpts
   - Ensure proper Aztec imports and structure

4. **Generate test utils**:
   - Use utils_template with contract-specific setup
   - Create accounts based on roles from IR
   - Handle initializer vs plain deploy based on constructor presence
   - Return tuple: (TestEnvironment, contract_address, ...additional_accounts)

5. **Generate test scaffolds**:
   - For each function, create `src/test/<function_name>_test.nr`
   - Include BTT tree comment header at top
   - Group tests by branch sections
   - Use test_function templates for success/revert cases
   - Add TODO comments with guidance from IR
   - Include placeholder error messages for revert tests

6. **Validate output**:
   - Scan all generated test files for `TestEnvironment::` usage
   - For each file with `TestEnvironment::` not via `utils::setup()`, add import:
     ```noir
     use dep::aztec::test::helpers::test_environment::TestEnvironment;
     ```
   - Verify all files use ASCII-only characters (no Unicode in trees/comments)
   - Check that imports are complete and correct
   - Ensure function signatures match IR exactly
   - Confirm TODO comments reference specific guidance

7. **Run compilation check**:
   - Execute: `bun run test` or equivalent test command
   - Expected: Files compile successfully
   - Expected: Tests fail due to TODOs (not import/syntax errors)
   - Report validation status to user

**Use parallel tool execution**: Read all necessary files (IR spec, existing contract, existing tests, rule files) simultaneously for optimal performance.

<examples>
<example index="1">
<scenario>Complete new contract from YAML spec</scenario>

<input_ir>
File: docs/PrivateVoting.aztec-spec.yaml

```yaml
contract:
  name: PrivateVoting
  description: Anonymous voting with public tallies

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
</input_ir>

<current_state>
- src/main.nr: Does NOT exist
- src/test/: Empty directory
- This is a new contract, generate everything
</current_state>

<expected_output>
**File: src/PrivateVoting.tree**
```
// PrivateVoting Contract Test Tree
// Generated from PrivateVoting.aztec-spec.yaml
// Anonymous voting with public tallies

PrivateVoting::constructor
|-- When valid admin address is provided
|   `-- It should initialize admin storage field
`-- When contract is already initialized
    `-- It should revert on re-initialization attempt

PrivateVoting::cast_vote
|-- When vote is valid
|   `-- It should increment candidate tally by 1
`-- When voter already voted
    `-- It should revert with nullifier collision
```

**File: src/main.nr**
```noir
use dep::aztec::macros::aztec;

#[aztec]
pub contract PrivateVoting {
    use dep::aztec::{
        protocol_types::{address::AztecAddress, storage::map::Map},
        state_vars::{PublicImmutable, PublicMutable},
    };

    #[storage]
    struct Storage<Context> {
        admin: PublicImmutable<AztecAddress, Context>,
        vote_ended: PublicMutable<bool, Context>,
        tally_for: Map<Field, PublicMutable<Field, Context>, Context>,
    }

    #[public]
    #[initializer]
    fn constructor(admin_address: AztecAddress) {
        // TODO: Implement constructor
        // Description: Initialize contract with admin
        // Test guidance:
        // - Happy: Valid admin address initializes contract
        // - Negative: Cannot re-initialize after deployment
    }

    #[private]
    fn cast_vote(candidate: Field) {
        // TODO: Implement cast_vote
        // Description: Cast anonymous vote for candidate
        // Test guidance:
        // - Happy: Valid vote increments candidate tally by 1
        // - Negative: Voter who already voted is rejected
    }
}
```

**File: src/test/utils.nr**
```noir
use dep::aztec::{
    protocol_types::address::AztecAddress, test::helpers::test_environment::TestEnvironment,
};

use crate::PrivateVoting;

pub unconstrained fn setup() -> (TestEnvironment, AztecAddress, AztecAddress) {
    let mut env = TestEnvironment::new();

    let admin = env.create_light_account();

    let initializer_call_interface = PrivateVoting::interface().constructor(admin);
    let private_voting_contract_address = env
        .deploy("PrivateVoting")
        .with_public_initializer(admin, initializer_call_interface);

    (env, private_voting_contract_address, admin)
}
```

**File: src/test/constructor_test.nr**
```noir
// BTT Tree Specification for PrivateVoting::constructor
// =======================================================
// PrivateVoting::constructor
// |-- When valid admin address is provided
// |   `-- It should initialize admin storage field
// `-- When contract is already initialized
//     `-- It should revert on re-initialization attempt

use crate::{PrivateVoting, test::utils};

// ============ When valid admin address is provided ============

#[test]
unconstrained fn test_valid_admin_initializes_contract() {
    // Branch: PrivateVoting::constructor -> When valid admin provided -> Should initialize
    let (mut env, private_voting_contract_address, admin) = utils::setup();

    // TODO: Verify admin storage field is set to admin address
    // TODO: Verify contract is properly initialized
}

// ============ When contract is already initialized ============

#[test(should_fail_with = "PLACEHOLDER_UPDATE_AFTER_RUNNING")]
unconstrained fn test_already_initialized_reverts() {
    // Branch: PrivateVoting::constructor -> Already initialized -> Should revert
    let (mut env, private_voting_contract_address, admin) = utils::setup();

    // TODO: Attempt to call constructor again
    // TODO: Update should_fail_with once actual message confirmed
}
```

**File: src/test/cast_vote_test.nr**
```noir
// BTT Tree Specification for PrivateVoting::cast_vote
// =======================================================
// PrivateVoting::cast_vote
// |-- When vote is valid
// |   `-- It should increment candidate tally by 1
// `-- When voter already voted
//     `-- It should revert with nullifier collision

use crate::{PrivateVoting, test::utils};
use dep::aztec::protocol_types::storage::map::derive_storage_slot_in_map;

// ============ When vote is valid ============

#[test]
unconstrained fn test_valid_vote_increments_tally() {
    // Branch: PrivateVoting::cast_vote -> Valid vote -> Increments tally
    let (mut env, private_voting_contract_address, admin) = utils::setup();
    let voter = env.create_light_account();

    // TODO: Cast vote for candidate as voter
    // TODO: Read tally_for[candidate] and verify it incremented by 1
}

// ============ When voter already voted ============

#[test(should_fail_with = "PLACEHOLDER_UPDATE_AFTER_RUNNING")]
unconstrained fn test_voter_already_voted_reverts() {
    // Branch: PrivateVoting::cast_vote -> Already voted -> Should revert
    let (mut env, private_voting_contract_address, admin) = utils::setup();
    let voter = env.create_light_account();

    // TODO: Cast first vote as voter (should succeed)
    // TODO: Attempt second vote as same voter (should fail)
    // TODO: Update should_fail_with once actual message confirmed
}
```

**Summary output to user:**
```
✓ Generated src/PrivateVoting.tree (4 branches across 2 functions)
✓ Generated src/main.nr (contract scaffold with 2 functions, 3 storage fields)
✓ Generated src/test/utils.nr (setup with admin account)
✓ Generated src/test/constructor_test.nr (2 tests)
✓ Generated src/test/cast_vote_test.nr (2 tests)

Total: 4 test files with 4 TODO-focused tests
Next step: Run /v2:implement to fill TODOs with implementations
```
</expected_output>

<reasoning>
This example shows:
- Complete IR parsing with all sections
- BTT tree with ASCII-only formatting
- Contract scaffold with proper Aztec attributes and storage wrappers
- Utils with initializer pattern
- Test scaffolds with branch comments and TODO guidance
- Map import included for tally_for storage access
- Placeholder error messages for revert tests
</reasoning>
</example>

<example index="2">
<scenario>Existing contract, adding tests only</scenario>

<input_ir>
File: docs/PrivateVoting.workbook.md

```markdown
# PrivateVoting Contract Workbook

## Functions

### cast_vote
- Kind: private_function
- Description: Anonymous voting
- Test guidance:
  - Happy: Valid vote increments tally
  - Negative: Double voting rejected
```
</input_ir>

<current_state>
- src/main.nr: EXISTS (already implemented)
- src/test/: Empty
- Only need to generate tests, skip contract scaffold
</current_state>

<expected_output>
**File: src/PrivateVoting.tree**
```
// PrivateVoting Contract Test Tree
// Generated from PrivateVoting.workbook.md

PrivateVoting::cast_vote
|-- When vote is valid
|   `-- It should increment tally
`-- When voter attempts double vote
    `-- It should reject with error
```

**File: src/test/utils.nr**
```noir
// (utils generated based on existing contract constructor)
```

**File: src/test/cast_vote_test.nr**
```noir
// (test scaffold with TODOs as in example 1)
```

**Note**: src/main.nr was NOT modified (already exists)

**Summary:**
```
✓ Generated src/PrivateVoting.tree (2 branches)
✓ Generated src/test/utils.nr
✓ Generated src/test/cast_vote_test.nr (2 tests)
⊘ Skipped src/main.nr (already exists)

Scaffolding complete. Contract unchanged.
```
</expected_output>

<reasoning>
This example demonstrates:
- Detection of existing contract (skip contract generation)
- Still generate tree and tests from IR
- Utils generated by analyzing existing contract constructor
- Workbook markdown format instead of YAML
</reasoning>
</example>

<example index="3">
<scenario>Edge case - IR with no test guidance</scenario>

<input_ir>
```yaml
contract:
  name: SimpleStorage

functions:
  - name: store_value
    kind: public_function
    inputs:
      - name: value
        type: Field
```
</input_ir>

<expected_output>
**File: src/SimpleStorage.tree**
```
// SimpleStorage Contract Test Tree

SimpleStorage::store_value
`-- TODO: Add test guidance to IR specification
```

**File: src/test/store_value_test.nr**
```noir
// BTT Tree Specification for SimpleStorage::store_value
// =======================================================
// SimpleStorage::store_value
// `-- TODO: Add test guidance to IR specification

use crate::{SimpleStorage, test::utils};

#[test]
unconstrained fn test_store_value_needs_guidance() {
    // Branch: SimpleStorage::store_value -> No guidance provided
    let (mut env, simple_storage_contract_address) = utils::setup();

    // TODO: Define test scenarios in IR test_guidance section
    // TODO: Run /v2:scaffold again after updating IR
}
```

**Summary:**
```
⚠ Warning: Function 'store_value' has no test guidance
⚠ Generated placeholder TODO tests - update IR and re-run scaffold
✓ Generated src/SimpleStorage.tree (1 placeholder branch)
✓ Generated src/main.nr
✓ Generated src/test/store_value_test.nr (1 placeholder test)

Recommendation: Add test_guidance to IR for complete scaffolds
```
</expected_output>

<reasoning>
This example shows:
- Graceful handling of missing test guidance
- Placeholder generation to maintain structure
- Clear warnings to user about incomplete IR
- Still generates valid compilable code
</reasoning>
</example>
</examples>

## Success Criteria

After executing this command successfully:

### Generation Complete
- [ ] BTT tree file exists with ASCII-only branches matching IR guidance
- [ ] Contract scaffold (if generated) compiles with proper Aztec syntax
- [ ] Test utils include all necessary accounts from IR roles
- [ ] Test scaffolds include branch trace comments and TODO guidance
- [ ] All imports are complete and correct
- [ ] No Unicode characters in generated files
- [ ] Placeholder error messages marked with PLACEHOLDER prefix

### Validation Passed
- [ ] **Compilation Check**: All generated files compile without syntax errors
- [ ] **Import Validation**: No "Could not resolve" errors
- [ ] **Pattern Consistency**: Variable names follow codebase conventions
- [ ] **Test Behavior**: Tests fail with TODOs (not import/syntax errors)

### User Experience
- [ ] User receives clear summary of what was generated/skipped
- [ ] Validation status reported (compilation success, any auto-fixes applied)
- [ ] Generated files are ready for `/v2:implement` command

## Important Notes

**Smart detection**: Automatically determine what needs generation based on existing files - no mode flags needed.

**ASCII-only enforcement**: All tree branches and comments must use only ASCII characters (`|--`, `` `--``, no `├─└│`).

**TODO-focused**: Scaffolds provide structure and guidance but no implementation logic - that's for `/v2:implement`.

**Compilation ready**: All generated files must have correct imports and syntax to compile immediately.

Now, execute the scaffold generation for: **$ARGUMENTS**