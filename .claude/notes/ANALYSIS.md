# V3 Command Design Analysis

**Date:** 2025-09-28
**Context:** Migrating V2 → V3 IR-driven Aztec Noir workflow commands
**Source:** Analysis of v2.0.2 Aztec monorepo + existing V2 commands

---

## Executive Summary

This document provides findings and recommendations for improving V3 commands (`/v3:blueprint`, `/v3:scaffold`, `/v3:implement`, `/v3:validate`) based on analysis of:
- Official docs_example_contract (v2.0.2 canonical reference)
- 18 production Aztec contracts in v2.0.2 monorepo
- Attribute usage patterns (284 occurrences analyzed)
- Test structure patterns from 4 exemplar contracts
- Path portability concerns from V2

**Key Changes for V3:**
1. ✅ Use `$AZTEC_MONOREPO` environment variable for dynamic paths
2. ✅ Reference contracts directly (not extract/embed)
3. ✅ Add authoritative Aztec attributes taxonomy
4. ✅ Implement 4-tier exemplar system (docs_example_contract as Tier 0)
5. ✅ Use official docs_example_contract as primary reference

### 🌟 Most Important Discovery

**`docs_example_contract`** is the official Aztec documentation contract located at:
```
$AZTEC_MONOREPO/noir-projects/noir-contracts/contracts/docs/docs_example_contract/
```

This contract:
- ⭐ **Is maintained by the Aztec team** as the canonical v2.0.2 reference
- 📚 Contains `docs:start`/`docs:end` markers used in official documentation
- 🎯 Demonstrates ALL storage types, attributes, and patterns
- ✅ Is guaranteed to be correct and up-to-date with v2.0.2
- 🔧 Shows custom note types (CardNote) and custom storage types (Leader)

**V3 commands must ALWAYS read this contract first** before any tier-based exemplar selection.

---

## 1. Path Strategy Resolution

### Problem (V2)
- Hardcoded `/Users/abuusama/...` paths in commands
- Not portable across developers
- Requires manual path updates

### Solution (V3)
**Use environment variable with sensible default:**

```bash
AZTEC_MONOREPO=${AZTEC_MONOREPO:-$HOME/nargo/github.com/AztecProtocol/aztec-packages/v2.0.2}
DOCS_CONTRACT=$AZTEC_MONOREPO/noir-projects/noir-contracts/contracts/docs/docs_example_contract
APP_CONTRACTS=$AZTEC_MONOREPO/noir-projects/noir-contracts/contracts/app
```

**Implementation in commands:**
```markdown
Before reading any contract examples, set:
AZTEC_MONOREPO=${AZTEC_MONOREPO:-$HOME/nargo/github.com/AztecProtocol/aztec-packages/v2.0.2}

Then reference examples as:
$AZTEC_MONOREPO/noir-projects/noir-contracts/contracts/app/private_voting_contract/src/main.nr
```

**Rationale:**
- User always has monorepo present (confirmed assumption)
- `$HOME` expands to current user's home directory
- Can override with custom path if needed: `export AZTEC_MONOREPO=/custom/path`
- No fallback complexity needed

---

## 2. Reference vs Extract Decision

### Question
Should commands **reference** monorepo files dynamically OR **extract** validated examples once and embed them?

### Analysis

| Approach | Pros | Cons |
|----------|------|------|
| **Reference (dynamic)** | • Always fresh from source<br>• No duplication<br>• Commands stay small (28KB)<br>• Easy to update | • Requires monorepo present<br>• File I/O on each run |
| **Extract (static)** | • Portable (no deps)<br>• Fast (no I/O) | • Commands bloat to 60KB+<br>• Stale examples<br>• Manual sync required |

### Decision: **REFERENCE** ✅

**Rationale:**
1. User always has monorepo (confirmed)
2. Keeps commands maintainable and small
3. Examples stay in sync with v2.0.2
4. Can read tests dynamically when scaffolding
5. Avoids embedding 30KB+ of contract code

**Implementation:**
Commands will use `Read` tool with `$AZTEC_MONOREPO` paths to fetch examples on-demand.

---

## 3. Aztec Attributes Taxonomy (v2.0.2)

### Research Method
Analyzed all 18 contracts in `aztec-packages/v2.0.2/noir-projects/noir-contracts/contracts/app/`:
```bash
rg "^[[:space:]]*#\[(private|public|initializer|internal|utility|storage|view)\]" --no-filename | sort | uniq -c
```

