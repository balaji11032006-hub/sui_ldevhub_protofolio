#[allow(duplicate_alias)]
module my_first_package::my_first_package {
    use sui::object::UID;
    use std::string::{Self, String};
    use sui::event;

    // --- Error Codes ---
    const ENotAuthorized: u64 = 1;

    // --- The DevCard Object Structure ---
    public struct DevCard has key, store {
        id: UID,
        name: String,
        owner: address,
        portfolio: String,
    }

    // --- The Event Structure (Bonus Step) ---
    public struct PortfolioUpdated has copy, drop {
        name: String,
        owner: address,
        new_portfolio: String,
    }

    // --- The Update Function (Step 1 & 2) ---
    public entry fun update_portfolio(
        devhub_card: &mut DevCard, 
        new_portfolio_url: vector<u8>, 
        ctx: &mut TxContext
    ) {
        let sender_address = tx_context::sender(ctx);
        assert!(sender_address == devhub_card.owner, ENotAuthorized);

        devhub_card.portfolio = string::utf8(new_portfolio_url);

        event::emit(PortfolioUpdated {
            name: devhub_card.name,
            owner: devhub_card.owner,
            new_portfolio: devhub_card.portfolio,
        });
    }
}