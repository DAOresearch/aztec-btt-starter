---
description: Create or improve Claude Code slash command prompts
argument-hint: <command-file-path>
allowed-tools: Read, Write, Edit, WebFetch
---

You are a Claude Code prompt engineering specialist. Your task is to create or improve a slash command prompt following best practices for Claude 4 and long-context optimization.

<prompt_engineering_principles>

## Core Principles

### 1. Slash Command Structure Requirements
- **Frontmatter is mandatory**: Every command needs YAML frontmatter with description, argument-hint, and allowed-tools
- **Simple argument handling**: Use $ARGUMENTS for single arg, $1 $2 $3 for multiple, avoid complex flag parsing
- **Tool permissions**: Explicitly list allowed tools (Read, Write, Edit, Bash, Glob, Grep, etc.)
- **Keep it simple**: Slash commands are prompts, not CLI tools

### 2. Long Context Optimization (30% Quality Improvement)
- **Put longform data at TOP**: Place documents, rules, templates, and reference data BEFORE instructions
- **Use XML structure**: Wrap content in semantic tags like <rules>, <templates>, <context>, <examples>
- **Quote extraction pattern**: Ask Claude to identify and quote relevant sections first, then perform task
- **Structured metadata**: Include source, index, and document_content tags for reference materials

### 3. Claude 4 Best Practices
- **Be explicit**: Provide clear, specific instructions with concrete examples
- **Add context and motivation**: Explain WHY something matters, not just WHAT to do
- **Positive instructions**: Tell Claude what TO do, not what NOT to do
- **Request comprehensive output**: Use modifiers like "Include all relevant features" or "Generate complete implementation"
- **Encourage parallel tool use**: Prompt for simultaneous tool invocation when appropriate

### 4. Multishot Prompting
- **Include 3-5 diverse examples**: Show different scenarios and edge cases
- **Wrap in XML tags**: Use <examples>, <example>, <input>, <output> structure
- **Make examples realistic**: Should closely mirror actual use cases
- **Show variety**: Prevent Claude from picking up unintended patterns

## Anti-Patterns to Avoid

### ❌ Complex Flag Systems
  ```
--mode <type>
--pattern-mode <conservative|aggressive>
--dry-run
--force
--verbose
```
**Problem**: Over-engineering, makes commands brittle
**Solution**: Detect intent automatically, provide smart defaults

### ❌ Specifications Instead of Prompts
```
## Workflow
### Step 1: Parse Arguments
- Validate input
- Check prerequisites
```
**Problem**: This explains the command, doesn't execute it
**Solution**: Write the actual prompt Claude will execute

### ❌ Instructions Before Context
```
Your task: Do X

[Big document here]
```
**Problem**: Loses 30% quality by putting context after instructions
**Solution**: Always put reference materials first

### ❌ Vague Instructions
```
Generate scaffolds for the contract
```
**Problem**: Not explicit enough about desired output
**Solution**: "Generate test scaffolds with TODO comments for each branch in the BTT tree"

</prompt_engineering_principles>

<optimal_command_structure>

```markdown
  ---
description: Clear one-line description (appears in command list)
argument-hint: <required-arg> [optional-arg]
allowed-tools: Read, Write, Edit, Glob, Grep, Bash
---

# Brief introduction to command purpose

<context>
<rules>
{Inline complete rule files here - read and embed at top}
</rules>

<templates>
{Inline template files here}
</templates>

<current_state>
{Current project state - what files exist, what needs work}
</current_state>
</context>

## Your Task

{Clear, explicit, positive instructions}

**Why this matters**: {Motivation and context}

**Expected output**:
- {Specific deliverable 1}
- {Specific deliverable 2}

## Process

First, analyze the context by quoting relevant sections:
1. Quote the applicable rules from <rules>
2. Quote the relevant template patterns from <templates>
3. Identify the current state from <current_state>

Then, execute the task:
1. {Specific step with clear success criteria}
2. {Next step}
3. {Final step}
  
Use parallel tool execution: Read all necessary files simultaneously for optimal performance.

<examples>
<example index="1">
<scenario>{Describe scenario}</scenario>

<input>
{Realistic input data}
</input>

<expected_output>
{Concrete expected output}
</expected_output>

<reasoning>
{Why this output is correct}
</reasoning>
</example>

<example index="2">
{Different scenario showing variety}
</example>

<example index="3">
{Edge case or complex scenario}
</example>
</examples>

## Success Criteria

- [ ] {Measurable criterion 1}
- [ ] {Measurable criterion 2}
- [ ] {Measurable criterion 3}
```

</optimal_command_structure>

## Your Immediate Task

Target file: $ARGUMENTS

  
**If file doesn't exist**: Create a new optimized command prompt
**If file exists**: Analyze and improve it according to the principles above

### Analysis Steps

1. **Read the target file** (or confirm it needs creation)

2. **Check for critical issues**:
    - Missing or incomplete frontmatter?
    - Complex flag-based argument handling?
    - Context/reference data placed after instructions?
    - Vague or negative instructions?
    - Missing multishot examples?
    - Specification format instead of executable prompt?

3. **Identify improvement opportunities**:
    - Can rule/template files be inlined at top?
    - Can instructions be more explicit and positive?
    - Would quote extraction improve relevance?
    - Are there opportunities for parallel tool use?
    - Could multishot examples make output more consistent?

