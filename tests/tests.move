#[test_only]
module sui_escrow_trust::tests {
    use sui::test_scenario;


    use sui_escrow_trust::reputation::{Self, Reputation, ServiceCap};
    use sui_escrow_trust::escrow::{Self, Escrow};

    // Define a dummy Asset to trade
    public struct Sword has key, store { id: UID}

    const ADMIN: address = @0xA;
    const SELLER: address = @0x1;
    const BUYER: address = @0x2;

    #[test]
    fun test_escrow_update_reputation(){
        let mut scenario = test_scenario::begin(ADMIN);

        {
            let ctx = test_scenario::ctx(&mut scenario);
            reputation::init_for_testing(ctx);
        };

        test_scenario::next_tx(&mut scenario, SELLER);
        {
            let ctx = test_scenario::ctx(&mut scenario);
            reputation::register(ctx);

            let sword = Sword {id: object::new(ctx)};
            escrow::create_ask(sword, BUYER, ctx);
        };

        test_scenario::next_tx(&mut scenario, BUYER);
        {
            let mut escrow = test_scenario::take_shared<Escrow<Sword>>(&scenario);
            let mut seller_rep = test_scenario::take_from_address<Reputation>(&scenario, SELLER);

            let cap = test_scenario::take_from_address<ServiceCap>(&scenario, ADMIN);
            let ctx = test_scenario::ctx(&mut scenario);

            escrow::confirm_and_unlock(
                &mut escrow,
                &cap,
                &mut seller_rep,
                ctx
            );

            test_scenario::return_shared(escrow);
            test_scenario::return_to_address(SELLER, seller_rep);
            test_scenario::return_to_address(ADMIN, cap);
        };

        test_scenario::next_tx(&mut scenario, SELLER);
        {
            let rep = test_scenario::take_from_sender<Reputation>(&scenario);
            assert!(reputation::get_score(&rep) == 10, 0);

            test_scenario::return_to_sender(&scenario, rep);
        };

        test_scenario::end(scenario);
    }
}