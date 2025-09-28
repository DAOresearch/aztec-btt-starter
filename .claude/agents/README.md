# Aztec Contract Analysis Agents

Version-aware specialized agents for Aztec Noir contract development.

## Agent Overview

| Agent | Purpose | Version Required | Tools |
|-------|---------|------------------|-------|
| **contract-matcher** | Find similar contracts from monorepo | Yes | Read, Grep, Glob, Bash |
| **pattern-finder** | Extract specific implementation patterns | Yes | Read, Grep, Bash |
| **exemplar-selector** | Choose tier-appropriate exemplar | Yes | Read, Bash |
| **contract-analyzer** | Deep structural analysis of contract | Yes | Read, Grep, Bash |
| **test-pattern-extractor** | Extract test patterns from exemplars | Yes | Read, Bash, Glob |
| **yaml-validator** | Validate IR against schema | No | Read |

## Critical Requirements

### 1. Version Parameter (MANDATORY for 5/6 agents)

All agents except `yaml-validator` **MUST** receive a version parameter:

```
version="v2.0.2"
```

Agents will:
1. Validate version exists in monorepo
2. Use VERSION_MAP.md for path lookups
3. ERROR immediately if version missing/invalid

### 2. Standardized Response Format

**ALL agents MUST** follow the response format defined in:
```
~/.claude/memory/AGENT_RESPONSE_FORMAT.md
```

**Required structure**:
```markdown
---
AGENT: {agent-name}
STATUS: SUCCESS|ERROR|WARNING
VERSION: {version}
TIMESTAMP: {ISO-8601}
---

## Summary
## Primary Output
## Metadata
## Recommendations
## Next Steps
## References
```

This ensures:
- Consistent parsing by calling commands
- Clear actionable outputs
- Traceable references

### 3. Version Map Reference

All version-aware agents use paths from:
```
~/.claude/memory/VERSION_MAP.md
```

**Key paths for v2.0.2**:
```bash
MONOREPO_ROOT="$HOME/nargo/github.com/AztecProtocol/aztec-packages/v2.0.2"
CONTRACTS_ROOT="$MONOREPO_ROOT/noir-projects/noir-contracts/contracts"
DOCS_CONTRACT="$CONTRACTS_ROOT/docs/docs_example_contract"
APP_CONTRACTS="$CONTRACTS_ROOT/app"
PROTOCOL_CONTRACTS="$CONTRACTS_ROOT/protocol"
ACCOUNT_CONTRACTS="$CONTRACTS_ROOT/account"
TEST_CONTRACTS="$CONTRACTS_ROOT/test"
LIBS_CONTRACTS="$CONTRACTS_ROOT/libs"
```

## Agent Usage Workflow

### Blueprint Stage 1 (Interview)

```
User describes requirements
       ↓
1. contract-matcher (version="v2.0.2", requirements)
       ↓ Returns: 3-5 similar contracts with scores
       ↓
2. exemplar-selector (version="v2.0.2", function_count=N)
       ↓ Returns: Tier assignment + exemplar paths
```

### Blueprint Stage 2 (Design)

```
3. pattern-finder (version="v2.0.2", pattern="auth handling")
       ↓ Returns: Code examples from docs + production contracts
       ↓
4. test-pattern-extractor (version="v2.0.2", tier=2)
       ↓ Returns: Test patterns for Section 7
```

### Blueprint Stage 1 (Extraction Mode)

```
User provides --source-contract path
       ↓
contract-analyzer (version="v2.0.2", contract_path="...")
       ↓ Returns: Complete structural analysis
```

### Blueprint Stage 5 (Finalization)

```
User has IR YAML in Section 9
       ↓
yaml-validator (ir_yaml="...")
       ↓ Returns: Validation report (PASS/FAIL)
```

## Invoking Agents

### From Slash Commands

```markdown
In your slash command prompt:

1. Determine required version (from user's context or v2.0.2 default)
2. Invoke agent with version parameter:

{{!invoke contract-matcher version="v2.0.2" requirements="..."}}

3. Parse agent response (uses standard format)
4. Use output in command logic
```

