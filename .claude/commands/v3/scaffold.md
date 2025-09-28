---
description: Generate Aztec Noir scaffolds from IR specification
argument-hint: <spec-file> [--interactive]
allowed-tools: Read, Write, Edit, Glob, Grep, Bash
---

ULTRATHINK Mode

You are implementing the V3 scaffold command for IR-driven Aztec Noir development. Your task is to generate complete contract and test scaffolds from an IR specification file, producing TODO-focused structure ready for implementation.

# Reference Documentation (Context at Top)

<yaml_specification>
**Canonical IR Schema**: The IR specification file you consume follows the v0.1 schema defined in:
`~/.claude/memory/YAML_SPEC.md`

**Key Reference**: Use this to validate IR structure, understand field semantics, and reference attribute mappings (e.g., `kind: private_function` → `#[private]`).

**When to use**:
- Validate IR before scaffolding
- Map IR fields to Noir constructs
- Reference examples for complex patterns (notes, flows, maps)
</yaml_specification>

<aztec_version_patterns>
**Version-Specific Import Patterns**: Aztec Noir APIs vary by version. Always detect project version first.

**Version Detection**:
1. Read `Nargo.toml` → Extract Aztec dependency version
2. If version mismatch detected → Warn user
3. Read reference contract from corresponding version directory
4. Extract import patterns from reference

**Common Versions**:
- **v0.87.9**: Uses `dep::aztec::prelude::*` imports
- **v2.0.2**: Uses explicit paths like `dep::aztec::protocol_types::address::AztecAddress`

**Critical**: Import patterns must match project version exactly or compilation fails.
</aztec_version_patterns>

<generation_rules>
**Core Scaffolding Principles**:

