# Error Message Discovery

Procedures for determining accurate `should_fail_with` strings in revert tests.

---

## Strategy 1: Parse Contract Source {#contract-source}

**When to use:** First attempt whenever the failure originates from an explicit `assert`.

**Steps:**
1. Locate `assert(condition, "MESSAGE")` statements in the relevant function.
2. Copy the string literal exactly (respect case/punctuation).
3. Use that string in the test attribute.

**Validation:**
- [ ] Attribute message matches source string verbatim.
- [ ] Update tests if contract assertion strings change.

---

## Strategy 2: Reference Framework Errors {#framework-errors}

**When to use:** When errors are emitted by Aztec runtime (nullifier collisions, initializer checks, etc.).

**Common Messages:**
| Scenario | Message |
|----------|---------|
| Nullifier collision | "already exists" |
| `#[initializer]` re-entry | "Attempted to emit duplicate nullifier" |
| Invalid caller (framework) | "Invalid caller" (verify framework version) |

**Validation:**
- [ ] Consult documentation or existing passing tests to confirm wording.
- [ ] Update lookup table when framework messages change.

---

## Strategy 3: Placeholder + Test Run {#placeholder-workflow}

**When to use:** Fallback when message cannot be sourced from code or docs.

**Procedure:**
1. Set attribute to `"PLACEHOLDER_UPDATE_AFTER_RUNNING"` (or similar distinctive marker).
2. Add TODO comment instructing developer to run tests and capture actual message.
3. Execute test suite; read failure output to discover correct string.
4. Replace placeholder and re-run to confirm success.

**Validation:**
- [ ] No placeholder strings remain in committed code.
- [ ] TODO comment removed once message is resolved.

---

## Priority Ordering {#priority}

1. Parse contract source.
2. Check framework error table.
3. Use placeholder discovery.

**Validation:**
- [ ] Scaffold comments indicate outstanding steps when strategy 3 is used.
- [ ] Commands report unresolved placeholders in summaries.

---

**See also:**
- Revert test pattern guidance in `implementation-patterns.md#revert-tests`.
- Lessons learned (`docs/BTT_SCAFFOLD_LESSONS_LEARNED.md`) for pitfalls with guessed messages.
