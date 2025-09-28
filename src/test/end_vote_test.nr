// BTT Tree Specification for PrivateVoting::end_vote
// =======================================================
// PrivateVoting::end_vote
// |-- When admin ends voting
// |   |-- It should successfully end voting
// |   |-- It should set vote_ended flag to true
// |   `-- It should allow multiple calls (idempotent)
// `-- When non-admin attempts to end voting
//     `-- It should fail with "Only admin can end votes"

use crate::{PrivateVoting, test::utils};

// ============ When admin ends voting ============

#[test]
unconstrained fn test_admin_ends_voting_successfully() {
    // Branch: PrivateVoting::end_vote -> Admin ends -> Success
    let (mut env, private_voting_contract_address, admin) = utils::setup();

    env.call_public(admin, PrivateVoting::at(private_voting_contract_address).end_vote());
}

#[test]
unconstrained fn test_admin_ends_voting_sets_flag_to_true() {
    // Branch: PrivateVoting::end_vote -> Admin ends -> Set vote_ended flag
    let (mut env, private_voting_contract_address, admin) = utils::setup();

    env.call_public(admin, PrivateVoting::at(private_voting_contract_address).end_vote());

    env.public_context_at(private_voting_contract_address, |context| {
        let vote_ended = context.storage_read(PrivateVoting::storage_layout().vote_ended.slot);
        assert_eq(vote_ended, Field::from(1));
    });
}

#[test]
unconstrained fn test_admin_ends_voting_multiple_calls_idempotent() {
    // Branch: PrivateVoting::end_vote -> Admin ends -> Multiple calls allowed
    let (mut env, private_voting_contract_address, admin) = utils::setup();

    env.call_public(admin, PrivateVoting::at(private_voting_contract_address).end_vote());
    env.call_public(admin, PrivateVoting::at(private_voting_contract_address).end_vote());

    env.public_context_at(private_voting_contract_address, |context| {
        let vote_ended = context.storage_read(PrivateVoting::storage_layout().vote_ended.slot);
        assert_eq(vote_ended, Field::from(1));
    });
}

// ============ When non-admin attempts to end voting ============

#[test(should_fail_with = "Only admin can end votes")]
unconstrained fn test_non_admin_end_vote_fails_reverts() {
    // Branch: PrivateVoting::end_vote -> Non-admin attempts -> Should fail
    let (mut env, private_voting_contract_address, admin) = utils::setup();
    let non_admin = env.create_light_account();

    env.call_public(non_admin, PrivateVoting::at(private_voting_contract_address).end_vote());
}