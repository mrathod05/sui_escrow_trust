/// Module: escrow
module sui_escrow_trust::escrow {

    use sui::dynamic_object_field as dof;
    use sui_escrow_trust::reputation::{Self, ServiceCap, Reputation};

    // --- Errors ---
    const ENotBuyer: u64 = 0;
    const ENotSeller: u64 = 1;
    const ENotActive: u64 = 2;

    // --- Objects ---

    // A Shared Object representing a trade
    public struct Escrow<phantom T: key + store> has key {
        id: UID,
        seller: address,
        buyer: address,
        item_id: Option<ID>,
        active: bool
    }

    // --- Functions ---
    public fun create_ask<T: key + store> (
        item: T,
        buyer: address,
        ctx: &mut TxContext
    ){
        let mut id = object::new(ctx);
        let item_id = object::id(&item);

        // Lock the item inside the Escrow using Dynamic Object Fields
        dof::add(&mut id, b"item", item);

        let escrow = Escrow<T> {
            id,
            seller: tx_context::sender(ctx),
            buyer,
            item_id: option::some(item_id),
            active: true
        };

        transfer::share_object(escrow);
    }

    /// Buyer Confirms and Finalizes
    public fun confirm_and_unlock<T: key + store>(
        escrow: &mut Escrow<T>,
        rep_cap: &ServiceCap,
        seller_rep: &mut Reputation,
        ctx: &mut TxContext
    ){
        assert!(escrow.active , ENotActive);
        assert!(tx_context::sender(ctx) == escrow.buyer, ENotBuyer);

        // Mark complete
        escrow.active = false;

        // Remove item and give to buyer
        let item = dof::remove<vector<u8>, T>(&mut escrow.id, b"item");
        transfer::public_transfer(item, escrow.buyer);

        reputation::update_score(rep_cap, seller_rep, 10);
    }

    /// Cancel
    public fun cancel<T: key + store>(
        escrow: &mut Escrow<T>,
        ctx: &mut TxContext
    ){
        assert!(escrow.active, ENotActive);
        assert!(tx_context::sender(ctx) == escrow.seller, ENotSeller);

        escrow.active = false;

        let item = dof::remove<vector<u8>, T>(&mut escrow.id, b"item");
        transfer::public_transfer(item, escrow.seller);
    }
}