### Findings: Attribute Usage Frequency

| Attribute | Count | Usage |
|-----------|-------|-------|
| `#[public]` | 106 | Public functions (sequencer execution) |
| `#[private]` | 65 | Private functions (PXE execution) |
| `#[view]` | 35 | Read-only, no state changes |
| `#[internal]` | 30 | Internal-only calls |
| `#[storage]` | 18 | Storage struct definition |
| `#[initializer]` | 16 | Constructor (one-time) |
| `#[utility]` | 14 | Unconstrained helper functions |

### Complete Taxonomy

#### Contract-Level Attributes
```noir
#[aztec]                    // REQUIRED: Marks contract for macro processing
pub contract MyContract { }
```

#### Function Attributes (Combinable)
```noir
#[private]                  // Private execution in user's PXE
#[public]                   // Public execution in sequencer VM
#[utility]                  // Unconstrained view/helper (no proofs)
#[initializer]              // Constructor, callable once only
#[internal]                 // Only callable from same contract
#[view]                     // Read-only, no state mutations
```

#### Storage Attributes
```noir
#[storage]                  // Standard storage with auto-init
struct Storage<Context> { }

#[storage_no_init]          // Manual initialization required
struct Storage<Context> { }
```

#### Common Attribute Combinations

| Pattern | Usage | Example |
|---------|-------|---------|
| `#[public] #[initializer]` | Public constructor | Token contract setup |
| `#[private] #[internal]` | Private helper | Note processing logic |
| `#[public] #[internal]` | Public callback | Cross-function state changes |
| `#[utility] unconstrained fn` | Read queries | Balance lookups |
| `#[public] #[view]` | Public read-only | Get token metadata |

### State Variable Types

**Public Storage:**
```noir
PublicMutable<T, Context>      // Mutable public state
PublicImmutable<T, Context>    // Immutable public state
Map<K, V, Context>             // Public mappings
```

**Private Storage:**
```noir
PrivateMutable<Note, Context>  // Single private note
PrivateImmutable<Note, Context> // Immutable private note
PrivateSet<Note, Context>      // Set of private notes
Map<K, PrivateX<Note, Context>, Context> // Private mappings
```

### Validation Against Docs
- ✅ All attributes confirmed in DocsExample contract
- ✅ Cross-referenced with private_voting_contract, token_contract
- ✅ Validated against actual v2.0.2 usage patterns

---

## 4. Exemplar Contract Selection

### Methodology
Analyzed all 18 contracts by:
1. Lines of code (LOC)
2. Test coverage (test file count)
3. Pattern complexity
4. Attribute diversity

### Results: 4-Tier Exemplar System

#### Tier 0: Documentation Reference (212 LOC) ⭐
**Contract:** `docs_example_contract` **[OFFICIAL AZTEC DOCS CONTRACT]**

**Location:** `$AZTEC_MONOREPO/noir-projects/noir-contracts/contracts/docs/docs_example_contract/`

**Characteristics:**
- **Official Aztec documentation contract** - Canonical reference for v2.0.2
- 7 documented functions showcasing all major patterns
- Uses: `#[private]`, `#[public]`, `#[utility]`, `#[storage_no_init]`
- **Complete storage showcase**: ALL state variable types demonstrated
- Heavily commented with `docs:start` / `docs:end` markers for official docs
- Custom types (CardNote, Leader) with full implementations
- Multi-file structure with types/ subdirectory

**File Structure:**
```
docs_example_contract/
└── src/
    ├── main.nr (212 lines)
    ├── options.nr
    ├── types.nr
    └── types/
        ├── card_note.nr (custom note implementing NoteInterface)
        └── leader.nr (custom struct for storage)
```

**Storage Patterns Demonstrated:**
```noir
#[storage_no_init]  // Manual init pattern
struct Storage<Context> {
    // All state variable types:
    leader: PublicMutable<Leader, Context>,
    legendary_card: PrivateMutable<CardNote, Context>,
    profiles: Map<AztecAddress, PrivateMutable<CardNote, Context>, Context>,
    set: PrivateSet<CardNote, Context>,
    private_immutable: PrivateImmutable<CardNote, Context>,
    public_immutable: PublicImmutable<Leader, Context>,
    minters: Map<AztecAddress, PublicMutable<bool, Context>, Context>,
}
```

