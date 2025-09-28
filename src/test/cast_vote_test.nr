// BTT Tree Specification for PrivateVoting::cast_vote
// =======================================================
// PrivateVoting::cast_vote
// |-- When vote is valid
// |   |-- It should create nullifier and increment tally
// |   |-- It should allow voting for any candidate ID (open ballot)
// |   `-- It should allow multiple voters for same candidate
// `-- When voter attempts double vote
//     `-- It should fail with nullifier collision

use crate::{PrivateVoting, test::utils};
use dep::aztec::protocol_types::storage::map::derive_storage_slot_in_map;

// ============ When vote is valid ============

#[test]
unconstrained fn test_valid_vote_creates_nullifier_and_increments_tally() {
    // Branch: PrivateVoting::cast_vote -> Valid vote -> Create nullifier and increment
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
unconstrained fn test_valid_vote_allows_any_candidate_id() {
    // Branch: PrivateVoting::cast_vote -> Valid vote -> Allow any candidate ID
    let (mut env, private_voting_contract_address, admin) = utils::setup();
    let voter = env.create_light_account();

    let candidate = Field::from(999999);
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
unconstrained fn test_valid_vote_allows_multiple_voters_same_candidate() {
    // Branch: PrivateVoting::cast_vote -> Valid vote -> Multiple voters same candidate
    let (mut env, private_voting_contract_address, admin) = utils::setup();
    let voter1 = env.create_light_account();
    let voter2 = env.create_light_account();

    let candidate = Field::from(101);
    env.call_private(voter1, PrivateVoting::at(private_voting_contract_address).cast_vote(candidate));
    env.call_private(voter2, PrivateVoting::at(private_voting_contract_address).cast_vote(candidate));

    env.public_context_at(private_voting_contract_address, |context| {
        let slot = derive_storage_slot_in_map(
            PrivateVoting::storage_layout().tally.slot,
            candidate,
        );
        let vote_count = context.storage_read(slot);
        assert_eq(vote_count, Field::from(2));
    });
}

// ============ When voter attempts double vote ============

#[test(should_fail_with = "already exists")]
unconstrained fn test_double_vote_fails_with_nullifier_collision_reverts() {
    // Branch: PrivateVoting::cast_vote -> Double vote -> Nullifier collision
    let (mut env, private_voting_contract_address, admin) = utils::setup();
    let voter = env.create_light_account();

    let candidate = Field::from(101);
    env.call_private(voter, PrivateVoting::at(private_voting_contract_address).cast_vote(candidate));
    env.call_private(voter, PrivateVoting::at(private_voting_contract_address).cast_vote(candidate));
}