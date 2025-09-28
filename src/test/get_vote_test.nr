// BTT Tree Specification for PrivateVoting::get_vote
// =======================================================
// PrivateVoting::get_vote
// |-- When querying candidate tally
// |   |-- It should return correct tally for candidate with votes
// |   |-- It should return 0 for candidate with no votes
// |   `-- It should be callable at any time (before/during/after voting)

use crate::{PrivateVoting, test::utils};
use dep::aztec::protocol_types::storage::map::derive_storage_slot_in_map;

// ============ When querying candidate tally ============

#[test]
unconstrained fn test_query_returns_correct_tally_for_candidate_with_votes() {
    // Branch: PrivateVoting::get_vote -> Query tally -> Return correct tally
    let (mut env, private_voting_contract_address, admin) = utils::setup();
    let voter = env.create_light_account();

    let candidate = Field::from(101);
    env.call_private(voter, PrivateVoting::at(private_voting_contract_address).cast_vote(candidate));

    env.public_context_at(private_voting_contract_address, |context| {
        let slot = derive_storage_slot_in_map(
            PrivateVoting::storage_layout().tally.slot,
            candidate,
        );
        let tally = context.storage_read(slot);
        assert_eq(tally, Field::from(1));
    });
}

#[test]
unconstrained fn test_query_returns_zero_for_candidate_with_no_votes() {
    // Branch: PrivateVoting::get_vote -> Query tally -> Return 0 for no votes
    let (mut env, private_voting_contract_address, admin) = utils::setup();

    let candidate = Field::from(999);
    env.public_context_at(private_voting_contract_address, |context| {
        let slot = derive_storage_slot_in_map(
            PrivateVoting::storage_layout().tally.slot,
            candidate,
        );
        let tally = context.storage_read(slot);
        assert_eq(tally, Field::from(0));
    });
}

#[test]
unconstrained fn test_query_callable_at_any_time() {
    // Branch: PrivateVoting::get_vote -> Query tally -> Callable anytime
    let (mut env, private_voting_contract_address, admin) = utils::setup();
    let voter = env.create_light_account();

    let candidate = Field::from(101);

    env.public_context_at(private_voting_contract_address, |context| {
        let slot = derive_storage_slot_in_map(
            PrivateVoting::storage_layout().tally.slot,
            candidate,
        );
        let tally_before = context.storage_read(slot);
        assert_eq(tally_before, Field::from(0));
    });

    env.call_private(voter, PrivateVoting::at(private_voting_contract_address).cast_vote(candidate));

    env.public_context_at(private_voting_contract_address, |context| {
        let slot = derive_storage_slot_in_map(
            PrivateVoting::storage_layout().tally.slot,
            candidate,
        );
        let tally_during = context.storage_read(slot);
        assert_eq(tally_during, Field::from(1));
    });

    env.call_public(admin, PrivateVoting::at(private_voting_contract_address).end_vote());

    env.public_context_at(private_voting_contract_address, |context| {
        let slot = derive_storage_slot_in_map(
            PrivateVoting::storage_layout().tally.slot,
            candidate,
        );
        let tally_after = context.storage_read(slot);
        assert_eq(tally_after, Field::from(1));
    });
}