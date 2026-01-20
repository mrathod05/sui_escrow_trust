/// Module: reputation
module sui_escrow_trust::reputation {

    // --- Objects
    public struct Reputation has key {
        id: UID,
        score: u64
    }

    public struct ServiceCap has key, store {
        id: UID
    }

    // --- Init ---
    fun init(ctx: &mut TxContext){
        // Create ServiceCap and send it to the deployer
        // The deployer will later send this to the escrow contract
        let cap = ServiceCap { id: object::new(ctx)};
        transfer::public_transfer(cap, tx_context::sender(ctx));
    }

    // --- User Functions

    /// Users register themselves to get a Reputation object
    public fun register(ctx: &mut TxContext){
        let rep = Reputation {
            id: object::new(ctx),
            score: 0
        };

        transfer::transfer(rep, tx_context::sender(ctx));
    }

    // Only someone holding &ServiceCap can call this.
    public fun update_score(
        _cap: &ServiceCap,
        rep: &mut Reputation,
        points: u64
    ){
        rep.score = rep.score + points
    }

    /// Get Score From Reputation
    public fun get_score(rep: &Reputation): u64 {
        rep.score
    }

    #[test_only]
    public fun init_for_testing(ctx: &mut TxContext){
        init(ctx);
    }
}