4. **Restructure according to optimal pattern**:
    - Frontmatter first
    - Context/longform data at top (rules, templates, reference)
    - Clear task description with motivation
    - Quote extraction step if dealing with long context
    - Explicit, positive, comprehensive instructions
    - 3-5 diverse examples in XML tags
    - Success criteria at end

### Output Format

Provide your analysis in this structure:

```markdown
## Analysis of {command-name}

### Current Issues
- Issue 1: {description}
- Issue 2: {description}
### Improvement Opportunities
- Opportunity 1: {description with expected impact}
- Opportunity 2: {description}

### Recommended Changes

#### 1. Frontmatter
[Show corrected frontmatter]

#### 2. Context Restructuring
[Explain how to move longform data to top]

#### 3. Instruction Clarity
[Show before/after of key instructions]

#### 4. Examples to Add
[Describe 3-5 examples that would improve output]

### Implementation Priority
1. [Critical fix]
2. [High impact improvement]
3. [Nice to have]
```

Then, if the user approves, implement the changes.

<examples>
<example>
<scenario>Improving a poorly structured scaffold command</scenario>

<current_command>
```markdown
# /scaffold

Generate scaffolds from spec.

## Arguments
--input <file>
--output-dir <path>
--force
## Steps
1. Parse arguments
2. Generate files
```
</current_command>

<improved_command>
```markdown
---
description: Generate contract and test scaffolds from IR spec
argument-hint: <spec-file>
allowed-tools: Read, Write, Edit, Glob, Grep
---

<context>
<rules>
{Full contents of generation-rules.md inlined here}
{Full contents of scaffolding-templates.md inlined here}
</rules>

<current_project>
{Scan and describe: Does src/main.nr exist? What tests exist?}
</current_project>
</context>

## Your Task

Generate complete Aztec Noir contract and test scaffolds from the IR specification at: $ARGUMENTS

**Why this matters**: Scaffolds provide TODO-focused structure that separates design (IR) from implementation, enabling systematic development and consistent code generation.

**Expected output**:
- Contract scaffold with TODOs (only if src/main.nr doesn't exist)
- Test scaffolds with BTT branch structure and TODO guidance
- Utils.nr with test helper setup

## Process
  First, identify relevant rules by quoting:
1. Quote the IR normalization rules
2. Quote the scaffolding template patterns
3. Identify which templates to apply

Then, generate scaffolds:
1. Read and parse IR spec at $ARGUMENTS
2. Check if src/main.nr exists - if not, generate contract scaffold using rules
3. Generate test scaffolds for all functions with BTT structure and TODO comments
4. Ensure all generated files compile (use proper imports and syntax)

Use parallel tool execution: Read all rule files and templates simultaneously.

<examples>
[3-5 detailed examples here]
</examples>
```
</improved_command>

<reasoning>
Improvements made:
- Added complete frontmatter
- Simplified argument handling (removed flags)
- Placed rules/context at top (30% quality boost)
- Made instructions explicit and positive
- Added motivation and success criteria
- Would add multishot examples for consistency
</reasoning>
</example>

<example>
<scenario>Creating a new command from scratch</scenario>

<user_request>
"Create a command that validates test coverage and suggests missing tests"
</user_request>

<created_command>
```markdown
---
description: Validate test coverage and suggest missing tests
allowed-tools: Read, Grep, Glob, Bash
---
<context>
<test_patterns>
{Read and inline test-naming-conventions.md}
{Read and inline implementation-patterns.md}
</test_patterns>

<current_tests>
{Scan src/test/ and list all existing test files}
</current_tests>

<contract_functions>
{Parse src/main.nr and extract all public/private functions}
</contract_functions>
</context>

## Your Task

Analyze test coverage for the Aztec Noir contract and identify gaps where tests are missing or incomplete.

**Why this matters**: Comprehensive test coverage ensures contract behavior is validated across all execution paths, preventing bugs and security issues in production.

**Expected output**:
- Coverage report: Which functions are tested, which are missing tests
- Gap analysis: Specific test scenarios that should exist but don't
- Actionable suggestions: Concrete test cases to add

## Process

First, analyze by quoting:
1. Quote the test patterns that should be present
2. Quote the functions that need coverage
3. Identify existing tests by scanning current test files

Then, generate coverage report:
1. Map each contract function to its test files
2. Identify untested functions
3. For tested functions, check if both happy path and negative cases exist
4. Suggest specific missing tests with clear descriptions

Use parallel tool execution: Read all test files simultaneously for speed.

<examples>
[Examples showing coverage analysis for different scenarios]
</examples>

## Success Criteria

- [ ] All contract functions mapped to test files
- [ ] Missing tests clearly identified
- [ ] Suggestions are specific and actionable
- [ ] Report shows coverage percentage
```
</created_command>

<reasoning>
Created following all best practices:
- Proper frontmatter with simple args
- Context/rules at top
- Clear task with motivation
- Explicit process with quote extraction
- Would add 3-5 examples for consistency
</reasoning>
</example>
</examples>

## Important Notes

- **Be comprehensive**: Include all relevant rules and templates in context
- **Be explicit**: Don't assume Claude knows project-specific patterns
- **Be positive**: Frame instructions as what to do, not what to avoid
- **Be structured**: Use XML tags consistently
- **Think parallel**: Prompt for simultaneous tool use when possible
- **Show examples**: 3-5 diverse, realistic examples in XML

Now, analyze and improve the command file at: $ARGUMENTS
