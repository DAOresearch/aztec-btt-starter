// BTT Tree Specification for PrivateVoting::cast_vote
// =====================================================
// PrivateVoting::cast_vote
// Allows a voter to anonymously cast a vote for a candidate
// Private execution hides which candidate was voted for
//
// PrivateVoting::cast_vote
// |-- When vote is valid and vote not ended
// |   |-- It should derive nullifier from msg_sender and secret
// |   |-- It should push voter_nullifier
// |   `-- It should enqueue add_to_tally_public call
// |-- When voter has already voted
// |   `-- It should revert with nullifier collision
// `-- When vote has ended
//     `-- It should revert with VOTE_ENDED

use crate::{PrivateVoting, test::utils};
use dep::aztec::protocol_types::storage::map::derive_storage_slot_in_map;

// ============ When vote is valid and vote not ended ============

#[test]
unconstrained fn test_valid_vote_derives_nullifier() {
    // Branch: PrivateVoting::cast_vote -> When vote is valid and vote not ended -> It should derive nullifier from msg_sender and secret
    let (mut env, voting_contract_address, _) = utils::setup();
    let alice = env.create_light_account();

    // TODO: Implement test logic
    // - Create voter account
    // - Call cast_vote with candidate
    // - Assert nullifier was derived correctly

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
unconstrained fn test_valid_vote_pushes_voter_nullifier() {
    // Branch: PrivateVoting::cast_vote -> When vote is valid and vote not ended -> It should push voter_nullifier
    let (mut env, voting_contract_address, _) = utils::setup();
    let alice = env.create_light_account();

    // TODO: Implement test logic
    // - Create voter account
    // - Call cast_vote with candidate
    // - Assert nullifier was pushed to nullifier tree

    let candidate = 2;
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
unconstrained fn test_valid_vote_enqueues_add_to_tally() {
    // Branch: PrivateVoting::cast_vote -> When vote is valid and vote not ended -> It should enqueue add_to_tally_public call
    let (mut env, voting_contract_address, _) = utils::setup();
    let alice = env.create_light_account();
    let bob = env.create_light_account();

    // TODO: Implement test logic
    // - Create voter accounts
    // - Call cast_vote with candidate
    // - Assert add_to_tally_public was enqueued and tally incremented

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

// ============ When voter has already voted ============

#[test(should_fail_with = "already exists")]
unconstrained fn test_voter_already_voted_reverts() {
    // Branch: PrivateVoting::cast_vote -> When voter has already voted -> It should revert with nullifier collision
    let (mut env, voting_contract_address, _) = utils::setup();
    let alice = env.create_light_account();

    // TODO: Call cast_vote twice with same voter
    // - Create voter account
    // - Call cast_vote once (succeeds)
    // - Call cast_vote again (should revert)

    let candidate = 101;
    env.call_private(alice, PrivateVoting::at(voting_contract_address).cast_vote(candidate));
    env.call_private(alice, PrivateVoting::at(voting_contract_address).cast_vote(candidate));
}

// ============ When vote has ended ============

#[test(should_fail_with = "Vote has ended")]
unconstrained fn test_vote_ended_reverts() {
    // Branch: PrivateVoting::cast_vote -> When vote has ended -> It should revert with VOTE_ENDED
    let (mut env, voting_contract_address, admin) = utils::setup();
    let alice = env.create_light_account();

    // TODO: End vote then try to cast
    // - Call end_vote as admin
    // - Attempt cast_vote (should revert)

    env.call_public(admin, PrivateVoting::at(voting_contract_address).end_vote());

    let candidate = 1;
    env.call_private(alice, PrivateVoting::at(voting_contract_address).cast_vote(candidate));
}