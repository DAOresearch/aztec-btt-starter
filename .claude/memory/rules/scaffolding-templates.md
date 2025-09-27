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

**Validation:**
- [ ] Only ASCII characters appear.
- [ ] Root contract/function pair matches file focus.
- [ ] Every branch in the `.tree` file is represented.

---

## Import Block {#import-block}

**Purpose:** Bring required modules into scope for scaffolds.

**Template:**
```noir
use crate::{{{CONTRACT_NAME}}, test::utils};
{{#if needs_map_import}}
use dep::aztec::protocol_types::storage::map::derive_storage_slot_in_map;
{{/if}}
```

**Rules:**
- Always import the contract and `test::utils` module together.
- Include map import only when at least one test reads map storage.

**Validation:**
- [ ] Contract alias uses PascalCase straight from IR/tree root.
- [ ] Conditional imports based on per-file requirements.

---

## Section Header {#section-header}

**Purpose:** Group tests by tree branch context.

**Template:**
```text
// ============ {{BRANCH_DESCRIPTION}} ============
```

**Rules:**
- Text mirrors the "When/Given" node.
- Surround headers with blank lines for readability.

---

## Test Function (Success) {#test-function-success}

**Purpose:** Scaffold a happy-path test with TODO guidance and branch trace.

**Template:**
```noir
#[test]
unconstrained fn test_{{CONDITION_TOKEN}}_{{ACTION_TOKEN}}() {
    // Branch: {{CONTRACT_NAME}}::{{FUNCTION_NAME}} -> {{BRANCH_PATH}}
    let (mut env, {{contract_address_var}}{{#each setup_returns}}, {{this}}{{/each}}) = utils::setup();

    // TODO: {{GUIDANCE_LINE_1}}
    {{#if guidance_line_2}}
    // TODO: {{GUIDANCE_LINE_2}}
    {{/if}}
}
```

**Rules:**
- Function name tokens follow `test-naming-conventions.md#function-naming`.
- `setup_returns` lists additional actors returned by `utils::setup()` beyond contract address.
- Provide actionable TODO lines referencing IR guidance.

---

## Test Function (Revert) {#test-function-revert}

**Purpose:** Scaffold negative-path tests expecting explicit failure messages.

**Template:**
```noir
#[test(should_fail_with = "{{ERROR_MESSAGE}}")] 
unconstrained fn test_{{CONDITION_TOKEN}}_{{ACTION_TOKEN}}_reverts() {
    // Branch: {{CONTRACT_NAME}}::{{FUNCTION_NAME}} -> {{BRANCH_PATH}}
    let (mut env, {{contract_address_var}}{{#each setup_returns}}, {{this}}{{/each}}) = utils::setup();
    {{#if needs_non_admin}}
    let {{caller_var}} = env.create_light_account();
    {{/if}}

    // TODO: {{GUIDANCE_LINE_1}}
    // TODO: Update should_fail_with once actual message confirmed (see error-message-discovery.md)
}
```

**Rules:**
- Append `_reverts` suffix.
- Include placeholder error messages when unknown.
- Add non-admin caller creation when negative path requires it.

---

## Utils Template Reference {#utils-template}

**Purpose:** Centralize shared setup logic reused by all tests.

**Key Placeholders:**
- `{{CONTRACT_NAME}}`: PascalCase contract name.
- `{{contract_address_var}}`: snake_case contract address variable with `_contract_address` suffix.
- `{{setup_accounts}}`: list of actor variables created via `env.create_light_account()`.
- `{{initializer_signature}}`: interface accessor for constructor arguments (omit if no initializer).
- `{{initializer_caller}}`: account responsible for invoking the initializer.
- `{{return_accounts}}`: ordered collection describing additional return values from `setup()`.

**Rules:**
- Return tuple begins with `(TestEnvironment, AztecAddress, ...)`.
- Use `.with_public_initializer` when contract exposes initializer; fallback to plain `env.deploy` otherwise.
- All account variables obey naming rules in `test-naming-conventions.md#account-names`.

---

## Template File Index {#template-index}

| Template File | Purpose |
|---------------|---------|
| `utils.nr.template` | Shared setup helper implementing `#shared-setup` pattern |
| `test-file.nr.template` | Wraps BTT header, imports, and section grouping |
| `test-function.nr.template` | Individual test body scaffolds (success/revert) |
| `contract.nr.template` | Contract scaffold skeleton (see `generation-rules.md#contract-mapping`) |

---

**See also:**
- Implementation rules in `implementation-patterns.md` for filling TODOs.
- Naming guidance in `test-naming-conventions.md` for token generation.
