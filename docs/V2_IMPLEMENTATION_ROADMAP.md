# V2 Implementation Roadmap

**Status:** Ready to Begin
**Timeline:** 5 weeks
**Goal:** Production-ready V2 commands with separated rules

---

## Quick Reference

### What We're Building

**3 New Commands:**
1. `/v2:gen-and-scaffold` - Generate tree + scaffolds (TODOs only)
2. `/v2:implement` - Fill in implementations (pattern-based)
3. `/v2:validate` - Validate compilation + tests

**Key Innovation:**
- Rules separated from commands
- Patterns extracted to `~/.claude/memory/rules/`
- Templates in `~/.claude/templates/`
- Commands orchestrate workflow, rules define patterns

---

## Week 1: Foundation (Extract & Organize)

### Day 1: Directory Structure & First Rule File

**Tasks:**
```bash
# 1. Create directories
mkdir -p ~/.claude/commands/v2
mkdir -p ~/.claude/memory/rules
mkdir -p ~/.claude/templates/aztec

# 2. Create rules README
touch ~/.claude/memory/rules/README.md

# 3. Extract first rule file
# Source: docs/GOLDEN_TEST_REFERENCE.md
# Output: ~/.claude/memory/rules/aztec-test-patterns.md
```

**Rule File Contents:**
- TestEnvironment API patterns (#testenv-api)
- Storage reading patterns (#storage-patterns)
- Function call patterns (#function-calls)
- Revert test patterns (#revert-tests)
- Multi-account patterns (#multi-account)
- Variable mutability rules (#mutability)

**Validation:**
- [ ] Rule file has anchor links (#pattern-name)
- [ ] All patterns from Golden Reference included
- [ ] Each pattern has: ✅ Correct example, ❌ Wrong example, Validation
- [ ] Cross-references work

---

### Day 2: Naming Conventions & Tree Rules

**Tasks:**
```bash
# Create two more rule files
touch ~/.claude/memory/rules/test-naming-conventions.md
touch ~/.claude/memory/rules/btt-tree-rules.md
```

**test-naming-conventions.md:**
- Variable naming rules (from GOLDEN_TEST_REFERENCE.md Pattern 1)
- Function naming rules (from GOLDEN_TEST_REFERENCE.md Pattern 8)
- File naming rules
- Module naming rules

**btt-tree-rules.md:**
- Tree syntax (ASCII only, from BTT_SCAFFOLD_LESSONS_LEARNED.md)
- Node types (When/Given/It should)
- Indentation rules
- Comment handling
- Error message extraction

**Validation:**
- [ ] Examples from PrivateVoting.tree
- [ ] All edge cases documented
- [ ] Validation criteria clear

---

### Day 3: Scaffold Structure & Error Discovery

**Tasks:**
```bash
touch ~/.claude/memory/rules/scaffold-structure-rules.md
touch ~/.claude/memory/rules/error-message-discovery.md
```

**scaffold-structure-rules.md:**
- File structure (from GOLDEN_TEST_REFERENCE.md Pattern 2)
- Import patterns
- Section headers
- Branch comments
- TODO placement

**error-message-discovery.md:**
- Strategy 1: Parse contract source
- Strategy 2: Aztec framework errors
- Strategy 3: Discovery process
- Common error patterns table

**Validation:**
- [ ] Covers all aspects of test file structure
- [ ] Error discovery strategies prioritized
- [ ] Examples for each strategy

---

### Day 4: Validation Checklist & Templates

**Tasks:**
```bash
touch ~/.claude/memory/rules/validation-checklists.md
touch ~/.claude/templates/aztec/utils.nr.template
touch ~/.claude/templates/aztec/test-file.nr.template
touch ~/.claude/templates/aztec/test-function.nr.template
```

**validation-checklists.md:**
- Copy from GOLDEN_TEST_REFERENCE.md "Validation Checklist"
- Add automated checks
- Add quality criteria

**Templates:**
- Extract from working PrivateVoting tests
- Add `{{VARIABLE}}` placeholders
- Document variable meanings

**Validation:**
- [ ] Templates have all necessary placeholders
- [ ] Templates compile when variables filled
- [ ] Checklist is comprehensive

---

### Day 5: Rules Documentation & Cross-Reference

**Tasks:**
```bash
# Complete rules/README.md
# Add cross-references between rule files
# Create rules usage examples
```

**rules/README.md:**
- Index of all rule files
- How to reference rules from commands
- How to update rules
- Version control strategy

**Cross-References:**
Add links between related patterns:
```markdown
See also: [Variable Naming](#variable-naming) in test-naming-conventions.md
Related: [Storage Patterns](#storage-patterns) in aztec-test-patterns.md
```

**Validation:**
- [ ] README is clear and comprehensive
- [ ] All cross-references work
- [ ] Examples show how commands use rules

---

## Week 2: Implement `/v2:gen-and-scaffold`

### Day 6-7: Command Structure

**Create:** `~/.claude/commands/v2/gen-and-scaffold.md`

**Sections:**
```markdown
# /v2:gen-and-scaffold

## Command Description
[What it does, when to use]

## Arguments
[Detailed argument specs]

## Workflow
### Step 1: Parse Arguments
### Step 2: Load Input
### Step 3: Generate Tree
  - Apply rules from: ~/.claude/memory/rules/btt-tree-rules.md
### Step 4: Interactive Gate
### Step 5: Generate Scaffolds
  - Apply rules from: ~/.claude/memory/rules/scaffold-structure-rules.md
  - Apply naming from: ~/.claude/memory/rules/test-naming-conventions.md
  - Use templates from: ~/.claude/templates/aztec/
### Step 6: Validate
### Step 7: Output Summary

## Error Handling
[Common errors and solutions]

## Examples
[Usage examples]
```

**Key Principle:**
- Command defines WORKFLOW (what, when, order)
- Rules define PATTERNS (how, why, examples)
- Templates define STRUCTURE (code skeletons)

**Validation:**
- [ ] No pattern duplication (all referenced from rules)
- [ ] Clear workflow steps
- [ ] Validation gates documented

---

### Day 8-9: Tree Generation Logic

**Implement:**
- Input parsing (workbook vs YAML)
- Tree structure generation
- Apply btt-tree-rules.md
- ASCII-only validation
- Tree output formatting

**Test:**
- Run on PrivateVoting.aztec-spec.yaml
- Compare output to PrivateVoting.tree
- Should match exactly

**Validation:**
- [ ] Tree syntax correct
- [ ] ASCII only
- [ ] Follows BTT grammar
- [ ] Handles all function types

---

### Day 10: Scaffold Generation Logic

**Implement:**
- utils.nr generation (from template)
- Test file generation (one per function)
- test.nr module declarations
- TODO placement
- Branch comments

**Apply Rules:**
- aztec-test-patterns.md (#testenv-api)
- test-naming-conventions.md (all sections)
- scaffold-structure-rules.md (all patterns)

**Test:**
- Generate from PrivateVoting.tree
- Compare to src/test/* files
- Should match structure (TODOs instead of implementations)

**Validation:**
- [ ] Files compile
- [ ] Correct imports
- [ ] Correct variable names
- [ ] TODOs present
- [ ] No implementations

---

## Week 3: Implement `/v2:implement`

### Day 11-12: Command Structure & Pattern Matching

**Create:** `~/.claude/commands/v2/implement.md`

**Pattern Matching Engine:**
```
Input: Branch description + Contract analysis
Output: Implementation code

Patterns to match:
1. "It should set X to Y" → Storage read + assert
2. "It should increment X by N" → Map read + assert
3. "It should revert with ERROR" → Function call + expect failure
4. "It should return X" → Function call + return check
5. "It should emit EVENT" → Function call + event check
```

**Algorithm:**
```
For each TODO test:
  1. Parse branch comment → Extract intent
  2. Analyze contract → Find relevant functions/storage
  3. Match pattern → Identify implementation template
  4. Extract parameters → Function names, field names, values
  5. Generate code → Fill template with parameters
  6. Validate → Check correctness
```

---

### Day 13: Implementation Generation

**Implement:**
- Contract analysis (parse main.nr)
  - Extract function signatures
  - Extract storage layout
  - Extract error messages
- Pattern matching logic
- Code generation from patterns
- Preserve existing implementations

**Test:**
- Run on PrivateVoting scaffolds (regenerated with TODOs)
- Compare output to current working tests
- Should match implementations

**Validation:**
- [ ] Correctly identifies TODOs
- [ ] Matches patterns accurately
- [ ] Generates correct code
- [ ] Never overwrites existing
- [ ] All tests pass

---

### Day 14-15: Pattern Library & Edge Cases

**Expand Pattern Library:**
- Complex patterns (multi-step tests)
- State dependency patterns
- Multi-account patterns
- Private function patterns

**Handle Edge Cases:**
- Ambiguous branch descriptions → Leave as TODO
- Multiple valid patterns → Choose conservative
- Missing contract info → Request user input
- Pattern confidence scoring

**Validation:**
- [ ] All PrivateVoting tests generated correctly
- [ ] Edge cases handled gracefully
- [ ] Ambiguous cases left as TODOs
- [ ] User informed of failures

---

## Week 4: Implement `/v2:validate` & Polish

### Day 16-17: Validation Command

**Create:** `~/.claude/commands/v2/validate.md`

**Features:**
- Compile checking (bun run compile)
- Test execution (bun run test)
- Error categorization (critical vs warning)
- Coverage analysis
- Fix suggestions

**Auto-Fixes:**
- Unused import warnings → Remove or keep
- Wrong error messages → Extract from actual error
- Missing imports → Add required imports

---

### Day 18-19: Integration Testing

**Test Full Workflow:**
```bash
# Start from scratch
rm -rf src/test/*

# Step 1: Generate
/v2:gen-and-scaffold --input src/PrivateVoting.aztec-spec.yaml

# Review tree, approve

# Step 2: Implement
/v2:implement

# Step 3: Validate
/v2:validate
```

**Expected Results:**
- [ ] Tree generated correctly
- [ ] Scaffolds compile
- [ ] Implementations match golden reference
- [ ] 16/16 tests pass
- [ ] No manual corrections needed

---

### Day 20: Documentation & Examples

**Create:**
- Usage guide (how to use V2 commands)
- Migration guide (V1 → V2)
- Troubleshooting guide
- Example workflows

**Update:**
- V2_ARCHITECTURE_DESIGN.md (mark implemented)
- Command README files
- Rules documentation

---

## Week 5: Test on Additional Contracts

### Day 21-22: Simple Token Contract

**Create Test Contract:**
- Basic ERC20-like token
- 5-6 functions
- Mix of public/private

**Test Workflow:**
- Generate scaffolds
- Generate implementations
- Validate
- Compare to expected patterns

**Success Criteria:**
- [ ] Generates correct structure
- [ ] Pattern matching works
- [ ] Tests pass
- [ ] No manual fixes

---

### Day 23-24: Complex DAO Contract

**Create Test Contract:**
- Multi-role system
- Complex access control
- State machines
- Events

**Test Workflow:**
- Generate scaffolds
- Generate implementations
- Validate
- Handle edge cases

**Success Criteria:**
- [ ] Handles complexity
- [ ] Access control patterns work
- [ ] Multi-account tests work
- [ ] State dependencies work

---

### Day 25: Library Code (Non-Contract)

**Create Test Library:**
- Pure Noir functions
- No Aztec contract features
- Math or utility functions

**Test Workflow:**
- Should detect library vs contract
- Use different templates
- No TestEnvironment
- Pure function tests

**Success Criteria:**
- [ ] Detects library correctly
- [ ] Uses appropriate templates
- [ ] Tests work without contract features

---

## Success Metrics

### Completion Criteria

**Must Have:**
- [x] All rule files extracted and documented
- [ ] All templates created
- [ ] `/v2:gen-and-scaffold` working
- [ ] `/v2:implement` working
- [ ] PrivateVoting fully working with V2
- [ ] No manual corrections needed

**Should Have:**
- [ ] `/v2:validate` working
- [ ] Tested on 3 different contracts
- [ ] Migration guide created
- [ ] All documentation complete

**Nice to Have:**
- [ ] Auto-fix features in validate
- [ ] Pattern confidence scoring
- [ ] Coverage reporting
- [ ] Interactive pattern selection

---

### Quality Metrics

| Metric | Target | Measurement |
|--------|--------|-------------|
| Compilation errors | 0 | Run on 3 contracts |
| Manual corrections | 0 | User survey |
| Time to scaffold | < 2 min | Timed runs |
| Pattern match accuracy | > 90% | PrivateVoting baseline |
| Test pass rate | 100% | When patterns match |

---

## Risk Mitigation

### High-Risk Areas

**1. Pattern Matching Complexity**
- Risk: Too hard to match descriptions to code
- Mitigation: Start conservative, iteratively improve
- Fallback: Leave as TODO, user implements manually

**2. Contract Analysis Accuracy**
- Risk: Can't parse contract correctly
- Mitigation: Use Noir AST if available, regex fallback
- Fallback: Ask user for manual input

**3. Rule File Maintenance**
- Risk: Rules get out of sync
- Mitigation: Version rules, commands reference versions
- Fallback: Clear error messages when rules missing

---

## Rollback Plan

If V2 doesn't work:
1. V1 commands still exist (ds/1-treegen, ds/2-scaffold)
2. Can always implement tests manually
3. Golden Reference is standalone documentation

**No risk to existing work.**

---

## Next Immediate Actions

### Right Now (30 minutes)

1. ✅ Create directory structure
2. ✅ Start first rule file: aztec-test-patterns.md
3. ✅ Extract TestEnvironment API section from Golden Reference

### Today (2-3 hours)

1. Complete aztec-test-patterns.md
2. Create test-naming-conventions.md
3. Create first template: utils.nr.template

### This Week

1. Complete all 6 rule files
2. Complete all 3 templates
3. Draft `/v2:gen-and-scaffold` command
4. Test tree generation on PrivateVoting

---

## Questions to Resolve

Before starting implementation:

1. **Interactive mode default?**
   - Should commands pause for approval by default?
   - Or have `--interactive` flag?

2. **Pattern matching confidence threshold?**
   - What % confidence to generate implementation?
   - Leave ambiguous as TODO or attempt?

3. **Error handling strategy?**
   - Fail fast or continue with warnings?
   - Collect all errors or stop at first?

4. **Validation strictness?**
   - Block on warnings or just report?
   - Auto-fix or require manual fix?

**Recommended Defaults:**
- Interactive: ON by default (safer)
- Confidence: > 80% to generate (conservative)
- Errors: Collect all, report together
- Validation: Report warnings, don't block

---

**End of Roadmap**

Ready to begin Week 1, Day 1: Create directories and first rule file.