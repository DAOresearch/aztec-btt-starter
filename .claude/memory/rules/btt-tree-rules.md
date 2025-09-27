# BTT Tree Rules

Guidelines for generating and maintaining Branching Test Tree (`.tree`) files that drive scaffold generation.

---

## Root Header Block {#root-header}

**When to use:** At the top of every `.tree` file to contextualize the contract under test.

**Correct Example:**
```text
// PrivateVoting Contract Test Tree
// Generated from PrivateVoting.aztec-spec.yaml
// Aztec hybrid contract: private voting with public tallies

PrivateVoting::constructor
```

**Wrong Example:**
```text
PrivateVoting::constructor
// Missing descriptive header
```

**Validation:**
- [ ] Includes descriptive comment header (title, source, summary).
- [ ] Blank line separates header from first root node.
- [ ] Contract root formatted as `ContractName::function`.

---

## ASCII-Only Branching {#ascii-only}

**When to use:** For every hierarchical branch line.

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

## Node Types and Ordering {#node-types}

**When to use:** Translating IR function guidance into tree nodes.

**Rules:**
- Root node: `ContractName::function_name`.
- Condition nodes start with "When" or "Given".
- Outcome nodes start with "It should".
- Order mirrors IR `test_guidance` list order.

**Validation:**
- [ ] Every guidance entry converts to a branch.
- [ ] Function nodes retain original casing (`PrivateVoting::cast_vote`).
- [ ] No generic placeholders ("Outcome") remain.

---

## Indentation Consistency {#indentation}

**When to use:** While nesting conditions/outcomes.

**Correct Example:**
```text
|-- When admin is set
|   |-- It should initialize admin address
|   `-- It should record active_at_block as current block
`-- When initializer constraint prevents re-initialization
    `-- It should revert on second invocation
```

**Validation:**
- [ ] Each level indents with `|   ` until the last child which uses `` `--``.
- [ ] No tabs or inconsistent spacing.
- [ ] Sibling nodes align vertically.

---

## Descriptive Comments {#descriptive-comments}

**When to use:** Annotating complex nodes.

**Rules:**
- Use `//` comments between nodes for additional context.
- Comments must be ASCII and informative (no TODOs).

**Validation:**
- [ ] Comments reside directly above relevant node.
- [ ] No placeholder text remains.

---

## Preserving Manual Edits {#preserve-edits}

**When to use:** Before regenerating trees to avoid losing hand-authored notes.

**Guidelines:**
- Diff existing `.tree` before overwriting; capture custom note blocks.
- Merge regenerated branches into existing file, retaining comments.
- Prompt user when regeneration would remove nodes not present in IR (manual review required).

**Validation:**
- [ ] Manual annotations survive regeneration.
- [ ] Branch order consistent with prior customizations unless IR dictates otherwise.

---

**See also:**
- Test naming rules (`test-naming-conventions.md`) for converting branch text to identifiers.
- Template embedding instructions (`scaffolding-templates.md#btt-comment-header`).
