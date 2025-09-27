// BTT Tree Specification for PrivateVoting::add_to_tally_public
// ===============================================================
// PrivateVoting::add_to_tally_public
// Internal function called from cast_vote to increment candidate tally
//
// PrivateVoting::add_to_tally_public
// |-- When vote_ended is false
// |   |-- It should read current tally for candidate
// |   `-- It should increment tally by 1
// `-- When vote_ended is true
//     `-- It should revert with VOTE_ENDED

use crate::{PrivateVoting, test::utils};
use dep::aztec::protocol_types::storage::map::derive_storage_slot_in_map;

// ============ When vote_ended is false ============

#[test]
unconstrained fn test_vote_not_ended_reads_current_tally() {
    // Branch: PrivateVoting::add_to_tally_public -> When vote_ended is false -> It should read current tally for candidate
    let (mut env, voting_contract_address, _) = utils::setup();
    let alice = env.create_light_account();

    // TODO: Implement test logic
    // - Cast vote for candidate
    // - Verify tally was read before increment

    let candidate = 1;
    env.call_private(alice, PrivateVoting::at(voting_contract_address).cast_vote(candidate));

    env.public_context_at(voting_contract_address, |context| {
        let vote_count = context.storage_read(derive_storage_slot_in_map(
            PrivateVoting::storage_layout().tally.slot,
            candidate,
        ));
        assert_eq(vote_count, 1);
    });
}

#[test]
unconstrained fn test_vote_not_ended_increments_tally() {
    // Branch: PrivateVoting::add_to_tally_public -> When vote_ended is false -> It should increment tally by 1
    let (mut env, voting_contract_address, _) = utils::setup();
    let alice = env.create_light_account();
    let bob = env.create_light_account();

    // TODO: Implement test logic
    // - Read initial tally for candidate
    // - Cast vote
    // - Assert tally increased by 1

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

// ============ When vote_ended is true ============

#[test(should_fail_with = "Vote has ended")]
unconstrained fn test_vote_ended_reverts() {
    // Branch: PrivateVoting::add_to_tally_public -> When vote_ended is true -> It should revert with VOTE_ENDED
    let (mut env, voting_contract_address, admin) = utils::setup();
    let alice = env.create_light_account();

    // TODO: End vote then try to increment tally
    // - Call end_vote as admin
    // - Attempt add_to_tally_public (should revert)

    env.call_public(admin, PrivateVoting::at(voting_contract_address).end_vote());

    let candidate = 1;
    env.call_private(alice, PrivateVoting::at(voting_contract_address).cast_vote(candidate));
}