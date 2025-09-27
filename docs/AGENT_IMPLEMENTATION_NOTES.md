# V2 Implementation Notes

## Architecture Understanding
- V2 enforces strict separation across five layers: IR design, scaffolding, implementation, compilation, and testing. Each command maps to one layer transition and references externalized rule/template resources.
- Commands are workflow orchestrators only. All syntax-level knowledge (APIs, patterns) lives in `~/.claude/memory/rules/`, and structure snippets live in `~/.claude/templates/`. Updating API usage should require touching rules/templates only.
- `/v2:scaffold` consumes IR (workbook or YAML), builds a BTT tree under ASCII-only constraints, pauses for approval, then emits TODO-focused scaffolds that conform to naming/structure rules and shared utils template.
- `/v2:implement` reads scaffolds + contract, infers intent from branch comments/test_guidance, and applies pattern rules to fill TODOs without overwriting existing code. Conservative matching is default; ambiguous cases remain TODOs.
- `/v2:validate` runs compile/test, categorizes issues, and optionally applies auto-fixes (imports, error messages) guided by validation rules. It becomes the feedback gate before handoff.

## Questions & Concerns
1. Existing `src/PrivateVoting.tree` uses Unicode box-drawing (`├`, `└`, `│`), conflicting with new ASCII-only requirement. **Resolution:** normalize tree assets to ASCII during scaffolding; legacy Unicode will be auto-sanitized.
2. Roadmap references `/v2:gen-and-scaffold`, whereas briefing expects `/v2:scaffold`. **Resolution:** treat `gen-and-scaffold` docs as legacy context; `/v2:scaffold` is the canonical command going forward.
3. Pattern coverage: Golden reference covers current Aztec APIs, but future contracts may introduce events or more complex storage shapes. Need strategy for documenting "unknown/unsupported" patterns to keep `/v2:implement` conservative without stalling progress. **Resolution:** grow the pattern library iteratively—unsupported intents surface as TODOs with guidance so manual implementation can proceed; rules will accumulate over time.
4. Validation stage mentions coverage analysis—no explicit rule/doc source yet. **Resolution:** defer validation automation; focus scope on scaffolding and generation first, then revisit validation rules later.

## Adjusted Plan
- Phase 1 remains rule/template extraction, now with mandatory ASCII normalization embedded in rule authoring and scaffold generation.
- `/v2:scaffold` will actively sanitize Unicode to ASCII ahead of the tree approval gate so legacy assets align with the standard.
- Pattern library starts with the golden reference but will note unsupported cases explicitly, prompting manual implementation while we iterate on additional rules.
- Validation/coverage automation is deferred until the scaffolding and generation stack stabilizes; capture open validation ideas for later phases.
- Rule docs and Aztec templates now live in the project `.claude/` directory. Next step is wiring `/v2:scaffold` to apply those rules/templates and generate scaffolds without duplicating pattern logic.
- `/v2:scaffold` command spec drafted; `/v2:implement` spec now outlines pattern matching flow. Implementation stage will wire these specs to actual code once scaffolding output is validated.
- `/v2:validate` spec covers compile/test runs, import cleanup, and error message reconciliation; wiring will follow after scaffold/implement execution is proven.

## Deliverable Checklist
- [ ] `docs/AGENT_IMPLEMENTATION_NOTES.md` kept current (this document).
- [ ] Seven rule files under `~/.claude/memory/rules/` with anchors, unique responsibilities, cross-references.
- [ ] Three Aztec templates plus contract template under `~/.claude/templates/aztec/` with variable docs.
- [ ] `/v2:scaffold`, `/v2:implement`, `/v2:validate` command specs under `.claude/commands/v2/` referencing rules/templates only.
- [ ] `docs/V2_TEST_RESULTS.md` and `docs/V2_MIGRATION_GUIDE.md` finalized after validation week.
- [ ] `docs/V2_IMPLEMENTATION_COMPLETE.md` summarizing final state, validation outcomes, lessons.
