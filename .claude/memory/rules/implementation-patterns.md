# Implementation Patterns

Authoritative patterns for filling TODOs in Aztec Noir contract test scaffolds.

---

## Shared Setup Helper {#shared-setup}

**When to use:** Initialize tests with a fresh `TestEnvironment`, create any prerequisite accounts, and deploy the contract under test using constructor inputs derived from IR metadata.

**Correct Example:**
```noir
use dep::aztec::{
    protocol_types::address::AztecAddress, test::helpers::test_environment::TestEnvironment,
};

use crate::TokenContract;

pub unconstrained fn setup() -> (TestEnvironment, AztecAddress, AztecAddress, AztecAddress) {
    let mut env = TestEnvironment::new();

    let admin = env.create_light_account();
    let treasury = env.create_light_account();

    let initializer_call_interface =
        TokenContract::interface().constructor(admin, treasury, Field::from(1_000_000));
    let token_contract_address = env
        .deploy("TokenContract")
        .with_public_initializer(admin, initializer_call_interface);

    (env, token_contract_address, admin, treasury)
}
```

**Wrong Example:**
```noir
pub unconstrained fn setup() -> (TestEnvironment, AztecAddress) {
    let mut env = TestEnvironment::new();
    let contract_address = env.deploy_self("TokenContract");
    (env, contract_address)
}
```

**Validation:**
- [ ] Uses `TestEnvironment::new()` and allocates required accounts with `env.create_light_account()` (never `create_account`, `create_user`, or fabricated addresses).
- [ ] Configures the initializer call interface using the actual constructor signature (include all IR-defined parameters in order).
- [ ] Deploys via `env.deploy("<Contract>")` and chains `.with_public_initializer(<caller>, initializer_call_interface)` when the contract exposes an initializer.
- [ ] Returns a tuple containing the environment, contract address (named per `test-naming-conventions.md#contract-address-vars`), and any additional actors that downstream tests rely on.

---

## Storage Read (Public Field) {#storage-public-field}

**When to use:** Verifying a public storage field was written to an expected value after a public call.

**Correct Example:**
```noir
env.public_context_at(voting_contract_address, |context| {
    let vote_ended = context.storage_read(PrivateVoting::storage_layout().vote_ended.slot);
    assert_eq(vote_ended, true);
});
```

**Wrong Example:**
```noir
env.public_context_at(voting_contract_address, |context| {
    let vote_ended = context.storage_read("vote_ended");
    assert(vote_ended);
});
```

**Validation:**
- [ ] Uses `Contract::storage_layout().field.slot` access (no string keys).
- [ ] Wraps read inside `env.public_context_at(contract_address, |context| { ... })`.
- [ ] Performs an explicit assertion (`assert_eq`, `assert`) on the read value.

---

## Storage Read (Map) {#storage-map}

**When to use:** Inspecting a map entry (e.g., candidate vote tally) after state-changing calls.

**Correct Example:**
```noir
use dep::aztec::protocol_types::storage::map::derive_storage_slot_in_map;

env.public_context_at(voting_contract_address, |context| {
    let slot = derive_storage_slot_in_map(
        PrivateVoting::storage_layout().tally.slot,
        candidate,
    );
    let vote_count = context.storage_read(slot);
    assert_eq(vote_count, 2);
});
```

**Wrong Example:**
```noir
env.public_context_at(voting_contract_address, |context| {
    let vote_count = context.storage_read(PrivateVoting::storage_layout().tally.slot);
    assert_eq(vote_count, 2);
});
```

**Validation:**
- [ ] Imports `derive_storage_slot_in_map` when reading maps.
- [ ] Computes a slot by combining the map base slot and key.
- [ ] Reads the derived slot and asserts the expected value.
- [ ] Never reads the base map slot directly.

---

## Public Function Call {#call-public}

**When to use:** Executing a public Aztec contract function and verifying its effects.

**Correct Example:**
```noir
env.call_public(admin, PrivateVoting::at(voting_contract_address).end_vote());
```

**Wrong Example:**
```noir
PrivateVoting::end_vote();
```

**Validation:**
- [ ] Uses `env.call_public(caller, Contract::at(address).function(args))`.
- [ ] Supplies the correct caller (often admin from `setup()`), not a literal `AztecAddress::default()`.
- [ ] Does not attempt to call the function statically without routing through `env`.

---

## Private Function Call {#call-private}

**When to use:** Triggering private execution paths that enqueue public calls or nullifiers.