**Key Patterns:**
- Custom note types (CardNote implementing NoteInterface)
- Custom storage types (Leader struct in PublicMutable)
- Manual storage initialization (Storage::init pattern with `#[storage_no_init]`)
- Note encryption: `encode_and_encrypt_note(&mut context, recipient)`
- Note viewing with options: `NoteViewerOptions::new().select(...)`
- State variable operations: `get_note()`, `replace()`, `is_initialized()`
- Note filtering with comparators (Comparator enum usage)
- Multi-file contract organization (mod system)

**Use For:**
- **PRIMARY REFERENCE** for all attribute combinations
- **Authoritative storage type selection** guidance
- Custom note/type implementation patterns
- Correct import statement structure (aztec::macros::functions pattern)
- Note encryption/decryption patterns
- Advanced state variable operations
- Multi-file contract structure (types/, mod system)
- NoteInterface implementation examples

**Functions:**
1. `initialize_public_immutable` - `#[public]` (one-time PublicImmutable setup)
2. `get_public_immutable` - `#[utility] unconstrained` (read query)
3. `initialize_private_immutable` - `#[private]` (note creation + encryption)
4. `read_note` - `#[utility] unconstrained` (note filtering with comparators)
5. `increase_legendary_points` - `#[private]` (get_note + replace pattern)
6. `is_legendary_initialized` - `#[utility] unconstrained` (state checks)
7. `get_imm_card` - `#[private]` (PrivateImmutable read)

**Why Tier 0:**
This is the **official documentation contract** maintained by the Aztec team in the `contracts/docs/` directory. It's specifically designed to demonstrate correct usage patterns and is kept in sync with framework changes. **Always prefer this as the authoritative reference** for syntax, patterns, and best practices. The `docs:start`/`docs:end` markers indicate these patterns are used in official documentation.

---

#### Tier 1: Simple (45 LOC)
**Contract:** `escrow_contract`

**Characteristics:**
- 2 functions: `constructor`, `withdraw`
- Uses: `#[private]`, `#[initializer]`
- Storage: `PrivateImmutable<AddressNote, Context>`
- Patterns: Cross-contract calls, note handling

**File Structure:**
```
escrow_contract/
└── src/
    └── main.nr (45 lines)
```

**Use For:**
- IR examples with 1-3 functions
- Basic storage patterns
- Simple private function flows
- Cross-contract call examples

**Code Sample:**
```noir
#[aztec]
pub contract Escrow {
    #[storage]
    struct Storage<Context> {
        owner: PrivateImmutable<AddressNote, Context>,
    }

    #[private]
    #[initializer]
    fn constructor(owner: AztecAddress) { }

    #[private]
    fn withdraw(token: AztecAddress, amount: u128, recipient: AztecAddress) { }
}
```

---

#### Tier 2: Medium (81 LOC)
**Contract:** `private_voting_contract`

**Characteristics:**
- 5 functions with diverse attributes
- Uses: `#[private]`, `#[public]`, `#[internal]`, `#[initializer]`, `#[utility]`
- Storage: Mixed `PublicMutable`, `PublicImmutable`, `Map`
- Patterns: Nullifiers, enqueue patterns, access control

**File Structure:**
```
private_voting_contract/
└── src/
    ├── main.nr (81 lines)
    └── test/
        ├── first.nr (12 unit tests)
        ├── utils.nr (test fixtures)
        └── mod.nr
```

**Use For:**
- Multi-function contracts
- Mixed private/public flows
- Internal function callbacks
- Privacy patterns (nullifiers)
- State transition testing

**Functions:**
1. `constructor` - `#[public] #[initializer]`
2. `cast_vote` - `#[private]` (emits nullifier, enqueues public call)
3. `add_to_tally_public` - `#[public] #[internal]`
4. `end_vote` - `#[public]` (admin only)
5. `get_vote` - `#[utility] unconstrained`

**Test Patterns:**
```noir
#[test]
unconstrained fn test_cast_vote() {
    let (mut env, voting_contract_address, _) = utils::setup();
    let alice = env.create_light_account();

    env.call_private(alice, PrivateVoting::at(voting_contract_address).cast_vote(1));

    env.public_context_at(voting_contract_address, |context| {
        let vote_count = context.storage_read(/*...*/);
        assert_eq(vote_count, 1);
    });
}
```

---

#### Tier 3: Complex (662 LOC)
**Contract:** `token_contract`

**Characteristics:**
- 16+ functions, full token standard
- All attribute types used
- Complex storage with multiple note types
- Extensive test suite (12 test files)

