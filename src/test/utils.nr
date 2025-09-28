use dep::aztec::{
    protocol_types::address::AztecAddress, test::helpers::test_environment::TestEnvironment,
};

use crate::PrivateVoting;

pub unconstrained fn setup() -> (&mut TestEnvironment, AztecAddress, AztecAddress) {
    let env = &mut TestEnvironment::new();

    let admin = env.create_light_account();

    let initializer_call_interface = PrivateVoting::interface().constructor(admin);
    let private_voting_contract_address = env
        .deploy("PrivateVoting")
        .with_public_initializer(admin, initializer_call_interface);

    (env, private_voting_contract_address, admin)
}