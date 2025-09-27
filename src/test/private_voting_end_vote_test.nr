// BTT Tree Specification for PrivateVoting::end_vote
// ====================================================
// PrivateVoting::end_vote
// Allows admin to conclude the voting period
//
// PrivateVoting::end_vote
// |-- When caller is admin
// |   `-- It should set vote_ended to true
// `-- When caller is not admin
//     `-- It should revert with UNAUTHORIZED

use crate::{PrivateVoting, test::utils};

// ============ When caller is admin ============

#[test]
unconstrained fn test_admin_caller_sets_vote_ended() {
    // Branch: PrivateVoting::end_vote -> When caller is admin -> It should set vote_ended to true
    let (mut env, voting_contract_address, admin) = utils::setup();

    // TODO: Implement test logic
    // - Call end_vote as admin
    // - Read vote_ended from storage
    // - Assert vote_ended is true

    env.call_public(admin, PrivateVoting::at(voting_contract_address).end_vote());

    env.public_context_at(voting_contract_address, |context| {
        let vote_ended = context.storage_read(PrivateVoting::storage_layout().vote_ended.slot);
        assert_eq(vote_ended, true);
    });
}

// ============ When caller is not admin ============

#[test(should_fail_with = "Only admin can end votes")]
unconstrained fn test_non_admin_caller_reverts() {
    // Branch: PrivateVoting::end_vote -> When caller is not admin -> It should revert with UNAUTHORIZED
    let (mut env, voting_contract_address, _) = utils::setup();
    let alice = env.create_light_account();

    // TODO: Call end_vote as non-admin
    // - Create non-admin account
    // - Attempt end_vote (should revert)

    env.call_public(alice, PrivateVoting::at(voting_contract_address).end_vote());
}