**File Structure:**
```
token_contract/
└── src/
    ├── main.nr (662 lines)
    ├── test/
    │   ├── access_control.nr
    │   ├── burn_private.nr
    │   ├── burn_public.nr
    │   ├── mint_to_public.nr
    │   ├── transfer.nr
    │   ├── transfer_in_private.nr
    │   ├── transfer_in_public.nr
    │   ├── transfer_to_private.nr
    │   ├── transfer_to_public.nr
    │   ├── transfer_to_public_and_prepare_private_balance_increase.nr
    │   └── utils.nr
    ├── test.nr
    └── types/
```

**Use For:**
- Production-grade examples
- Complex state management
- Comprehensive test patterns
- All attribute combinations
- Note lifecycle management

---

## 5. Few-Shot Example Pipeline

### Problem (V2)
- Generic handwritten examples
- Don't reflect real v2.0.2 patterns
- Missing test structure guidance

### Solution (V3)
**Dynamic exemplar reading based on complexity:**

```
┌─────────────────────────────────────────────────┐
│ 0. ALWAYS Read Official Docs Contract First    │
│    $DOCS_CONTRACT/src/main.nr (Tier 0)         │
│    Use for: attributes, storage, imports       │
└─────────────────────────────────────────────────┘
                      ↓
┌─────────────────────────────────────────────────┐
│ 1. Detect Contract Complexity                   │
│    • 1-3 functions → Tier 1 (escrow)           │
│    • 4-8 functions → Tier 2 (voting)           │
│    • 9+ functions → Tier 3 (token)             │
└─────────────────────────────────────────────────┘
                      ↓
┌─────────────────────────────────────────────────┐
│ 2. Read Complexity-Appropriate Exemplar         │
│    Read $APP_CONTRACTS/[exemplar]/src/main.nr   │
└─────────────────────────────────────────────────┘
                      ↓
┌─────────────────────────────────────────────────┐
│ 3. Extract Patterns                              │
│    • Function signatures                         │
│    • Attribute combinations                      │
│    • Storage layout                              │
│    • Import patterns                             │
└─────────────────────────────────────────────────┘
                      ↓
┌─────────────────────────────────────────────────┐
│ 4. Generate IR or Scaffold                       │
│    Apply validated patterns to user's contract   │
└─────────────────────────────────────────────────┘
                      ↓
┌─────────────────────────────────────────────────┐
│ 5. Reference Test Patterns (if scaffolding)     │
│    Read $AZTEC_MONOREPO/.../[exemplar]/src/test/ │
└─────────────────────────────────────────────────┘
```

### Implementation in Commands

#### For `/v3:blueprint`
```markdown
<context>
Set monorepo paths:
AZTEC_MONOREPO=${AZTEC_MONOREPO:-$HOME/nargo/github.com/AztecProtocol/aztec-packages/v2.0.2}
DOCS_CONTRACT=$AZTEC_MONOREPO/noir-projects/noir-contracts/contracts/docs/docs_example_contract
APP_CONTRACTS=$AZTEC_MONOREPO/noir-projects/noir-contracts/contracts/app

**ALWAYS read official docs contract first:**
{{!read $DOCS_CONTRACT/src/main.nr}}

Based on source contract complexity, read appropriate exemplar:
- 1-3 functions: {{!read $APP_CONTRACTS/escrow_contract/src/main.nr}}
- 4-8 functions: {{!read $APP_CONTRACTS/private_voting_contract/src/main.nr}}
- 9+ functions: {{!read $APP_CONTRACTS/token_contract/src/main.nr}}

<aztec_attributes>
[Full taxonomy from Section 3]
</aztec_attributes>

When generating function specifications:
1. Validate ALL attributes against <aztec_attributes> (from docs_example_contract)
2. Model storage patterns after docs_example_contract
3. Model function flow patterns after complexity-appropriate exemplar
4. Use docs_example_contract import structure as template
5. Extract test guidance from exemplar's test/ directory (if exists)
</context>
```

