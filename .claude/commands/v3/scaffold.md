---
description: Generate Aztec Noir scaffolds from IR specification
argument-hint: <spec-file> [--interactive]
allowed-tools: Read, Write, Edit, Glob, Grep, Bash
aztec-version: 2.0.2
---

You are implementing the V2 scaffold command for IR-driven Aztec Noir development (v2.0.2 only). Your task is to generate complete contract and test scaffolds from an Intermediate Representation (IR) specification file, producing TODO-focused structure without implementation logic.

**CRITICAL**: This command supports **Aztec v2.0.2 ONLY**. Import patterns, storage types, and attributes are version-specific.

# Reference Documentation

<reference_links>
## Aztec v2.0.2 Working Examples

**ALWAYS consult these before generation**:
- **Private Token Contract**: `/Users/abuusama/nargo/github.com/AztecProtocol/aztec-packages/v2.0.2/noir-projects/noir-contracts/contracts/app/private_token_contract/src/main.nr`
- **Price Feed Contract** (Public State): `/Users/abuusama/nargo/github.com/AztecProtocol/aztec-packages/v2.0.2/noir-projects/noir-contracts/contracts/app/price_feed_contract/src/main.nr`
- **Token Contract** (Comprehensive): `/Users/abuusama/nargo/github.com/AztecProtocol/aztec-packages/v2.0.2/noir-projects/noir-contracts/contracts/app/token_contract/src/main.nr`

## Key Import Patterns (v2.0.2)

```noir
// ✓ CORRECT for v2.0.2:
use dep::aztec::{
    protocol_types::address::AztecAddress,
    state_vars::{Map, PublicMutable, PublicImmutable, PrivateMutable},
};

// ✗ WRONG (v0.87.9 pattern):
use dep::aztec::prelude::{AztecAddress, Map, PublicMutable};
```

## Module Registration Pattern

**Required for test discoverability**:

1. **src/main.nr** (top of file):
```noir
mod test;

use dep::aztec::macros::aztec;
```

2. **src/test/mod.nr**:
```noir
mod utils;
mod constructor_test;
mod function_name_test;
```
</reference_links>

---

# Context: Rules, Templates, and Examples

<context>

<generation_rules>
# Generation Rules (v2.0.2)

## Version Detection & Validation {#version-detection}

**When to use:** FIRST STEP before any generation

**Process:**
1. Read `Nargo.toml` and extract Aztec version tag
2. Verify version is v2.0.2 (this command only supports v2.0.2)
3. If version mismatch → Warn user and offer to continue with v2.0.2 patterns
4. Read one reference contract to extract import patterns
5. Cache patterns for session

**Validation:**
- [ ] Version detected from Nargo.toml
- [ ] v2.0.2 confirmed or user acknowledged override
- [ ] Reference contract read and import patterns extracted

---

## IR Loading & Normalization {#ir-normalization}

**When to use:** Immediately after version detection

**Correct Example:**
- Parse YAML into structured objects (`metadata`, `contract`, `functions`, `state`, `test_guidance`)
- Normalize workbook sections into the same schema

**Validation:**
- [ ] Required fields: `contract.name`, `functions[].name`, `functions[].kind`, `state.public`
- [ ] Optional sections default to empty arrays/maps
- [ ] Ordering preserved from IR

---

## Contract Scaffold Mapping {#contract-mapping}

**When to use:** Generating `src/main.nr` when contract doesn't exist

