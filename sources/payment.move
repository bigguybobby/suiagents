/// Payment Escrow Module
/// Simple escrow system for agent service payments
module suiagents::payment {
    use std::string::String;
    use sui::object::{Self, UID, ID};
    use sui::tx_context::{Self, TxContext};
    use sui::transfer;
    use sui::coin::{Self, Coin};
    use sui::sui::SUI;
    use sui::event;
    use sui::balance::{Self, Balance};

    /// Escrow object holding payment for agent service
    struct Escrow has key {
        id: UID,
        /// Client who created the escrow
        client: address,
        /// Agent providing the service
        agent: address,
        /// Payment amount held in escrow
        payment: Balance<SUI>,
        /// Service description
        description: String,
        /// Agent ID (optional reference)
        agent_id: ID,
        /// Escrow creation time
        created_at: u64,
        /// Auto-release timeout (in epochs)
        timeout_epochs: u64,
        /// Whether work is marked complete by agent
        work_completed: bool,
    }

    /// Event emitted when escrow is created
    struct EscrowCreated has copy, drop {
        escrow_id: address,
        client: address,
        agent: address,
        amount: u64,
    }

    /// Event emitted when payment is released
    struct PaymentReleased has copy, drop {
        escrow_id: address,
        agent: address,
        amount: u64,
    }

    /// Event emitted when escrow is refunded
    struct EscrowRefunded has copy, drop {
        escrow_id: address,
        client: address,
        amount: u64,
    }

    /// Event emitted when agent marks work complete
    struct WorkCompleted has copy, drop {
        escrow_id: address,
        agent: address,
    }

    /// Error codes
    const E_NOT_CLIENT: u64 = 0;
    const E_NOT_AGENT: u64 = 1;
    const E_TIMEOUT_NOT_REACHED: u64 = 2;
    const E_WORK_NOT_COMPLETED: u64 = 3;

    /// Create escrow for agent service payment
    public entry fun create_escrow(
        agent: address,
        agent_id: ID,
        description: String,
        payment: Coin<SUI>,
        timeout_epochs: u64,
        ctx: &mut TxContext
    ) {
        let sender = tx_context::sender(ctx);
        let amount = coin::value(&payment);
        
        let escrow = Escrow {
            id: object::new(ctx),
            client: sender,
            agent,
            payment: coin::into_balance(payment),
            description,
            agent_id,
            created_at: tx_context::epoch(ctx),
            timeout_epochs,
            work_completed: false,
        };

        let escrow_id = object::uid_to_address(&escrow.id);

        event::emit(EscrowCreated {
            escrow_id,
            client: sender,
            agent,
            amount,
        });

        transfer::share_object(escrow);
    }

    /// Agent marks work as completed
    public entry fun mark_completed(
        escrow: &mut Escrow,
        ctx: &mut TxContext
    ) {
        assert!(tx_context::sender(ctx) == escrow.agent, E_NOT_AGENT);
        escrow.work_completed = true;

        event::emit(WorkCompleted {
            escrow_id: object::uid_to_address(&escrow.id),
            agent: escrow.agent,
        });
    }

    /// Client releases payment to agent after work completion
    public entry fun release_payment(
        escrow: Escrow,
        ctx: &mut TxContext
    ) {
        assert!(tx_context::sender(ctx) == escrow.client, E_NOT_CLIENT);
        
        let Escrow {
            id,
            client: _,
            agent,
            payment,
            description: _,
            agent_id: _,
            created_at: _,
            timeout_epochs: _,
            work_completed: _,
        } = escrow;

        let amount = balance::value(&payment);
        let coin = coin::from_balance(payment, ctx);

        event::emit(PaymentReleased {
            escrow_id: object::uid_to_address(&id),
            agent,
            amount,
        });

        object::delete(id);
        transfer::public_transfer(coin, agent);
    }

    /// Agent can claim payment after timeout if work is marked complete
    public entry fun claim_after_timeout(
        escrow: Escrow,
        ctx: &mut TxContext
    ) {
        assert!(tx_context::sender(ctx) == escrow.agent, E_NOT_AGENT);
        assert!(escrow.work_completed, E_WORK_NOT_COMPLETED);
        
        let current_epoch = tx_context::epoch(ctx);
        assert!(current_epoch >= escrow.created_at + escrow.timeout_epochs, E_TIMEOUT_NOT_REACHED);

        let Escrow {
            id,
            client: _,
            agent,
            payment,
            description: _,
            agent_id: _,
            created_at: _,
            timeout_epochs: _,
            work_completed: _,
        } = escrow;

        let amount = balance::value(&payment);
        let coin = coin::from_balance(payment, ctx);

        event::emit(PaymentReleased {
            escrow_id: object::uid_to_address(&id),
            agent,
            amount,
        });

        object::delete(id);
        transfer::public_transfer(coin, agent);
    }

    /// Client can refund escrow if timeout reached and work not completed
    public entry fun refund_escrow(
        escrow: Escrow,
        ctx: &mut TxContext
    ) {
        assert!(tx_context::sender(ctx) == escrow.client, E_NOT_CLIENT);
        
        let current_epoch = tx_context::epoch(ctx);
        assert!(current_epoch >= escrow.created_at + escrow.timeout_epochs, E_TIMEOUT_NOT_REACHED);
        assert!(!escrow.work_completed, E_WORK_NOT_COMPLETED);

        let Escrow {
            id,
            client,
            agent: _,
            payment,
            description: _,
            agent_id: _,
            created_at: _,
            timeout_epochs: _,
            work_completed: _,
        } = escrow;

        let amount = balance::value(&payment);
        let coin = coin::from_balance(payment, ctx);

        event::emit(EscrowRefunded {
            escrow_id: object::uid_to_address(&id),
            client,
            amount,
        });

        object::delete(id);
        transfer::public_transfer(coin, client);
    }

    // ===== View Functions =====

    /// Get escrow details
    public fun get_escrow_details(escrow: &Escrow): (address, address, u64, bool) {
        (escrow.client, escrow.agent, balance::value(&escrow.payment), escrow.work_completed)
    }

    /// Get payment amount
    public fun get_amount(escrow: &Escrow): u64 {
        balance::value(&escrow.payment)
    }

    /// Check if work is completed
    public fun is_completed(escrow: &Escrow): bool {
        escrow.work_completed
    }
}