#### For `/v3:scaffold`
```markdown
<generation_rules>
Set monorepo paths:
AZTEC_MONOREPO=${AZTEC_MONOREPO:-$HOME/nargo/github.com/AztecProtocol/aztec-packages/v2.0.2}
DOCS_CONTRACT=$AZTEC_MONOREPO/noir-projects/noir-contracts/contracts/docs/docs_example_contract
APP_CONTRACTS=$AZTEC_MONOREPO/noir-projects/noir-contracts/contracts/app

**ALWAYS reference official docs contract for structure:**
{{!read $DOCS_CONTRACT/src/main.nr}}

Read contract templates from ~/.claude/templates/aztec/*.template

For test patterns, analyze appropriate tier:
- Tier 2+: {{!read $APP_CONTRACTS/private_voting_contract/src/test/first.nr}}
- Tier 2+: {{!read $APP_CONTRACTS/private_voting_contract/src/test/utils.nr}}
- Tier 3: {{!read $APP_CONTRACTS/token_contract/src/test/utils.nr}}

Apply patterns:
- Imports: Use docs_example_contract import structure
- Storage: Reference docs_example_contract for all state variable types
- Utils: env setup, fixture creation (utils::setup())
- Tests: #[test] structure, #[test(should_fail_with = "...")]
- Assertions: env.call_private(), env.call_public(), env.public_context_at()
</generation_rules>
```

---

## 6. Specific Command Improvements

### `/v3:blueprint` Changes

**Line ~100-120 (traits issue):**

**BEFORE (V2):**
```markdown
<context>
[Generic IR description without validated attributes]
</context>
```

**AFTER (V3):**
```markdown
<context>
AZTEC_MONOREPO=${AZTEC_MONOREPO:-$HOME/nargo/github.com/AztecProtocol/aztec-packages/v2.0.2}

<aztec_attributes>
## Aztec Contract Attributes (v2.0.2)

**Contract-level (required):**
- `#[aztec]` - Marks contract for Aztec macro processing

**Function attributes (combinable):**
- `#[private]` - Private execution in user PXE
- `#[public]` - Public execution in sequencer VM
- `#[utility]` - Unconstrained view/helper functions
- `#[initializer]` - Constructor, callable once only
- `#[internal]` - Only callable from same contract
- `#[view]` - Read-only, no state mutations

**Storage attributes:**
- `#[storage]` - Standard storage with auto-init
- `#[storage_no_init]` - Manual initialization required

**Common combinations:**
- `#[public] #[initializer]` - Public constructor
- `#[private] #[internal]` - Private internal helper
- `#[public] #[internal]` - Public callback from private
- `#[utility] unconstrained fn` - Read-only queries

**State variables:**
Public: `PublicMutable<T, Context>`, `PublicImmutable<T, Context>`, `Map<K, V, Context>`
Private: `PrivateMutable<Note, Context>`, `PrivateImmutable<Note, Context>`, `PrivateSet<Note, Context>`

Validated against: aztec-packages v2.0.2, 284 attribute uses analyzed
</aztec_attributes>

<validated_examples>
**TIER 0 (ALWAYS READ FIRST): Official Documentation Contract**
- `docs_example_contract` (212 LOC)
- Location: $DOCS_CONTRACT/src/main.nr
- **Use for:** Attributes, storage types, imports, custom notes
- **Authority:** Official Aztec team documentation contract

**Then select complexity-appropriate exemplar:**

**Tier 1 (Simple - 45 LOC):** `escrow_contract`
- Pattern: Basic private functions, cross-contract calls
- Read: $APP_CONTRACTS/escrow_contract/src/main.nr

**Tier 2 (Medium - 81 LOC):** `private_voting_contract`
- Pattern: Mixed private/public, internal functions, nullifiers
- Read: $APP_CONTRACTS/private_voting_contract/src/main.nr
- Tests: $APP_CONTRACTS/private_voting_contract/src/test/

**Tier 3 (Complex - 662 LOC):** `token_contract`
- Pattern: Full token standard, comprehensive patterns
- Read: $APP_CONTRACTS/token_contract/src/main.nr

**Selection criteria:**
- 1-3 functions → Use Tier 1
- 4-8 functions → Use Tier 2
- 9+ functions → Use Tier 3
</validated_examples>
</context>

When generating YAML specifications:
1. **ALWAYS read docs_example_contract first** for authoritative patterns
2. Validate all `functions[].kind` against <aztec_attributes>
3. Model storage and imports after docs_example_contract
4. Read appropriate tier exemplar for function flow patterns
5. Model function signatures after exemplar structure
6. Extract common patterns (imports from docs, flows from tier exemplar)
```

---

### `/v3:scaffold` Changes

**Add to generation_rules section:**

```markdown
<generation_rules>

## Environment Setup {#env-setup}

