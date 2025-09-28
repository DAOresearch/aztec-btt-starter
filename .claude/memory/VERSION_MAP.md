# Aztec Version Path Registry

This document defines the canonical path structure for each supported Aztec version. Agents MUST validate version and use this map for all path lookups.

## Supported Versions

- `v2.0.2` ✅ (current)

## Version: v2.0.2

### Base Paths

```bash
MONOREPO_ROOT="$HOME/nargo/github.com/AztecProtocol/aztec-packages/v2.0.2"
CONTRACTS_ROOT="$MONOREPO_ROOT/noir-projects/noir-contracts/contracts"
```

### Directory Structure

#### 1. docs/ - Official Documentation Contracts (Tier 0)
**Path**: `$CONTRACTS_ROOT/docs/`
**Purpose**: Canonical reference maintained by Aztec team
**Contracts**:
- `docs_example_contract/` ⭐ **PRIMARY REFERENCE**
  - Location: `$CONTRACTS_ROOT/docs/docs_example_contract/src/main.nr`
  - LOC: 212
  - Demonstrates: ALL storage types, ALL attributes, custom notes
  - Use for: Authoritative patterns, syntax validation, import structure

#### 2. app/ - Production Application Contracts (Tiers 1-3)
**Path**: `$CONTRACTS_ROOT/app/`
**Purpose**: Real-world contract examples for pattern matching
**Count**: 18 contracts

**Tier 1 (Simple, 1-3 functions):**
- `escrow_contract/` (45 LOC)

**Tier 2 (Medium, 4-8 functions):**
- `private_voting_contract/` (81 LOC)
- `auth_contract/` (~200 LOC)
- `claim_contract/` (~150 LOC)
- `crowdfunding_contract/` (~180 LOC)
- `price_feed_contract/` (~120 LOC)
- `simple_token_contract/` (~200 LOC)

**Tier 3 (Complex, 9+ functions):**
- `token_contract/` (662 LOC) ⭐ **Full token standard**
- `amm_contract/` (~400 LOC)
- `app_subscription_contract/` (~250 LOC)
- `card_game_contract/` (~300 LOC)
- `lending_contract/` (~500 LOC)
- `nft_contract/` (~400 LOC)
- `orderbook_contract/` (~350 LOC)
- `private_token_contract/` (~300 LOC)
- `token_blacklist_contract/` (~250 LOC)
- `token_bridge_contract/` (~450 LOC)
- `uniswap_contract/` (~500 LOC)

**Full List** (alphabetical):
```
amm_contract
app_subscription_contract
auth_contract
card_game_contract
claim_contract
crowdfunding_contract
escrow_contract
lending_contract
nft_contract
orderbook_contract
price_feed_contract
private_token_contract
private_voting_contract
simple_token_contract
token_blacklist_contract
token_bridge_contract
token_contract
uniswap_contract
```

#### 3. protocol/ - Protocol-Level Contracts
**Path**: `$CONTRACTS_ROOT/protocol/`
**Purpose**: Core protocol infrastructure contracts
**Count**: 6 contracts
**Contracts**:
```
auth_registry_contract
contract_class_registry
contract_instance_registry
fee_juice_contract
multi_call_entrypoint_contract
router_contract
```

**Use Cases**:
- Registry pattern examples
- Cross-contract communication patterns
- Fee handling patterns

#### 4. account/ - Account Implementation Contracts
**Path**: `$CONTRACTS_ROOT/account/`
**Purpose**: Account abstraction implementations
**Count**: 6 contracts
**Contracts**:
```
ecdsa_k_account_contract
ecdsa_r_account_contract
schnorr_account_contract
schnorr_hardcoded_account_contract
schnorr_single_key_account_contract
simulated_account_contract
```

**Use Cases**:
- Authentication patterns
- Signature verification patterns
- Account entrypoint patterns

#### 5. test/ - Test Utility Contracts
**Path**: `$CONTRACTS_ROOT/test/`
**Purpose**: Testing infrastructure and edge cases
**Count**: 27 contracts
**Contracts**:
```
auth_wit_test_contract
avm_gadgets_test_contract
avm_initializer_test_contract
avm_test_contract
benchmarking_contract
child_contract
counter_contract
event_only_contract
import_test_contract
invalid_account_contract
no_constructor_contract
note_getter_contract
offchain_effect_contract
oracle_version_check_contract
parent_contract
pending_note_hashes_contract
public_immutable_contract
returning_tuple_contract
spam_contract
state_vars_contract
stateful_test_contract
static_child_contract
static_parent_contract
test_contract
test_log_contract
updatable_contract
updated_contract
```

**Use Cases**:
- Simple contract examples (counter_contract)
- Edge case patterns
- Testing patterns
- State variable examples (state_vars_contract)