1. **TODO-Focused Output**: Generate function signatures with TODO comments containing test guidance from IR. No implementation logic (that's for `/v3:implement`).

2. **Module Registration** (CRITICAL for test discovery):
   - Add `mod test;` at top of `src/main.nr`
   - Create `src/test/mod.nr` with all test module registrations
   - Without this, tests won't be discovered (`Running 0 test functions`)

3. **IR-to-Noir Mapping**:
   - `kind: private_function` → `#[private]`
   - `kind: public_function` → `#[public]`
   - `kind: utility` → `#[utility]` (unconstrained)
   - `visibility: internal` → `#[internal]`
   - Constructor → `#[public]` + `#[initializer]`

4. **Storage Layout**:
   - `state.public[].type` → Map to Aztec storage wrappers (PublicMutable, PublicImmutable, Map)
   - Use version-specific syntax from reference contract

5. **Test Scaffolding**:
   - Generate test file per function
   - Include branch trace comments from IR test_guidance
   - Setup function in utils.nr with TestEnvironment
   - One test function per happy/negative path

**Validation Pipeline**:
```
Generate Files
    ↓
Check Module Registration
    ↓
Run Test Discovery (npm test or bun run test)
    ↓
Verify N > 0 tests detected
    ↓
Report Status
```
</generation_rules>

<templates>
**Contract Template**:
```noir
mod test;

use dep::aztec::macros::aztec;

#[aztec]
pub contract {{CONTRACT_NAME}} {
    use dep::aztec::{
        {{version_specific_imports}}
    };

    #[storage]
    struct Storage<Context> {
        {{storage_fields}}
    }

    {{#each functions}}
    {{attributes}}
    fn {{name}}({{params}}){{returns}} {
        // TODO: Implement {{name}}
        // {{test_guidance}}
    }
    {{/each}}
}
```

**Test Utils Template**:
```noir
use dep::aztec::test::helpers::test_environment::TestEnvironment;
use crate::{{CONTRACT_NAME}};

pub unconstrained fn setup() -> (TestEnvironment, AztecAddress{{accounts}}) {
    let mut env = TestEnvironment::new();
    {{create_accounts}}
    {{deploy_contract}}
    (env, contract_address{{account_returns}})
}
```

**Test File Template**:
```noir
use crate::{{{CONTRACT_NAME}}, test::utils};

{{#each tests}}
#[test{{#if should_fail}}(should_fail_with = "{{error}}"){{/if}}]
unconstrained fn {{name}}() {
    // Branch: {{branch_path}}
    let (env, contract_address{{accounts}}) = utils::setup();

    {{#each todos}}
    // TODO: {{this}}
    {{/each}}
}
{{/each}}
```

**Test Module Registration** (src/test/mod.nr):
```noir
mod utils;
{{#each test_files}}
mod {{this}};
{{/each}}
```
</templates>

---

# Your Task

Generate complete Aztec Noir contract and test scaffolds from the IR specification at: **$1**

**Output**:
- `src/main.nr` (contract scaffold with TODOs)
- `src/test/mod.nr` (module registration)
- `src/test/utils.nr` (setup helper)
- `src/test/*_test.nr` (test files with TODOs)
- BTT tree file (optional, for documentation)

**Interactive Mode**: If `--interactive` flag provided, pause for user confirmation at reflection steps.

---

# Execution Process

## Step 0: Version Detection & Context Loading

**Actions**:
1. Read `~/.claude/memory/YAML_SPEC.md` (schema reference)
2. Read `Nargo.toml` to detect Aztec version
3. Identify reference contract path for detected version
4. Read reference contract to extract import patterns
5. Cache patterns for session

**Reflection**:
- ✓ YAML spec loaded?
- ✓ Project version detected?
- ✓ Reference contract read?
- ✓ Import patterns extracted?

**Interactive**: _"Detected Aztec v{{version}}. Using reference: {{contract_path}}. Continue? [Y/n]"_

---

## Step 1: IR Parsing & Validation

**Actions**:
1. Read IR specification file ($1)
2. Parse YAML structure
3. Validate against YAML_SPEC.md schema:
   - Required: `version`, `contract.name`, `contract.type`, `functions`
   - Optional: `roles`, `state`, `flows`, `test_guidance`
4. Quote relevant schema sections for contract complexity
5. Extract scaffolding data:
   - Contract metadata
   - Storage fields (public/private)
   - Functions (name, kind, inputs, outputs, test_guidance)
   - Roles (for test account creation)

**Reflection**:
- ✓ IR parsed successfully?
- ✓ Contract name: {{name}}?
- ✓ Function count: {{count}}?
- ✓ Storage fields: {{public_count}} public, {{private_count}} private?
- ✓ Test guidance present?

**Interactive**: _"Parsed {{contract_name}} with {{function_count}} functions, {{storage_count}} storage fields. Generate scaffolds? [Y/n]"_

---

## Step 2: Check Existing Files

**Actions**:
1. Check if `src/main.nr` exists
2. Check if `src/test/` directory exists
3. List existing test files
4. Determine generation plan:
   - Generate contract if missing
   - Generate test infrastructure if missing
   - Generate test files for functions without tests

**Reflection**:
- ✓ Contract exists? {{yes/no}}
- ✓ Test directory exists? {{yes/no}}
- ✓ Plan: {{generate_contract, generate_tests, skip_existing}}

**Interactive**: _"Plan: {{plan}}. Proceed? [Y/n]"_

---

## Step 3: Generate Contract Scaffold (if needed)

**Actions**:
1. Generate `src/main.nr`:
   - **Add `mod test;` at very top** (CRITICAL)
   - Use version-specific imports from reference
   - Generate Storage struct with correct wrappers
   - Generate function signatures with attributes
   - Add TODO comments with test guidance from IR

2. Map IR to Noir:
   - `functions[].kind` → Noir attribute
   - `state.public[].type` → Storage wrapper type
   - `functions[].inputs` → Parameter list
   - `functions[].test_guidance` → TODO comments

**Example Mapping**:
```yaml
# IR:
functions:
  - name: cast_vote
    kind: private_function
    inputs:
      - name: candidate
        type: Field

# Generated Noir:
#[private]
fn cast_vote(candidate: Field) {
    // TODO: Implement cast_vote
    // Test guidance:
    // - Happy: Valid vote increments tally
    // - Negative: Double vote fails
}
```

**Reflection**:
- ✓ `mod test;` at top?
- ✓ Imports match version?
- ✓ Storage types correct?
- ✓ All functions have attributes?
- ✓ TODO comments include guidance?

**Interactive**: _"Generated contract with {{function_count}} functions. Review before continuing? [Y/n]"_

---

## Step 4: Generate Test Infrastructure

**Actions**:
1. **Create `src/test/mod.nr`** (CRITICAL):
   ```noir
   mod utils;
   mod constructor_test;
   mod function_name_test;
   // ... one per function
   ```

2. Generate `src/test/utils.nr`:
   - Import TestEnvironment
   - Create setup() function
   - Create accounts based on roles from IR
   - Deploy contract with constructor args
   - Return tuple: (env, contract_address, accounts...)

**Example**:
```noir
pub unconstrained fn setup() -> (TestEnvironment, AztecAddress, AztecAddress) {
    let mut env = TestEnvironment::new();
    let admin = env.create_light_account();

    let initializer_call = PrivateVoting::interface().constructor(admin);
    let contract_address = env
        .deploy("PrivateVoting")
        .with_public_initializer(admin, initializer_call);

    (env, contract_address, admin)
}
```

**Reflection**:
- ✓ `test/mod.nr` created?
- ✓ All functions registered in mod.nr?
- ✓ utils.nr has correct setup signature?
- ✓ Accounts match roles?

**Interactive**: _"Generated test infrastructure. Module registration complete? [Y/n]"_

---

## Step 5: Generate Test Files

**Actions**:
1. For each function in IR:
   - Create `src/test/{{function_name}}_test.nr`
   - Generate test functions based on test_guidance:
     - One test per happy_paths entry
     - One test per negative_paths entry
   - Include branch trace comments
   - Add TODO comments with specific guidance

**Example from IR**:
```yaml
# IR test_guidance:
test_guidance:
  happy_paths:
    - "Valid vote increments tally"
  negative_paths:
    - "Double vote fails"

# Generated test:
#[test]
unconstrained fn test_valid_vote_increments_tally() {
    // Branch: PrivateVoting::cast_vote -> Valid vote -> Increments tally
    let (env, contract_address, admin) = utils::setup();

    // TODO: Cast vote as voter
    // TODO: Read tally and verify increment
}

#[test(should_fail_with = "PLACEHOLDER")]
unconstrained fn test_double_vote_fails() {
    // Branch: PrivateVoting::cast_vote -> Double vote -> Fails
    let (env, contract_address, admin) = utils::setup();

    // TODO: Cast first vote (should succeed)
    // TODO: Cast second vote from same address (should fail)
    // TODO: Update should_fail_with after running test
}
```

**Reflection**:
- ✓ Test file count matches function count?
- ✓ All tests registered in mod.nr?
- ✓ TODOs include specific guidance?
- ✓ Branch comments included?

**Interactive**: _"Generated {{test_count}} test files with {{total_tests}} test functions. Continue to validation? [Y/n]"_

---

## Step 6: Validation & Test Discovery

**Actions**:
1. **Module Registration Check**:
   - Verify `mod test;` in src/main.nr (line 1)
   - Verify `src/test/mod.nr` exists
   - Verify all test files registered in mod.nr

2. **Test Discovery Check**:
   - Run: `npm test` or `bun run test`
   - Parse output for "Running N test functions"
   - Expected: N > 0 (not "Running 0 test functions")
   - If N = 0 → Module registration issue → Report

3. **Compilation Check**:
   - Verify compilation succeeds
   - Tests should fail with TODOs (not import/syntax errors)

**Reflection**:
- ✓ Module registration complete?
- ✓ Tests discovered: {{N}} > 0?
- ✓ Compilation successful?
- ✓ Tests fail correctly (TODOs, not syntax)?

**Interactive**: _"Validation: {{N}} tests discovered, compilation {{status}}. Accept? [Y/n]"_

---

## Step 7: Report & Summary

**Actions**:
1. Summarize generated files
2. Report validation results
3. List any warnings
4. Suggest next steps

**Output Format**:
```
✓ Scaffolding Complete

Generated:
- src/main.nr (with mod test; declaration)
- src/test/mod.nr (registers {{test_file_count}} modules)
- src/test/utils.nr
- {{test_file_count}} test files:
  - constructor_test.nr ({{n}} tests)
  - cast_vote_test.nr ({{n}} tests)
  - end_vote_test.nr ({{n}} tests)

Validation:
✓ Module Registration: Complete
✓ Test Discovery: {{N}} tests detected
✓ Compilation: Success
✓ Tests fail correctly: TODO assertions

Next Steps:
1. Review generated scaffolds
2. Run: npm test (should show {{N}} failing tests with TODOs)
3. Run: /v3:implement to fill TODOs with implementations
```

**Interactive**: _"Scaffolding complete. Run /v3:implement next? [Y/n]"_

---

# Examples

<examples>

<example index="1">
<scenario>Complete scaffolding with validation</scenario>

<input>
File: .claude/blueprints/PrivateVoting/PrivateVoting.aztec-spec.yaml
Version: Detected v0.87.9 from Nargo.toml
</input>

<process>
**Step 0**: Version Detection
- Detected v0.87.9 ✓
- Read reference: aztec-packages/v0.87.9/.../token_contract/main.nr ✓
- Extracted imports: `use dep::aztec::prelude::*;` ✓

**Step 1**: IR Parsing
- Contract: PrivateVoting ✓
- Functions: 3 (constructor, cast_vote, end_vote) ✓
- Storage: 3 public fields ✓
- Test guidance: Present for all functions ✓

**Step 2**: File Check
- src/main.nr: Does not exist → Generate ✓
- src/test/: Does not exist → Generate ✓

**Step 3**: Generate Contract
- Created src/main.nr with `mod test;` at top ✓
- Generated Storage struct with PublicMutable/PublicImmutable ✓
- Generated 3 function signatures with TODOs ✓

**Step 4**: Generate Test Infrastructure
- Created src/test/mod.nr with registrations ✓
- Generated utils.nr with setup() ✓

**Step 5**: Generate Test Files
- constructor_test.nr (2 tests) ✓
- cast_vote_test.nr (3 tests) ✓
- end_vote_test.nr (2 tests) ✓

**Step 6**: Validation
- Module registration: Complete ✓
- Test discovery: Running 7 test functions ✓
- Compilation: Success ✓
- Tests fail correctly: All show TODO assertions ✓
</process>

<output>
✓ Scaffolding Complete

Generated:
- src/main.nr (with mod test;)
- src/test/mod.nr (registers 3 test modules)
- src/test/utils.nr
- 3 test files with 7 total tests

Validation:
✓ Test Discovery: 7 tests
✓ Compilation: Success

Next: /v3:implement
</output>

<reasoning>
**Full pipeline executed**:
- Version detection prevented import mismatches
- Module registration ensured test discovery
- Validation caught issues before user tries to run tests
- Clear next step provided
</reasoning>
</example>

<example index="2">
<scenario>Test discovery failure caught and fixed</scenario>

<initial_generation>
Generated files but forgot to create test/mod.nr
</initial_generation>

<validation_step>
**Step 6**: Validation

1. Module Registration Check:
   - `mod test;` in main.nr: ✓
   - `src/test/mod.nr` exists: ✗ MISSING

2. Auto-fix:
   - Create test/mod.nr with registrations
   - Re-run validation

3. Test Discovery:
   - Run: npm test
   - Output: "Running 7 test functions" ✓
   - Fixed!
</validation_step>

<output>
⚠️ Module registration was incomplete (auto-fixed)

✓ Created src/test/mod.nr
✓ Registered 3 test modules
✓ Test discovery now working: 7 tests detected
</output>

<reasoning>
**Validation caught common issue**:
- Missing test/mod.nr causes "Running 0 tests"
- Auto-fix creates file
- Validation re-runs and passes
- User doesn't see broken state
</reasoning>
</example>

<example index="3">
<scenario>Interactive mode with user confirmation</scenario>

<user_command>/v3:scaffold spec.yaml --interactive</user_command>

<step0>
AI: "Detected Aztec v0.87.9 from Nargo.toml.

Using reference: aztec-packages/v0.87.9/.../token_contract/main.nr

Import pattern: use dep::aztec::prelude::*;

Continue? [Y/n]"

User: "Y"
</step0>

<step1>
AI: "Parsed PrivateVoting contract:
- 3 functions (constructor, cast_vote, end_vote)
- 3 storage fields (admin, vote_ended, tally)
- Test guidance present for all functions

Generate scaffolds? [Y/n]"

User: "Y"
</step1>

<step2>
AI: "Plan:
- Generate src/main.nr (does not exist)
- Generate src/test/ infrastructure (does not exist)
- Generate 3 test files

Proceed? [Y/n]"

User: "Y"
</step2>

<step3>
AI: "Generated contract with 3 functions, all with TODO comments and test guidance.

Review before continuing? [Y/n]"

User: "Y"

[User reviews src/main.nr]

User: "Looks good, continue"
</step3>

<step4>
AI: "Generated test infrastructure:
- test/mod.nr (registers 3 modules)
- test/utils.nr (setup with admin account)

Module registration complete? [Y/n]"

User: "Y"
</step4>

<step5>
AI: "Generated 3 test files with 7 total tests.

Continue to validation? [Y/n]"

User: "Y"
</step5>

<step6>
AI: "Validation results:
- Test Discovery: 7 tests
- Compilation: Success
- Tests fail correctly: TODO assertions

Accept? [Y/n]"

User: "Y"
</step6>

<step7>
AI: "✓ Scaffolding complete

Next: /v3:implement to fill TODOs

Run /v3:implement? [Y/n]"
</step7>

<reasoning>
**Interactive mode**:
- Paused at each reflection step
- User confirmed before proceeding
- User reviewed contract after generation
- Clear approval gates maintained
</reasoning>
</example>

</examples>

---

# Success Criteria

After completing scaffolding:

- [ ] Contract scaffold with version-correct imports
- [ ] **`mod test;` at top of src/main.nr** (CRITICAL)
- [ ] **`src/test/mod.nr` exists and registers all tests** (CRITICAL)
- [ ] Test utils with setup function
- [ ] Test files with TODO guidance from IR
- [ ] **Test Discovery: N > 0** (CRITICAL - no "Running 0 tests")
- [ ] Compilation: Success
- [ ] Tests fail correctly (TODOs, not syntax errors)
- [ ] Clear next step: `/v3:implement`

---

# Important Notes

**Version-Specific**: Import patterns must match Aztec version exactly. Always detect version first and use reference contract.

**Module Registration is CRITICAL**: Without `mod test;` + `test/mod.nr`, tests will not be discovered. This is the #1 cause of "Running 0 tests" errors.

**TODO-Focused**: Generate signatures only, no implementation. Implementation happens in `/v3:implement`.

**Validation Before Exit**: Always run test discovery validation to catch module registration issues.

**Quote from YAML Spec**: Reference `~/.claude/memory/YAML_SPEC.md` for IR structure, don't embed schema inline.

Now, execute scaffold generation for: **$1**