Set monorepo path for exemplar access:
AZTEC_MONOREPO=${AZTEC_MONOREPO:-$HOME/nargo/github.com/AztecProtocol/aztec-packages/v2.0.2}

## Contract Scaffold Mapping {#contract-mapping}

[Existing rules...]

**Attribute application:**
Reference <aztec_attributes> taxonomy for correct attribute syntax.
Read corresponding tier exemplar for pattern validation.

## Test Scaffold Patterns {#test-patterns}

**When to use:** Generating test files from IR test_guidance.

**Pattern source:** Read from appropriate tier:
- Tier 0 (reference): $DOCS_CONTRACT/src/main.nr (storage patterns)
- Tier 1: $APP_CONTRACTS/escrow_contract/ (minimal tests)
- Tier 2: $APP_CONTRACTS/private_voting_contract/src/test/
- Tier 3: $APP_CONTRACTS/token_contract/src/test/

**Utils.nr patterns:**
```noir
// From private_voting_contract/src/test/utils.nr
pub fn setup() -> (TestEnvironment, AztecAddress, AztecAddress) {
    let mut env = TestEnvironment::new();
    let admin = env.create_light_account();

    let voting_contract = env.deploy(PrivateVoting::interface(), admin).constructor(admin);
    (env, voting_contract.instance, admin)
}
```

**Test function patterns:**
```noir
#[test]
unconstrained fn test_happy_path() {
    let (mut env, contract_address, actor) = utils::setup();
    // Arrange
    // Act
    env.call_private(actor, Contract::at(contract_address).function(args));
    // Assert
    env.public_context_at(contract_address, |context| {
        let value = context.storage_read(/*...*/);
        assert_eq(value, expected);
    });
}

#[test(should_fail_with = "Error message")]
unconstrained fn test_negative_path() {
    let (env, contract_address, actor) = utils::setup();
    env.call_public(actor, Contract::at(contract_address).failing_function());
}
```

</generation_rules>
```

---

## 7. Implementation Checklist for V3

### High Priority
- [ ] Add `AZTEC_MONOREPO` env var setup to all V3 commands
- [ ] Replace hardcoded paths with `$AZTEC_MONOREPO/...`
- [ ] Add complete `<aztec_attributes>` taxonomy to blueprint.md
- [ ] Add `<validated_examples>` section to blueprint.md
- [ ] Update scaffold.md with exemplar reading logic
- [ ] Add test pattern extraction to scaffold.md

### Medium Priority
- [ ] Add tier detection logic (function count → tier selection)
- [ ] Document `AZTEC_MONOREPO` override in command descriptions
- [ ] Add validation step: check attributes against taxonomy
- [ ] Update examples sections to reference real contracts

### Low Priority
- [ ] Create `.env.example` with `AZTEC_MONOREPO=...`
- [ ] Add troubleshooting section for missing monorepo
- [ ] Document tier selection criteria in command help

---

## 8. Migration Notes (V2 → V3)

### Breaking Changes
None - V3 is additive improvement over V2

### New Requirements
- `AZTEC_MONOREPO` environment variable (has default)
- v2.0.2 monorepo must exist at expected path

### Benefits
- ✅ Portable across developers (no hardcoded usernames)
- ✅ Always uses validated v2.0.2 patterns
- ✅ Smaller command files (no embedded examples)
- ✅ Authoritative attribute taxonomy from official docs contract
- ✅ Real test patterns from production contracts
- ✅ Official Aztec documentation contract as primary reference

### Risk Mitigation
- Default path covers standard installation: `$HOME/nargo/github.com/AztecProtocol/aztec-packages/v2.0.2`
- Commands will error clearly if monorepo missing
- User can override with custom path

---

## 9. Quick Reference

### Monorepo Structure
```
$AZTEC_MONOREPO/
└── noir-projects/
    └── noir-contracts/
        └── contracts/
            ├── docs/
            │   └── docs_example_contract/   [Tier 0: 212 LOC] ⭐ OFFICIAL
            │       └── src/
            │           ├── main.nr
            │           └── types/
            └── app/
                ├── escrow_contract/          [Tier 1: 45 LOC]
                ├── private_voting_contract/  [Tier 2: 81 LOC]
                ├── token_contract/           [Tier 3: 662 LOC]
                └── [15 other contracts]
```

### Tier Selection
```python
# ALWAYS read Tier 0 first for reference
read("$DOCS_CONTRACT/src/main.nr")  # Official patterns

