---
title: "Noir Contract Specification Blueprint: [CONTRACT OR FEATURE]"
contract_path: "[src/contracts/.../*.nr]"
spec_yaml: "[Will be auto-generated as <CONTRACT>.aztec-spec.yaml]"
tree_file: "[tests/specs/.../*.tree]"
created: "[DATE]"
status: "Draft"
input_context: "$ARGUMENTS"
---

## 0. 📄 Contract Documentation

### Summary & Motivation
- **Summary**: [Plain-language overview]
- **Motivation**: [Why this contract/library is needed]
- **Rationale**: [Design principles, trade-offs]

### References
- [Title](URL) — [Short note]
- [Title](URL) — [Short note]

---

## 1. 🧭 Collaboration Notes
- **Discussion highlights**: [key agreements or open debates]
- **Stakeholders**: [names / handles]
- **Pending clarifications**: [NEEDS CLARIFICATION: question]

---

## 2. 🧾 YAML Specification *(mandatory)*
This section contains the Intermediate Representation (IR) that will be extracted to a separate `.aztec-spec.yaml` file for code generation. Fill using the meta-language schema. Remove unused sections to keep the spec concise.

> ✅ Work iteratively with the user. You can ask for missing data wherever `[NEEDS CLARIFICATION: ...]` markers are inserted. Always explain what you're about to do and then ask the user to sign off before moving on.

```yaml
version: 0.1
metadata:
  id: [unique-id]
  created: [DATE]
  owners: [[teams or handles]]
contract:
  name: [ContractName]
  type: [contract|library|module|component]
  path: [src/contracts/...]
  aztec_kind: [public_contract|private_contract|hybrid|kernel_module]
  description: [one-liner]
roles:
  - name: [Role]
    description: [Responsibility]
state:
  public: []
  private: []
notes: []
events: []
functions: []
flows: []
invariants: []
external: {}
sequence_diagrams: []
annotations: {}
```

---

## 3. 🔄 Behavioral Flows *(mandatory)*
Capture key end-to-end journeys, especially privacy transitions.

### Flow Exhaustive List
| Flow | Description | Entry Function | Privacy Transition(s) | Notes |
| --- | --- | --- | --- | --- |
| DepositLifecycle | [user deposits assets] | `deposit` | public → private → public | [commitments, events] |
| [FlowName] | [summary] | [function(s)] | [transition sequence] | [important nuances] |

### Narrative Walkthroughs
1. **Name**: [Flow label]
   - **Trigger**: [caller, role, or state]
   - **Steps**: [ordered bullet list referencing functions]
   - **Artifacts**: [notes created/consumed, events emitted, nullifiers]

2. **Name**: [Flow label]
   - **Trigger**: [caller, role, or state]
   - **Steps**: [ordered bullet list referencing functions]
   - **Artifacts**: [notes created/consumed, events emitted, nullifiers]

3. **Name**: [Flow label]
   - **Trigger**: [caller, role, or state]
   - **Steps**: [ordered bullet list referencing functions]
   - **Artifacts**: [notes created/consumed, events emitted, nullifiers]

---

## 4. 📈 Sequence Diagrams
For each behavior flow, provide inline Mermaid diagrams

```mermaid
sequenceDiagram
    participant User
    participant Contract
    participant Registry
    User->>Contract: deposit(amount, proof)
    Contract->>Registry: create DepositNote
    Registry-->>Contract: commitment
    Contract-->>User: DepositSubmitted event
```

---

## 5. 🧪 Test Planning *(mandatory)*

### Coverage Matrix
| Test Type | Scenario | Expected Assertions | Tooling Notes |
| --- | --- | --- | --- |
| Unit | [Function behavior] | [State diff, return value] | [Requires mock note?] |
| Integration | [Cross-contract flow] | [Commitment emitted, event logged] | [Needs Aztec sandbox] |
| Fuzz | [Property/invariant] | [Invariant holds across randomized inputs] | [Value ranges] |
| Security | [Unauthorized attempt] | [Reverts, nullifier logged] | [Role expectations] |

### Targets
- **Happy Paths**: [count or %]
- **Negative Paths**: [count or %]
- **Fuzz Horizon**: [# iterations or time]

### Outstanding Gaps
- [NEEDS CLARIFICATION: e.g., fuzz parameter bounds]

---

## ✅ Review & Acceptance Checklist

### Content Quality
- [ ] Documentation filled with summary, motivation, and security notes
- [ ] YAML spec validates against the meta-language schema
- [ ] Open questions marked with `[NEEDS CLARIFICATION]`
- [ ] Roles and privacy domains explicitly stated

### Flow & Diagram Readiness
- [ ] All critical flows captured with privacy transitions
- [ ] Sequence diagrams provided or linked for complex flows

### Test & BTT Readiness
- [ ] Test matrix covers unit/integration/fuzz/security (remove rows if not applicable)
- [ ] Targets set for coverage and fuzzing

### Status Tracking
- [ ] Input parsed
- [ ] YAML drafted
- [ ] Flows documented
- [ ] Diagrams referenced
- [ ] BTT seed prepared (if applicable)
- [ ] Test planning completed
- [ ] Checklist passed

---

## 📝 Notes for AI Assistant

When this blueprint is complete or reaches a stable state, the `/blueprint` command will automatically extract the YAML from Section 2 and create a separate `<CONTRACT>.aztec-spec.yaml` file. This extracted file is what `/scaffold` will consume to generate code.

**Workflow**:
1. Blueprint created/updated collaboratively (this file)
2. YAML auto-extracted to separate file
3. `/scaffold <CONTRACT>.aztec-spec.yaml` generates code scaffolds