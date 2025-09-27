// BTT Tree Specification for PrivateVoting::constructor
// =======================================================
// PrivateVoting::constructor
// Initializes the contract with an admin and sets voting start block
//
// PrivateVoting::constructor
// |-- When admin is set
// |   |-- It should initialize admin address
// |   |-- It should set vote_ended to false
// |   `-- It should record active_at_block as current block
// `-- When initializer constraint prevents re-initialization
//     `-- It should revert on second invocation

use crate::{PrivateVoting, test::utils};

// ============ When admin is set ============

#[test]
unconstrained fn test_admin_is_set_initializes_admin_address() {
    // Branch: PrivateVoting::constructor -> When admin is set -> It should initialize admin address
    let (mut env, voting_contract_address, admin) = utils::setup();

    // TODO: Implement test logic
    // - Read admin from storage
    // - Assert admin matches deployment admin

    env.public_context_at(voting_contract_address, |context| {
        let current_admin = context.storage_read(PrivateVoting::storage_layout().admin.slot);
        assert_eq(current_admin, admin);
    });
}

#[test]
unconstrained fn test_admin_is_set_sets_vote_ended_to_false() {
    // Branch: PrivateVoting::constructor -> When admin is set -> It should set vote_ended to false
    let (mut env, voting_contract_address, _) = utils::setup();

    // TODO: Implement test logic
    // - Read vote_ended from storage
    // - Assert vote_ended is false

    env.public_context_at(voting_contract_address, |context| {
        let vote_ended = context.storage_read(PrivateVoting::storage_layout().vote_ended.slot);
        assert_eq(vote_ended, false);
    });
}

#[test]
unconstrained fn test_admin_is_set_records_active_at_block() {
    // Branch: PrivateVoting::constructor -> When admin is set -> It should record active_at_block as current block
    let (mut env, voting_contract_address, _) = utils::setup();

    // TODO: Implement test logic
    // - Read active_at_block from storage
    // - Assert active_at_block matches deployment block

    env.public_context_at(voting_contract_address, |context| {
        let active_at_block =
            context.storage_read(PrivateVoting::storage_layout().active_at_block.slot);
        assert(active_at_block > 0);
    });
}

// ============ When initializer constraint prevents re-initialization ============

#[test(should_fail_with = "Attempted to emit duplicate nullifier")]
unconstrained fn test_initializer_constraint_prevents_reinit_reverts() {
    // Branch: PrivateVoting::constructor -> When initializer constraint prevents re-initialization -> It should revert on second invocation
    let (env, voting_contract_address, admin) = utils::setup();

    // TODO: Call constructor again - should revert
    // - Attempt to call constructor a second time
    // - Should revert with initializer error

    env.call_public(admin, PrivateVoting::at(voting_contract_address).constructor(admin));
}