### Agent Parameters

**contract-matcher**:
```
version="v2.0.2" (required)
requirements="voting contract with 5 functions..." (required)
```

**pattern-finder**:
```
version="v2.0.2" (required)
pattern="nullifier usage" (required)
```

**exemplar-selector**:
```
version="v2.0.2" (required)
function_count=5 (required)
complexity="medium" (optional)
domain="voting" (optional)
```

**contract-analyzer**:
```
version="v2.0.2" (required)
contract_path="/path/to/contract.nr" (required)
```

**test-pattern-extractor**:
```
version="v2.0.2" (required)
tier=2 (required, OR contract_name)
```

**yaml-validator**:
```
ir_yaml="..." (required, no version needed)
```

## Context Preservation Benefits

Agents minimize context usage through:

1. **Direct path access**: VERSION_MAP → no directory exploration
2. **Targeted reads**: Specific contracts → no broad searches
3. **Focused output**: 3-5 examples → not exhaustive lists
4. **Structured format**: Parseable → no ambiguity
5. **Clear scope**: Single responsibility → no overlap

**Example efficiency**:
- ❌ Old: Grep all contracts → 100+ results → read all → huge context
- ✅ Agent: VERSION_MAP → target 3 contracts → focused output → minimal context

## Error Handling

All agents use consistent error format:

```markdown
---
AGENT: {name}
STATUS: ERROR
VERSION: {version if applicable}
TIMESTAMP: {timestamp}
---

## Summary
{Brief error description}

## Errors
1. **{Error type}**: {description}
   - **Cause**: {what went wrong}
   - **Fix**: {how to resolve}

## Next Steps
1. {Corrective action 1}
2. {Corrective action 2}
```

## Supported Versions

**Current**: v2.0.2 ✅

**Future versions**: When Aztec releases v2.1.0, v2.2.0, etc.:
1. Map new monorepo structure in VERSION_MAP.md
2. Note any contract relocations/removals
3. Update agents if structural changes
4. Test agents with new version

## Agent Development Guidelines

When creating new agents:

1. **Read these files first**:
   - `VERSION_MAP.md` - Path structure
   - `AGENT_RESPONSE_FORMAT.md` - Output format
   - `ANALYSIS.md` - Research methodology

2. **Include sections**:
   - CRITICAL: Version Parameter Required
   - Initialization Process (validate version)
   - Your Role
   - Process (step-by-step)
   - Output Format (with example)
   - Critical Rules
   - Context Preservation
   - Response Format (reference standard)

3. **Test with**:
   - Valid version (v2.0.2)
   - Invalid version (should ERROR)
   - Missing version (should ERROR)
   - Edge cases (empty results, invalid input)

4. **Ensure**:
   - Single responsibility
   - Clear error messages
   - Actionable recommendations
   - Minimal tool calls
   - Standard output format

## Files Reference

```
.claude/
├── agents/
│   ├── README.md (this file)
│   ├── contract-matcher.md
│   ├── pattern-finder.md
│   ├── exemplar-selector.md
│   ├── contract-analyzer.md
│   ├── test-pattern-extractor.md
│   └── yaml-validator.md
├── memory/
│   ├── VERSION_MAP.md (v2.0.2 path structure)
│   ├── AGENT_RESPONSE_FORMAT.md (standard output format)
│   └── YAML_SPEC.md (IR schema v0.1)
└── notes/
    └── ANALYSIS.md (research findings)
```

## Testing Agents

```bash
# Test contract-matcher
/v3:blueprint --test-agent contract-matcher version="v2.0.2" requirements="voting contract"

# Test with invalid version
/v3:blueprint --test-agent contract-matcher version="v99.99.99"
# Expected: ERROR with clear message

# Test pattern-finder
/v3:blueprint --test-agent pattern-finder version="v2.0.2" pattern="note encryption"

# Test yaml-validator (no version needed)
/v3:blueprint --test-agent yaml-validator ir_yaml="{yaml content}"
```

---

**Last Updated**: 2025-09-28
**Agent Count**: 6
**Supported Versions**: v2.0.2