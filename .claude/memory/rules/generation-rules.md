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

## Role & Access Mapping {#roles-access}

**When to use:** Annotating TODO comments or access instructions for functions.

**Guidance:**
- Use `roles_allowed` to inform TODO text (e.g., "Only Admin may call").
- Do not inject enforcement logic during scaffold stage (handled during implementation).

**Validation:**
- [ ] TODO comments mention access expectations when `roles_allowed` is restricted.
- [ ] Scaffold remains free of synthesized access-control logic.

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

## Tree ↔ Test Cross-Reference {#tree-test-sync}

**When to use:** Preventing drift between tree and test scaffolds.

**Rules:**
- Keep branch text identical across tree, test comments, and naming tokens.
- On tree updates, add/remove corresponding tests and notify users about manual interventions.

**Validation:**
- [ ] No orphaned tests without tree branches.
- [ ] Regeneration preserves manual annotations (see `btt-tree-rules.md#preserve-edits`).

---

## Unsupported Patterns {#unsupported}

**When to use:** IR guidance lacking defined templates (events, cross-contract calls, etc.).

**Rules:**
- Insert TODO comment `// TODO: Pattern unsupported – see implementation notes`.
- Log occurrences in `docs/AGENT_IMPLEMENTATION_NOTES.md`.
- Avoid speculative code generation.

**Validation:**
- [ ] Unsupported cases clearly flagged and surfaced in command summaries.
- [ ] Implementation stage can detect placeholders and defer to humans.

---

**See also:**
- `implementation-patterns.md`
- `scaffolding-templates.md`
- `test-naming-conventions.md`
