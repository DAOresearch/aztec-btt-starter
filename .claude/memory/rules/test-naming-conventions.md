# Test Naming Conventions

Consistent naming ensures generated scaffolds map cleanly back to BTT branches and IR metadata.

---

## Contract Address Variable {#contract-address-vars}

**Purpose:** Standardize the contract address binding returned by `utils::setup()`.

**Rule:** Convert PascalCase contract name to snake_case and append `_contract_address`.

**Correct Example:**
```noir
let (mut env, private_voting_contract_address, admin) = utils::setup();
```

**Wrong Example:**
```noir
let (mut env, contract, admin) = utils::setup();
```

**Validation:**
- [ ] Applies snake_case conversion + `_contract_address` suffix.
- [ ] Uses same variable name across setup and tests.

---

## Test Function Names {#function-naming}

**Purpose:** Map tree branch text to deterministic test names.

**Pattern:** `test_{condition}_{action}[_reverts]`

**Correct Example:**
```noir
#[test]
unconstrained fn test_admin_is_set_initializes_admin_address() { ... }
```

**Wrong Example:**
```noir
#[test]
unconstrained fn constructor_initializes_admin() { ... }
```

**Validation:**
- [ ] Condition/action tokens follow snake_case, stripped of filler words (remove leading "when", "it should").
- [ ] Append `_reverts` for failure cases.
- [ ] Maintain alignment with branch order.

---

## File Names {#file-naming}

**Purpose:** Provide unique Noir modules per function under test.

**Pattern:** `{contract_snake}_{function_snake}_test.nr`

**Correct Example:** `private_voting_cast_vote_test.nr`

**Wrong Example:** `CastVoteTests.nr`

**Validation:**
- [ ] Lowercase snake_case with `_test.nr` suffix.
- [ ] Contract/function tokens derived from IR names.

---

## Module Declarations {#module-names}

**Purpose:** Keep `src/test.nr` aligned with generated files.

**Rule:** `mod utils;` followed by one `mod {file_name_without_extension};` per test file.

**Validation:**
- [ ] Module names exactly match file basenames.
- [ ] No duplicates or missing declarations.

---

## Account Variables {#account-names}

**Purpose:** Ensure descriptive labels for created accounts.

**Guidelines:**
- Use role-based snake_case (`admin`, `voter_one`, `treasury`).
- Avoid numeric-only or generic names (`address1`).

**Validation:**
- [ ] Distinct actors receive unique descriptive names.
- [ ] Consistency maintained across tests.

---

## Branch Tokenization Algorithm {#tokenization}

**Purpose:** Convert tree path text into naming tokens.

**Steps:**
1. Split branch path into condition/outcome segments.
2. Remove leading phrases (`When`, `It should`).
3. Lowercase and replace spaces/punctuation with underscores.
4. Trim filler verbs where clarity remains.

**Example:**
```
When voter has already voted -> It should revert with nullifier collision
→ voter_has_already_voted / revert_with_nullifier_collision
→ test_voter_has_already_voted_revert_with_nullifier_collision_reverts
```

**Validation:**
- [ ] Tokens remain human-readable and traceable to branch text.
- [ ] Revert suffix appended only once.

---

**See also:**
- `scaffolding-templates.md#test-function-success` for placement of generated names.
- Implementation notes for open naming edge cases (e.g., acronyms) as they arise.
