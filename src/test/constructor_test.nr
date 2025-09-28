// BTT Tree Specification for PrivateVoting::constructor
// =======================================================
// PrivateVoting::constructor
// |-- When valid admin address is provided
// |   |-- It should initialize admin successfully
// |   |-- It should initialize vote_ended to false
// |   `-- It should set active_at_block to current block number
// `-- When attempting double initialization
//     `-- It should prevent re-initialization with #[initializer] attribute

use crate::{PrivateVoting, test::utils};
use dep::aztec::protocol_types::traits::ToField;

// ============ When valid admin address is provided ============

#[test]
unconstrained fn test_valid_admin_initializes_admin_successfully() {
    // Branch: PrivateVoting::constructor -> Valid admin provided -> Initialize admin
    let (mut env, private_voting_contract_address, admin) = utils::setup();

    env.public_context_at(private_voting_contract_address, |context| {
        let stored_admin = context.storage_read(PrivateVoting::storage_layout().admin.slot);
        assert_eq(stored_admin, admin.to_field());
    });
}

#[test]
unconstrained fn test_valid_admin_initializes_vote_ended_to_false() {
    // Branch: PrivateVoting::constructor -> Valid admin provided -> Initialize vote_ended
    let (mut env, private_voting_contract_address, admin) = utils::setup();

    env.public_context_at(private_voting_contract_address, |context| {
        let vote_ended = context.storage_read(PrivateVoting::storage_layout().vote_ended.slot);
        assert_eq(vote_ended, Field::from(0));
    });
}

#[test]
unconstrained fn test_valid_admin_sets_active_at_block() {
    // Branch: PrivateVoting::constructor -> Valid admin provided -> Set active_at_block
    let (mut env, private_voting_contract_address, admin) = utils::setup();

    env.public_context_at(private_voting_contract_address, |context| {
        let active_at_block = context.storage_read(PrivateVoting::storage_layout().active_at_block.slot);
        assert(active_at_block != Field::from(0));
    });
}

// ============ When attempting double initialization ============

#[test(should_fail_with = "Attempted to emit duplicate nullifier")]
unconstrained fn test_double_initialization_prevented_reverts() {
    // Branch: PrivateVoting::constructor -> Double initialization -> Should prevent
    let (mut env, private_voting_contract_address, admin) = utils::setup();

    env.call_public(admin, PrivateVoting::at(private_voting_contract_address).constructor(admin));
}