**Rules:**
- Map `kind` to attribute flags:
  - `public_function` → `#[public]`
  - `private_function` → `#[private]`
  - `internal/public_internal` → `#[internal]` + `#[public]`
  - `unconstrained_function` → `#[utility]` (NOT #[view])
- Constructor → `#[public]` + `#[initializer]`
- **CRITICAL**: Add `mod test;` at the very top of main.nr

**v2.0.2 Import Pattern** (from reference contracts):
```noir
use dep::aztec::{
    keys::getters::get_public_keys, // if needed for nullifiers
    macros::{functions::{initializer, internal, private, public, utility}, storage::storage},
    protocol_types::{address::AztecAddress, hash::poseidon2_hash}, // as needed
    state_vars::{Map, PublicImmutable, PublicMutable},
};
```

**Validation:**
- [ ] `mod test;` exists at top of main.nr
- [ ] Each function has correct attributes for v2.0.2
- [ ] Constructor has `#[initializer]` if applicable
- [ ] TODO comments include test guidance

---

## Storage Layout Mapping {#storage-mapping}

**When to use:** Populating `Storage<Context>` struct

**v2.0.2 Rules:**
- `visibility: mutable` → `PublicMutable<Type, Context>`
- `visibility: read_only` → `PublicImmutable<Type, Context>`
- `type: Map<Key, Value>` → `Map<Key, PublicMutable<Value, Context>, Context>`
- AztecAddress type → `dep::aztec::protocol_types::address::AztecAddress`

**Correct Example (v2.0.2)**:
```noir
admin: PublicMutable<AztecAddress, Context>,
tally: Map<Field, PublicMutable<Field, Context>, Context>,
vote_ended: PublicMutable<bool, Context>,
```

**Validation:**
- [ ] All storage uses v2.0.2 wrapper types
- [ ] Map syntax matches v2.0.2 pattern
- [ ] No `prelude` imports used

---

## Test Module Registration {#test-module-registration}

**When to use:** ALWAYS when generating tests

**CRITICAL** - This was the missing piece that caused test discovery failure.

**Required Files:**

1. **src/main.nr** (top of file, before contract):
```noir
mod test;

use dep::aztec::macros::aztec;

#[aztec]
pub contract ContractName {
    ...
}
```

2. **src/test/mod.nr** (create this file):
```noir
mod utils;
{{#each test_files}}
mod {{this}};
{{/each}}
```

Example for PrivateVoting:
```noir
mod utils;
mod constructor_test;
mod cast_vote_test;
mod add_to_tally_public_test;
mod end_vote_test;
mod get_vote_test;
```

**Validation:**
- [ ] `mod test;` exists in main.nr
- [ ] `src/test/mod.nr` exists
- [ ] All test files registered in mod.nr
- [ ] Test file names match mod declarations (no .nr extension)

---

## Test Tree Generation {#tree-generation}

**When to use:** Building `.tree` files

**Rules:**
- Create root node `ContractName::function_name`
- Branches: Happy paths → `When ...` / `It should ...`
- Negative paths → include `revert` phrasing
- **ASCII-only**: Use `|--` and `` `--``, never Unicode `├`, `└`, `│`

**Validation:**
- [ ] ASCII-only characters
- [ ] Every function with guidance has tree section
- [ ] Branch count matches guidance statements

---

## Test Scaffold Generation {#test-scaffolds}

**When to use:** Converting tree and IR into test files

**v2.0.2 Test Pattern:**
```noir
use crate::{ContractName, test::utils};
{{#if needs_map_import}}
use dep::aztec::protocol_types::storage::map::derive_storage_slot_in_map;
{{/if}}

#[test]
unconstrained fn test_condition_action() {
    // Branch: Contract::function -> condition -> outcome
    let (env, contract_address, account1) = utils::setup();

    // TODO: Guidance from IR
}
```

**Note**: Use `env` (not `mut env`), `contract_address` (standardized name)

**Validation:**
- [ ] Branch trace comments included
- [ ] Map imports when needed
- [ ] Utils import correct
- [ ] Standardized variable naming

---

## Post-Generation Validation {#validation}

**When to use:** After all files generated, before reporting

**Critical Checks:**

1. **Module Registration Check** (NEW - CRITICAL)
   - Verify `mod test;` in src/main.nr
   - Verify `src/test/mod.nr` exists
   - Verify all test files registered

2. **Test Discovery Check** (NEW - CRITICAL)
   - Run: `bun run test`
   - Parse output for "Running N test functions"
   - Expected: N > 0 (not "Running 0 test functions")
   - If N = 0 → Check module registration → Report error

3. **Import Auto-Fix**
   - Scan for `TestEnvironment::` usage
   - Add import if missing

4. **Compilation Check**
   - Run: `bun run test`
   - Expected: Compiles successfully
   - Expected: Tests fail with TODOs (not import errors)

**Validation Pipeline:**
```
Generate Files
    ↓
Check Module Registration
    ↓
Run Test Discovery (bun run test)
    ↓
Verify N > 0 tests detected
    ↓
Check Compilation
    ↓
Report Status
```

**Error Handling:**
- Module registration missing → Create mod.nr and add mod test; → Retry
- Test discovery N = 0 → Report specific missing files
- Import errors → Auto-fix → Retry
- Compilation errors → Report with details

**Validation:**
- [ ] Module files exist and correct
- [ ] Tests discovered: N > 0
- [ ] Compilation succeeds
- [ ] Tests fail correctly (TODOs, not imports)

</generation_rules>

---

<templates>
## Aztec v2.0.2 Templates

**Version**: Aztec v2.0.2
**Source**: Extracted from `/Users/abuusama/nargo/github.com/AztecProtocol/aztec-packages/v2.0.2/noir-projects/noir-contracts/contracts/app/`

### Contract Scaffold Template {#contract-template}

```noir
// Aztec v2.0.2 Contract Template
mod test;

use dep::aztec::macros::aztec;

#[aztec]
pub contract {{CONTRACT_NAME}} {
    use dep::aztec::{
        {{#if needs_nullifiers}}
        keys::getters::get_public_keys,
        protocol_types::hash::poseidon2_hash,
        {{/if}}
        macros::{functions::{initializer, internal, private, public, utility}, storage::storage},
        protocol_types::address::AztecAddress,
        state_vars::{Map, PublicImmutable, PublicMutable},
    };

    #[storage]
    struct Storage<Context> {
        {{#each storage_fields}}
        {{name}}: {{type}},
        {{/each}}
    }

    {{#each functions}}
    {{#each attributes}}
    #[{{this}}]
    {{/each}}
    fn {{name}}({{params}}){{#if returns}} -> {{returns}}{{/if}} {
        // TODO: Implement {{name}}
        // {{description}}
        {{#if test_guidance}}
        // Test guidance:
        {{#each test_guidance.happy_paths}}
        // - Happy: {{this}}
        {{/each}}
        {{#each test_guidance.negative_paths}}
        // - Negative: {{this}}
        {{/each}}
        {{/if}}
        {{#if returns}}
        {{default_return}}
        {{/if}}
    }
    {{/each}}
}
```

---

### Test Utils Template {#utils-template}

```noir
// Aztec v2.0.2 Test Utils Template
use dep::aztec::{
    protocol_types::address::AztecAddress,
    test::helpers::test_environment::TestEnvironment,
};

use crate::{{CONTRACT_NAME}};

pub unconstrained fn setup() -> (TestEnvironment, AztecAddress{{#each accounts}}, AztecAddress{{/each}}) {
    let mut env = TestEnvironment::new();

    {{#each accounts}}
    let {{this}} = env.create_light_account();
    {{/each}}

    {{#if has_initializer}}
    let initializer_call_interface = {{CONTRACT_NAME}}::interface().{{initializer_call}};
    let contract_address = env
        .deploy("{{CONTRACT_NAME}}")
        .with_public_initializer({{initializer_caller}}, initializer_call_interface);
    {{else}}
    let contract_address = env.deploy("{{CONTRACT_NAME}}");
    {{/if}}

    (env, contract_address{{#each accounts}}, {{this}}{{/each}})
}
```

---

### Test Module Registration Template {#mod-template}

**File**: `src/test/mod.nr`

```noir
// Aztec v2.0.2 Test Module Registration
mod utils;
{{#each test_files}}
mod {{this}};
{{/each}}
```

---

### Test File Template {#test-file-template}

```noir
// Aztec v2.0.2 Test File Template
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
#[test{{#if should_fail}}(should_fail_with = "{{error_msg}}"){{/if}}]
unconstrained fn {{this.name}}() {
    // Branch: {{this.branch_path}}
    let (env, contract_address{{#each accounts}}, {{this}}{{/each}}) = utils::setup();

    {{#each this.todos}}
    // TODO: {{this}}
    {{/each}}
}

{{/each}}
{{/each}}
```

</templates>

---

<examples>

<example index="1">
<scenario>Complete new contract with v2.0.2 patterns</scenario>

<input>
File: src/PrivateVoting.aztec-spec.yaml
Version check: Nargo.toml shows v2.0.2
</input>

<process>
1. Version Detection:
   - Read Nargo.toml → v2.0.2 confirmed ✓
   - Read reference: /aztec-packages/v2.0.2/.../token_contract/src/main.nr
   - Extract imports: state_vars::{Map, PublicMutable}, protocol_types::address::AztecAddress

2. Generate main.nr with `mod test;` at top
3. Generate test files
4. **Generate test/mod.nr** (CRITICAL - was missing before)
5. Validate:
   - Run `bun run test`
   - Check for "Running 18 test functions" (not 0)
</process>

<output>
✓ Generated src/main.nr (with mod test; at top)
✓ Generated src/test/mod.nr (registers all test modules)
✓ Generated src/test/utils.nr
✓ Generated src/test/*.nr (5 test files)
✓ Test Discovery: 18 tests detected
✓ Compilation: Success
</output>
</example>

<example index="2">
<scenario>Version mismatch handling</scenario>

<input>
Nargo.toml shows v0.87.9 (not supported)
</input>

<process>
1. Version Detection:
   - Detected v0.87.9 ⚠️
   - Warn: "This command supports v2.0.2 only. Detected v0.87.9."
   - Offer: "Continue with v2.0.2 patterns? (may require dependency update)"
   - User confirms or cancels
</process>
</example>

<example index="3">
<scenario>Test discovery failure (module registration missing)</scenario>

<input>
Generated files but forgot test/mod.nr
</input>

<validation_catches>
1. Run `bun run test`
2. Output: "Running 0 test functions"
3. Check: src/test/mod.nr → MISSING
4. Auto-fix: Create test/mod.nr with registrations
5. Check: mod test; in main.nr → MISSING
6. Report: "Module registration incomplete. Created test/mod.nr. Please add 'mod test;' to top of src/main.nr"
</validation_catches>
</example>

</examples>

</context>

---

# Your Task

Generate complete Aztec Noir v2.0.2 contract and test scaffolds from the IR specification file at: **$1**

**Interactive Mode**: If `--interactive` flag provided, pause for user confirmation at each reflection step.

---

# Execution Process with Reflection Steps

## Step 0: Version Detection & Validation

**Action**:
1. Read `Nargo.toml` and extract Aztec version
2. Verify v2.0.2 (required for this command)
3. Read one reference contract from v2.0.2 examples
4. Extract and validate import patterns

**Reflection**:
- ✓ Version confirmed as v2.0.2?
- ✓ Reference contract read successfully?
- ✓ Import patterns extracted?

**Interactive Mode**: _"Version detected: v2.0.2. Reference contract: token_contract. Continue? [Y/n]"_

---

## Step 1: IR Parsing & Analysis

**Action**:
1. Read IR specification file ($1)
2. Parse YAML/Markdown structure
3. Validate required fields (contract.name, functions, state)
4. Identify roles, accounts needed for testing

**Reflection**:
- ✓ IR parsed successfully?
- ✓ Contract name: {{name}}?
- ✓ Function count: {{count}}?
- ✓ Test guidance present for all functions?

**Interactive Mode**: _"Parsed {{contract_name}} with {{function_count}} functions. Generate scaffolds? [Y/n]"_

---

## Step 2: Check Existing Files

**Action**:
1. Check if `src/main.nr` exists
2. Check if `src/test/` directory exists
3. List existing test files
4. Determine what needs generation

**Reflection**:
- ✓ Main contract exists? {{yes/no}}
- ✓ Test directory exists? {{yes/no}}
- ✓ Plan: {{generate_contract, generate_tests, update_tests}}

**Interactive Mode**: _"Plan: {{plan}}. Proceed? [Y/n]"_

---

## Step 3: Generate Contract Scaffold (if needed)

**Action**:
1. Generate `src/main.nr` with:
   - `mod test;` at the top (CRITICAL)
   - v2.0.2 imports from reference
   - Storage struct with correct wrappers
   - Function signatures with TODOs

**Reflection**:
- ✓ `mod test;` added at top?
- ✓ Imports match v2.0.2 pattern?
- ✓ Storage types use PublicMutable/PublicImmutable?
- ✓ All functions have correct attributes?

**Interactive Mode**: _"Generated main.nr with {{function_count}} functions. Review before continuing? [Y/n]"_

---

## Step 4: Generate Test Infrastructure

**Action**:
1. Create `src/test/mod.nr` (CRITICAL - registers all tests)
2. Generate `src/test/utils.nr` with setup function
3. Generate BTT tree file

**Reflection**:
- ✓ test/mod.nr created and populated?
- ✓ utils.nr has correct setup signature?
- ✓ Tree file has ASCII-only formatting?

**Interactive Mode**: _"Generated test infrastructure. Test registration complete? [Y/n]"_

---

## Step 5: Generate Test Files

**Action**:
1. For each function in IR:
   - Generate `src/test/{{function_name}}_test.nr`
   - Include BTT tree header
   - Create test functions with TODO guidance
   - Add branch trace comments

**Reflection**:
- ✓ Test file count matches function count?
- ✓ All tests registered in mod.nr?
- ✓ TODOs include specific guidance from IR?

**Interactive Mode**: _"Generated {{test_count}} test files with {{total_test_functions}} tests. Continue to validation? [Y/n]"_

---

## Step 6: Validation & Test Discovery

**Action**:
1. **Module Registration Check**:
   - Verify `mod test;` in src/main.nr
   - Verify `src/test/mod.nr` exists and is complete

2. **Test Discovery Check**:
   - Run: `bun run test`
   - Parse output: "Running N test functions"
   - Verify N > 0

3. **Compilation Check**:
   - Verify compilation succeeds
   - Verify tests fail with TODOs (not import errors)

**Reflection**:
- ✓ Module registration complete?
- ✓ Tests discovered: {{N}} > 0?
- ✓ Compilation successful?
- ✓ Tests fail correctly (TODOs, not syntax)?

**Interactive Mode**: _"Validation results: {{N}} tests discovered, compilation {{status}}. Accept? [Y/n]"_

---

## Step 7: Report & Summary

**Action**:
1. Summarize what was generated
2. Report validation results
3. List any warnings or issues
4. Suggest next steps

**Output Format**:
```
✓ Generated src/main.nr (with mod test; declaration)
✓ Generated src/test/mod.nr (registers {{test_file_count}} modules)
✓ Generated src/test/utils.nr
✓ Generated {{test_file_count}} test files:
  - constructor_test.nr ({{n}} tests)
  - function_name_test.nr ({{n}} tests)

Validation Results:
✓ Test Discovery: {{N}} tests detected
✓ Compilation: Success
✓ Tests fail correctly: TODO assertions

Next Steps:
1. Review generated scaffolds
2. Run: bun run test (should show {{N}} failing tests)
3. Run: /v2:implement to fill TODOs with implementations
```

**Interactive Mode**: _"Scaffolding complete. Run /v2:implement next? [Y/n]"_

---

# Success Criteria

### Generation Complete
- [ ] BTT tree file with ASCII-only branches
- [ ] Contract scaffold with v2.0.2 patterns (if generated)
- [ ] **`mod test;` in src/main.nr** (CRITICAL)
- [ ] **`src/test/mod.nr` exists and registers all tests** (CRITICAL)
- [ ] Test utils with correct setup
- [ ] Test files with TODO guidance

### Validation Passed
- [ ] **Test Discovery: N > 0** (CRITICAL - was failing before)
- [ ] Compilation: Success
- [ ] Module registration: Complete
- [ ] Tests fail with TODOs (not import/syntax errors)

### User Experience
- [ ] Clear summary with counts
- [ ] Validation status reported
- [ ] Next steps suggested
- [ ] Interactive prompts if --interactive flag

---

# Important Notes

**Version-Specific**: This command supports Aztec v2.0.2 ONLY. Import patterns are NOT compatible with other versions.

**Test Discovery**: The module registration (mod.nr + mod test;) is CRITICAL. Without it, tests will not be discovered (shows "Running 0 tests").

**Reflection Steps**: At each major step, verify expectations before proceeding. In interactive mode, pause for user confirmation.

**Reference First**: Always read a v2.0.2 reference contract before generating imports to ensure patterns are current.

---

Now, execute the scaffold generation for: **$1**