#### 6. libs/ - Reusable Libraries
**Path**: `$CONTRACTS_ROOT/libs/`
**Purpose**: Shared library implementations
**Count**: 2 libraries
**Libraries**:
```
ecdsa_public_key_note
token_portal_content_hash_lib
```

**Use Cases**:
- Note implementation patterns
- Library structure examples

#### 7. fees/ - Fee-Related Contracts
**Path**: `$CONTRACTS_ROOT/fees/`
**Purpose**: Fee handling mechanisms

---

## Agent Path Mapping

### contract-matcher
**Needs access to**:
- `$CONTRACTS_ROOT/docs/docs_example_contract/` (always read first)
- `$CONTRACTS_ROOT/app/*` (all 18 contracts for similarity matching)

### pattern-finder
**Needs access to**:
- `$CONTRACTS_ROOT/docs/docs_example_contract/` (authoritative patterns)
- `$CONTRACTS_ROOT/app/*` (application patterns)
- `$CONTRACTS_ROOT/protocol/*` (protocol patterns)
- `$CONTRACTS_ROOT/account/*` (auth patterns)
- `$CONTRACTS_ROOT/libs/*` (library patterns)

### exemplar-selector
**Needs access to**:
- `$CONTRACTS_ROOT/docs/docs_example_contract/` (Tier 0)
- `$CONTRACTS_ROOT/app/escrow_contract/` (Tier 1)
- `$CONTRACTS_ROOT/app/private_voting_contract/` (Tier 2)
- `$CONTRACTS_ROOT/app/token_contract/` (Tier 3)

### contract-analyzer
**Needs access to**:
- `$CONTRACTS_ROOT/docs/docs_example_contract/` (reference for structure)
- User-provided contract path (to analyze)

### test-pattern-extractor
**Needs access to**:
- `$CONTRACTS_ROOT/app/private_voting_contract/src/test/` (Tier 2 tests)
- `$CONTRACTS_ROOT/app/token_contract/src/test/` (Tier 3 tests)
- `$CONTRACTS_ROOT/test/counter_contract/` (simple test examples)

### yaml-validator
**Needs access to**:
- `~/.claude/memory/YAML_SPEC.md` (schema reference)
- No monorepo access needed

---

## Version Validation

Before any agent executes, it MUST:

1. **Validate version parameter**:
   ```bash
   VERSION=$1  # e.g., "v2.0.2"
   if [ -z "$VERSION" ]; then
     echo "ERROR: Version parameter required"
     exit 1
   fi
   ```

2. **Check monorepo existence**:
   ```bash
   MONOREPO_ROOT="$HOME/nargo/github.com/AztecProtocol/aztec-packages/$VERSION"
   if [ ! -d "$MONOREPO_ROOT" ]; then
     echo "ERROR: Version $VERSION not found at $MONOREPO_ROOT"
     exit 1
   fi
   ```

3. **Verify critical paths**:
   ```bash
   CONTRACTS_ROOT="$MONOREPO_ROOT/noir-projects/noir-contracts/contracts"
   DOCS_CONTRACT="$CONTRACTS_ROOT/docs/docs_example_contract"

   if [ ! -d "$DOCS_CONTRACT" ]; then
     echo "ERROR: docs_example_contract not found for version $VERSION"
     exit 1
   fi
   ```

4. **Set environment variables**:
   ```bash
   export AZTEC_VERSION=$VERSION
   export AZTEC_MONOREPO=$MONOREPO_ROOT
   export AZTEC_CONTRACTS=$CONTRACTS_ROOT
   export AZTEC_DOCS=$CONTRACTS_ROOT/docs
   export AZTEC_APP=$CONTRACTS_ROOT/app
   export AZTEC_PROTOCOL=$CONTRACTS_ROOT/protocol
   export AZTEC_ACCOUNT=$CONTRACTS_ROOT/account
   export AZTEC_TEST=$CONTRACTS_ROOT/test
   export AZTEC_LIBS=$CONTRACTS_ROOT/libs
   ```

---

## Usage Example

```bash
# Agent receives version parameter
VERSION="v2.0.2"

# Validate and set paths
source validate_version.sh $VERSION

# Now use mapped paths
read $AZTEC_DOCS/docs_example_contract/src/main.nr
grep "pattern" $AZTEC_APP/*/src/main.nr
```

---

## Future Versions

When new versions are released (e.g., v2.1.0):

1. Map the directory structure for that version
2. Note any structural changes (new directories, moved contracts)
3. Update this document with version-specific paths
4. Update agents to handle version-specific differences

---

**Last Updated**: 2025-09-28
**Current Version**: v2.0.2