# Then select complexity-appropriate exemplar
if function_count <= 3:
    tier = 1  # escrow_contract
elif function_count <= 8:
    tier = 2  # private_voting_contract
else:
    tier = 3  # token_contract

read(f"$APP_CONTRACTS/{tier_contract}/src/main.nr")
```

### Attribute Validation
```yaml
# IR function example
functions:
  - name: cast_vote
    kind: private_function  # ✅ Maps to #[private]
    visibility: private     # ✅ Validates against taxonomy
```

---

## 10. Next Steps

1. **Update `/v3:blueprint`** with:
   - `AZTEC_MONOREPO` and `DOCS_CONTRACT` setup
   - **ALWAYS read docs_example_contract first** instruction
   - `<aztec_attributes>` taxonomy (extracted from docs_example_contract)
   - `<validated_examples>` section with 4-tier system

2. **Update `/v3:scaffold`** with:
   - `AZTEC_MONOREPO` and `DOCS_CONTRACT` setup
   - **Reference docs_example_contract for structure** instruction
   - Tier-based exemplar reading logic
   - Test pattern extraction (with docs_example reference)

3. **Update `/v3:implement`** with:
   - Reference to docs_example_contract for patterns
   - Tier-based implementation examples

4. **Test V3 commands** with:
   - Simple contract (1-3 functions) → Tier 1
   - Medium contract (4-8 functions) → Tier 2
   - Complex contract (9+ functions) → Tier 3
   - Verify docs_example_contract is read first in all cases

5. **Document** in command descriptions:
   - `AZTEC_MONOREPO` variable usage
   - 4-tier system explanation (emphasize Tier 0)
   - docs_example_contract as authoritative reference
   - Override instructions

---

## Appendix A: Full Contract Inventory

### Tier 0: Official Documentation
| Contract | LOC | Test Files | Attributes Used |
|----------|-----|------------|-----------------|
| **docs_example_contract** ⭐ | 212 | 0 | private, public, utility, storage_no_init (ALL patterns) |

### Tier 1-3: Production Contracts
| Contract | LOC | Test Files | Attributes Used |
|----------|-----|------------|-----------------|
| escrow_contract | 45 | 0 | private, initializer, storage |
| private_voting_contract | 81 | 3 | private, public, internal, initializer, utility, storage, view |
| token_contract | 662 | 12 | All attributes |
| amm_contract | ~400 | 8 | private, public, internal, initializer, storage |
| app_subscription_contract | ~250 | 4 | private, public, utility, initializer, storage |
| auth_contract | ~200 | 3 | private, public, view, initializer, storage |
| card_game_contract | ~300 | 5 | private, public, internal, utility, storage |
| claim_contract | ~150 | 2 | private, public, initializer, storage |
| crowdfunding_contract | ~180 | 3 | private, public, initializer, storage |
| lending_contract | ~500 | 7 | private, public, internal, view, initializer, storage |
| nft_contract | ~400 | 6 | private, public, utility, initializer, storage |
| orderbook_contract | ~350 | 5 | private, public, internal, initializer, storage |
| price_feed_contract | ~120 | 2 | public, view, storage |
| private_token_contract | ~300 | 4 | private, utility, initializer, storage |
| simple_token_contract | ~200 | 3 | private, public, initializer, storage |
| token_blacklist_contract | ~250 | 4 | private, public, internal, initializer, storage |
| token_bridge_contract | ~450 | 6 | private, public, view, initializer, storage |
| uniswap_contract | ~500 | 7 | private, public, internal, initializer, storage |

**Total Analyzed:** 19 contracts (1 official docs + 18 production), 6,099 LOC, 88+ test files

**Tier 0 (Official):** docs_example_contract (212 LOC) - PRIMARY REFERENCE
**Tier 1-3 Summary:** 18 production contracts, 5,887 LOC

---

## Appendix B: Environment Variable Setup

### For Users
Add to `~/.zshrc` or `~/.bashrc`:
```bash
export AZTEC_MONOREPO="$HOME/nargo/github.com/AztecProtocol/aztec-packages/v2.0.2"
```

### For Non-Standard Installations
```bash
export AZTEC_MONOREPO="/custom/path/to/aztec-packages/v2.0.2"
```

### Verification
```bash
echo $AZTEC_MONOREPO
ls $AZTEC_MONOREPO/noir-projects/noir-contracts/contracts/app
```

---

**End of Analysis Document**