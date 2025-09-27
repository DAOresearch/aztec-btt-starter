# Aztec Test Generation Rules

Centralized rule library referenced by V2 commands. Each file owns a single responsibility; commands must cite anchors rather than duplicating content.

---

## Rule Index {#rule-index}

1. **generation-rules.md** – IR parsing and mapping guidance (anchors: [#ir-normalization](generation-rules.md#ir-normalization), [#test-scaffolds](generation-rules.md#test-scaffolds)).
2. **scaffolding-templates.md** – Structural templates for utils/test files (anchors: [#btt-comment-header](scaffolding-templates.md#btt-comment-header), [#utils-template](scaffolding-templates.md#utils-template)).
3. **implementation-patterns.md** – Code patterns for filling TODOs (anchors: [#call-public](implementation-patterns.md#call-public), [#revert-tests](implementation-patterns.md#revert-tests)).
4. **btt-tree-rules.md** – `.tree` formatting and preservation (anchors: [#ascii-only](btt-tree-rules.md#ascii-only), [#preserve-edits](btt-tree-rules.md#preserve-edits)).
5. **test-naming-conventions.md** – File/function/variable naming algorithms (anchors: [#function-naming](test-naming-conventions.md#function-naming), [#tokenization](test-naming-conventions.md#tokenization)).
6. **error-message-discovery.md** – Strategies for sourcing `should_fail_with` strings (anchors: [#contract-source](error-message-discovery.md#contract-source), [#placeholder-workflow](error-message-discovery.md#placeholder-workflow)).

Templates live under `~/.claude/templates/aztec/` and are documented via comments within each file.

---

## Usage Guidelines {#usage}

- Commands reference rules by absolute path + anchor (e.g., `~/.claude/memory/rules/test-naming-conventions.md#function-naming`).
- Never embed Aztec API syntax directly in command specs; update rules/templates instead.
- Extend the appropriate rule file when new patterns emerge and add its anchor to this index.

---

## Updating Rules {#updating}

1. Modify the relevant rule/template file.
2. Update this README with new anchors or files.
3. Note significant changes in `docs/AGENT_IMPLEMENTATION_NOTES.md`.
4. Regenerate affected scaffolds/tests through the V2 commands.

---

## Versioning Notes {#versioning}

- Rules target the Aztec stack validated by the PrivateVoting golden reference (Sept 2025).
- Document version-specific differences within files when APIs change.
- For breaking updates, branch the rules directory (e.g., `rules/v3/`) and allow commands to select versions explicitly.

---

**Related Docs:**
- `docs/GOLDEN_TEST_REFERENCE.md`
- `docs/BTT_SCAFFOLD_LESSONS_LEARNED.md`
- `docs/V2_ARCHITECTURE_DESIGN.md`
