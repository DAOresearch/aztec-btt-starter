// BTT Tree Specification for PrivateVoting::add_to_tally_public
// =======================================================
// PrivateVoting::add_to_tally_public
// |-- When voting is active
// |   |-- It should increment candidate tally by 1
// |   `-- It should correctly accumulate multiple votes
// `-- When voting has ended
//     `-- It should fail with "Vote has ended"

use crate::{PrivateVoting, test::utils};
use dep::aztec::protocol_types::storage::map::derive_storage_slot_in_map;

// ============ When voting is active ============

#[test]
unconstrained fn test_voting_active_increments_tally_by_1() {
    // Branch: PrivateVoting::add_to_tally_public -> Voting active -> Increment by 1
    let (mut env, private_voting_contract_address, admin) = utils::setup();
    let voter = env.create_light_account();

    let candidate = Field::from(101);
    env.call_private(voter, PrivateVoting::at(private_voting_contract_address).cast_vote(candidate));

    env.public_context_at(private_voting_contract_address, |context| {
        let slot = derive_storage_slot_in_map(
            PrivateVoting::storage_layout().tally.slot,
            candidate,
        );
        let vote_count = context.storage_read(slot);
        assert_eq(vote_count, Field::from(1));
    });
}

#[test]
unconstrained fn test_voting_active_accumulates_multiple_votes() {
    // Branch: PrivateVoting::add_to_tally_public -> Voting active -> Accumulate multiple
    let (mut env, private_voting_contract_address, admin) = utils::setup();
    let voter1 = env.create_light_account();
    let voter2 = env.create_light_account();
    let voter3 = env.create_light_account();

    let candidate = Field::from(101);
    env.call_private(voter1, PrivateVoting::at(private_voting_contract_address).cast_vote(candidate));
    env.call_private(voter2, PrivateVoting::at(private_voting_contract_address).cast_vote(candidate));
    env.call_private(voter3, PrivateVoting::at(private_voting_contract_address).cast_vote(candidate));

    env.public_context_at(private_voting_contract_address, |context| {
        let slot = derive_storage_slot_in_map(
            PrivateVoting::storage_layout().tally.slot,
            candidate,
        );
        let vote_count = context.storage_read(slot);
        assert_eq(vote_count, Field::from(3));
    });
}

// ============ When voting has ended ============

#[test(should_fail_with = "Vote has ended")]
unconstrained fn test_voting_ended_fails_reverts() {
    // Branch: PrivateVoting::add_to_tally_public -> Voting ended -> Should fail
    let (mut env, private_voting_contract_address, admin) = utils::setup();
    let voter = env.create_light_account();

    env.call_public(admin, PrivateVoting::at(private_voting_contract_address).end_vote());

    let candidate = Field::from(101);
    env.call_private(voter, PrivateVoting::at(private_voting_contract_address).cast_vote(candidate));
}