**Correct Example:**
```noir
let voter = env.create_light_account();
env.call_private(voter, PrivateVoting::at(voting_contract_address).cast_vote(candidate));
```

**Wrong Example:**
```noir
env.call_public(voter, PrivateVoting::at(voting_contract_address).cast_vote(candidate));
```

**Validation:**
- [ ] Uses `env.call_private` with a caller created via the TestEnvironment.
- [ ] Avoids calling private functions through `call_public` or direct invocation.
- [ ] Allocates separate accounts for each distinct caller when scenarios require multiple identities (see `#multi-account`).

---

## Multi-Account Scenario {#multi-account}

**When to use:** Tests involving more than one participant (e.g., multiple voters, non-admin actors).

**Correct Example:**
```noir
let (mut env, voting_contract_address, _) = utils::setup();
let alice = env.create_light_account();
let bob = env.create_light_account();

let candidate = 101;
env.call_private(alice, PrivateVoting::at(voting_contract_address).cast_vote(candidate));
env.call_private(bob, PrivateVoting::at(voting_contract_address).cast_vote(candidate));
```

**Wrong Example:**
```noir
let (mut env, voting_contract_address, _) = utils::setup();
let alice = AztecAddress::from_field(1);
let bob = alice;
```

**Validation:**
- [ ] Creates each participant through `env.create_light_account()` (never fabricated addresses).
- [ ] Reuses admin from `setup()` when the scenario requires privileged access; creates separate accounts for other actors.
- [ ] Does not reuse the same account when distinct actors are expected.

---

## Revert Test Pattern {#revert-tests}

**When to use:** Validating that a function call fails with a specific message or framework error.

**Correct Example:**
```noir
#[test(should_fail_with = "Only admin can end votes")]
unconstrained fn test_non_admin_caller_reverts() {
    let (mut env, voting_contract_address, _) = utils::setup();
    let alice = env.create_light_account();

    env.call_public(alice, PrivateVoting::at(voting_contract_address).end_vote());
}
```

**Wrong Example:**
```noir
#[test]
unconstrained fn test_non_admin_caller_reverts() {
    let (mut env, voting_contract_address, _) = utils::setup();
    let alice = env.create_light_account();

    env.call_public(alice, PrivateVoting::at(voting_contract_address).end_vote());
    assert(false, "Only admin can end votes");
}
```

**Validation:**
- [ ] Uses `#[test(should_fail_with = "...")]` attribute with the exact error string.
- [ ] Body does not include additional assertions after the failing call.
- [ ] Error message sourced via strategies in `error-message-discovery.md`.

---

## Variable Mutability {#variable-mutability}

**When to use:** Determining whether the environment binding must be mutable.

**Correct Example:**
```noir
let (mut env, voting_contract_address, admin) = utils::setup();
env.call_public(admin, PrivateVoting::at(voting_contract_address).end_vote());
```

**Wrong Example:**
```noir
let (env, voting_contract_address, admin) = utils::setup();
env.call_public(admin, PrivateVoting::at(voting_contract_address).end_vote());
```

**Validation:**
- [ ] Bind `env` as `mut` whenever calling any TestEnvironment method (`call_public`, `call_private`, `public_context_at`, `create_light_account`).
- [ ] Immutable `env` bindings are only acceptable when no method calls are made (e.g., tests that immediately revert via attribute-driven failure).

---

## Nullifier Enforcement {#nullifier}

**When to use:** Checking duplicate-private-call prevention via nullifiers.

**Correct Example:**
```noir
let (mut env, voting_contract_address, _) = utils::setup();
let voter = env.create_light_account();
let candidate = 101;

env.call_private(voter, PrivateVoting::at(voting_contract_address).cast_vote(candidate));
env.call_private(voter, PrivateVoting::at(voting_contract_address).cast_vote(candidate));
```

**Wrong Example:**
```noir
let (mut env, voting_contract_address, _) = utils::setup();
let voter = env.create_light_account();
let candidate = 101;

try {
    env.call_private(voter, PrivateVoting::at(voting_contract_address).cast_vote(candidate));
} catch (_) {}
```

**Validation:**
- [ ] Executes the same private call twice to trigger nullifier collision.
- [ ] Relies on `should_fail_with = "already exists"` (or relevant framework message) rather than manual try/catch.
- [ ] Does not swallow failures; the attribute handles assertion.

---

**See also:**
- Naming rules in `test-naming-conventions.md` for function and variable naming.
- Template guidance in `scaffolding-templates.md` for placing TODOs before applying these patterns.
