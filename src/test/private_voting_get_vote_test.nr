// BTT Tree Specification for PrivateVoting::get_vote
// ====================================================
// PrivateVoting::get_vote
// Unconstrained view function to query candidate vote counts
//
// PrivateVoting::get_vote
// |-- When candidate has votes
// |   `-- It should return correct tally
// `-- When candidate has no votes
//     `-- It should return 0

use crate::{PrivateVoting, test::utils};
use dep::aztec::protocol_types::storage::map::derive_storage_slot_in_map;

// ============ When candidate has votes ============

#[test]
unconstrained fn test_candidate_has_votes_returns_correct_tally() {
    // Branch: PrivateVoting::get_vote -> When candidate has votes -> It should return correct tally
    let (mut env, voting_contract_address, _) = utils::setup();
    let alice = env.create_light_account();
    let bob = env.create_light_account();

    // TODO: Implement test logic
    // - Cast votes for candidate
    // - Call get_vote
    // - Assert returned tally matches vote count

    let candidate = 101;
    env.call_private(alice, PrivateVoting::at(voting_contract_address).cast_vote(candidate));
    env.call_private(bob, PrivateVoting::at(voting_contract_address).cast_vote(candidate));

    env.public_context_at(voting_contract_address, |context| {
        let vote_count = context.storage_read(derive_storage_slot_in_map(
            PrivateVoting::storage_layout().tally.slot,
            candidate,
        ));
        assert_eq(vote_count, 2);
    });
}

// ============ When candidate has no votes ============

#[test]
unconstrained fn test_candidate_no_votes_returns_zero() {
    // Branch: PrivateVoting::get_vote -> When candidate has no votes -> It should return 0
    let (mut env, voting_contract_address, _) = utils::setup();

    // TODO: Implement test logic
    // - Call get_vote for candidate with no votes
    // - Assert returned tally is 0

    let candidate = 999;
    env.public_context_at(voting_contract_address, |context| {
        let vote_count = context.storage_read(derive_storage_slot_in_map(
            PrivateVoting::storage_layout().tally.slot,
            candidate,
        ));
        assert_eq(vote_count, 0);
    });
}