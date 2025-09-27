---
allowed-tools: Bash, Read, Write, MultiEdit, Glob, Grep
argument-hint: [--template <path>] [--output <path>] [--source-contract <nr-path>] [--interactive] [--dry-run]
description: Populate a Noir specification workbook from contract sources or collaborative prompts
---

# Noir Workbook Builder

Create a fully populated specification workbook by copying the canonical template and filling in each section with context gathered from an existing contract (`--source-contract`) or through structured dialogue with the user (`--interactive`). The resulting workbook captures intent, flows, and the YAML intermediate representation so downstream commands operate on a consistent abstraction.

## Why the YAML IR Matters

The `yaml-meta-language.md` schema defines an implementation-agnostic representation of Aztec/Noir contracts. At this stage the agent must stay focused on *behavioral intent*—privacy domains, roles, flows, and invariants—without touching concrete syntax or test code. The generated workbook becomes the handshake artifact for later commands (tree generation, scaffolding, implementation) that progressively decrease the abstraction level.

Always reference `.claude/memory/yaml-meta-language.md` when filling the YAML section to ensure field names, required keys, and authoring guidelines are respected.

## Arguments
- `--template <path>`: Workbook template to copy (default `.claude/templates/workbook-template.md`).
- `--output <path>`: Destination markdown file. If omitted, place alongside the contract (e.g., `src/<contract_name>.workbook.md`).
- `--source-contract <nr-path>`: Path to an existing Noir contract whose structure should seed the workbook.
- `--interactive`: Skip automated extraction and drive a collaborative Q&A with the user to populate sections.
- `--dry-run`: Preview proposed workbook content without writing to disk.

Either `--source-contract` or `--interactive` must be supplied (but not both). The command should fail fast with guidance if neither is provided.

## Required Inputs & References
- Workbook template: `.claude/templates/workbook-template.md`
- YAML schema reference: `.claude/memory/yaml-meta-language.md`
- Constitution (development constraints): `.claude/memory/constitution.md`

## High-Level Workflow

1. **Parse Arguments**
   - Validate mutual exclusivity of `--source-contract` and `--interactive`.
   - Resolve default template/output locations.

2. **Copy Template**
   - Load the template into memory.
   - If `--dry-run`, retain in-memory representation; otherwise prepare to write to `--output`.

3. **Gather Context**
   - `--source-contract`:
     - Parse the Noir contract to capture name, storage items, decorated functions (`#[public]`, `#[private]`, etc.), and annotations.
     - Identify storage visibility, notes/nullifiers usage, events, and roles from the source.
     - Collect relevant doc comments or inline comments for summaries.
   - `--interactive`:
     - Drive a structured interview covering Summary/Motivation, Roles, State, Functions, Flows, Invariants, and Test strategy.
     - Insert `[NEEDS CLARIFICATION: ...]` markers for unanswered items.

4. **Populate Sections**
   - Section 0 (Summary & Motivation): derive from contract doc comments or user responses.
   - Section 1 (Collaboration Notes): include stakeholders (user handle + `@codex-agent`), discussion highlights, and outstanding clarifications.
   - Section 2 (YAML Specification):
     - Build a YAML block compliant with `.claude/memory/yaml-meta-language.md` (version, metadata, contract, roles, state, notes, events, functions, flows, invariants, external, sequence_diagrams, annotations, optional btt_seed).
     - Ensure privacy domains, mutability, and state effects reflect detected contract attributes.
   - Section 3 (Behavioral Flows): enumerate flows from function relationships or user input; include narrative walkthroughs.
   - Section 4 (Sequence Diagrams): generate placeholder Mermaid diagrams with correct participants and steps.
   - Section 5 (Test Planning): produce coverage matrix, targets, and outstanding gaps referencing Branching Tree Technique expectations.
   - Review & Acceptance Checklist: tick items automatically satisfied; leave unchecked where manual follow-up is needed.

5. **Maintain Abstraction Discipline**
   - Do **not** generate code, test implementations, or constraint counts here.
   - Highlight assumptions or missing details with `[NEEDS CLARIFICATION: ...]` markers.
   - Mention that later commands (tree generation, scaffolding) will consume this workbook and the derived YAML `.aztec-spec.yaml`.

6. **Write Output / Preview**
   - If not `--dry-run`, write populated workbook to `--output`, preserving ASCII-only content.
   - Summarize actions taken, including new file path and key sections filled, in the command response.

## Implementation Notes

- Contract parsing can leverage simple regex/AST approaches to map attributes (`#[public]`, `#[private]`, `#[initializer]`, etc.) to YAML fields.
- When multiple contracts reside in a file, focus on the primary `#[aztec]` contract referenced by the user.
- Ensure metadata timestamps use ISO-8601 (`YYYY-MM-DD`).
- Default owners list: `[@user_handle, "@codex-agent"]` (detect user from conversation when possible).
- Encourage documentation of privacy considerations and invariants even if not explicit in the source.
- Provide TODO guidance for sequence diagrams and test cases when insufficient data exists.

## Dry-Run Behavior

When `--dry-run` is present, output the would-be workbook content to stdout along with a summary (no file writes). Clearly mark the preview and remind the user to rerun without `--dry-run` to save the file.

## Completion Output

Upon success, report:
- Generated workbook path
- Sections populated (e.g., Summary, YAML spec, Flows, Tests)
- Any `[NEEDS CLARIFICATION]` markers introduced
- Next recommended command (e.g., YAML export or tree generation)
