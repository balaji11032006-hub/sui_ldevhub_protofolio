#[allow(duplicate_alias)]
module my_first_package::escrow{
    use sui::object::{Self, UID};
    use sui::coin::{Self, Coin};
    use sui::balance::{Self, Balance};
    use sui::tx_context::{Self, TxContext};
    use sui::clock::{Self, Clock};
    use sui::transfer;

    // --- Error Codes ---
    const EInvalidAmount: u64 = 0;
    const EDeadlineNotPassed: u64 = 1;
    const ENotAuthorized: u64 = 2;
    const ECancellationNotAuthorized: u64 = 3; 
    const EEscrowAlreadyEmpty: u64 = 4;        
    const EWrongAmount: u64 = 5;

    // --- The Escrow Shared Object Structure ---
    public struct Escrow<phantom T> has key {
        id: UID,
        client: address,      
        provider: address,    
        funds: Balance<T>,    
        deadline: u64,        
    }

    // --- Required Initializer Function ---
    fun init(_ctx: &mut TxContext) {}

    // 1. Create Escrow
    public entry fun create_escrow<T>(
        client_funds: Coin<T>,
        expected_amount: u64, 
        provider_addr: address,
        deadline_ms: u64,
        ctx: &mut TxContext
    ) {
        let amount = coin::value(&client_funds);
        
        assert!(amount > 0, EInvalidAmount);
        assert!(amount == expected_amount, EWrongAmount); 

        let sender = tx_context::sender(ctx);
        let funds_balance = coin::into_balance(client_funds); 

        let escrow_obj = Escrow<T> {
            id: object::new(ctx),
            client: sender,
            provider: provider_addr,
            funds: funds_balance,
            deadline: deadline_ms,
        };

        transfer::share_object(escrow_obj);
    }

    // 2. Approve & Payout
    public entry fun approve_and_payout<T>(
        escrow_val: &mut Escrow<T>,
        ctx: &mut TxContext
    ) {
        assert!(tx_context::sender(ctx) == escrow_val.client, ENotAuthorized);

        let amount = balance::value(&escrow_val.funds);
        assert!(amount > 0, EEscrowAlreadyEmpty);

        let final_funds = balance::split(&mut escrow_val.funds, amount);
        let payout_coin = coin::from_balance(final_funds, ctx);

        transfer::public_transfer(payout_coin, escrow_val.provider);
    }

    // 3. Refund Client
    public entry fun refund_client<T>(
        escrow_val: &mut Escrow<T>,
        clock_ctx: &Clock,
        ctx: &mut TxContext
    ) {
        assert!(tx_context::sender(ctx) == escrow_val.client, ENotAuthorized);

        let current_time = clock::timestamp_ms(clock_ctx);
        assert!(current_time > escrow_val.deadline, EDeadlineNotPassed);

        let amount = balance::value(&escrow_val.funds);
        assert!(amount > 0, EEscrowAlreadyEmpty);

        let refund_funds = balance::split(&mut escrow_val.funds, amount);
        let refund_coin = coin::from_balance(refund_funds, ctx);

        transfer::public_transfer(refund_coin, escrow_val.client);
    }

    // 4. Cancel & Split
    public entry fun cancel_and_split<T>(
        escrow_val: &mut Escrow<T>,
        ctx: &mut TxContext
    ) {
        let sender = tx_context::sender(ctx);
        assert!(sender == escrow_val.client || sender == escrow_val.provider, ECancellationNotAuthorized);

        let total_amount = balance::value(&escrow_val.funds);
        assert!(total_amount > 0, EEscrowAlreadyEmpty);

        let freelancer_share_amount = (total_amount * 25) / 100;
        let client_share_amount = total_amount - freelancer_share_amount;

        let freelancer_funds = balance::split(&mut escrow_val.funds, freelancer_share_amount);
        let freelancer_coin = coin::from_balance(freelancer_funds, ctx);
        transfer::public_transfer(freelancer_coin, escrow_val.provider);

        let client_funds = balance::split(&mut escrow_val.funds, client_share_amount);
        let client_coin = coin::from_balance(client_funds, ctx);
        transfer::public_transfer(client_coin, escrow_val.client);
    }
}