/// Payment Escrow Module
/// Simple escrow system for agent service payments
module suiagents::payment;

use std::string::String;
use sui::coin::{Self, Coin};
use sui::sui::SUI;
use sui::event;
use sui::balance::{Self, Balance};

/// Escrow object holding payment for agent service
public struct Escrow has key {
    id: UID,
    client: address,
    agent: address,
    payment: Balance<SUI>,
    description: String,
    agent_id: ID,
    created_at: u64,
    timeout_epochs: u64,
    work_completed: bool,
}

public struct EscrowCreated has copy, drop {
    escrow_id: address,
    client: address,
    agent: address,
    amount: u64,
}

public struct PaymentReleased has copy, drop {
    escrow_id: address,
    agent: address,
    amount: u64,
}

public struct EscrowRefunded has copy, drop {
    escrow_id: address,
    client: address,
    amount: u64,
}

public struct WorkCompleted has copy, drop {
    escrow_id: address,
    agent: address,
}

const E_NOT_CLIENT: u64 = 0;
const E_NOT_AGENT: u64 = 1;
const E_TIMEOUT_NOT_REACHED: u64 = 2;
const E_WORK_NOT_COMPLETED: u64 = 3;

public fun create_escrow(
    agent: address,
    agent_id: ID,
    description: String,
    payment: Coin<SUI>,
    timeout_epochs: u64,
    ctx: &mut TxContext
) {
    let sender = ctx.sender();
    let amount = coin::value(&payment);
    
    let escrow = Escrow {
        id: object::new(ctx),
        client: sender,
        agent,
        payment: coin::into_balance(payment),
        description,
        agent_id,
        created_at: ctx.epoch(),
        timeout_epochs,
        work_completed: false,
    };

    let escrow_id = escrow.id.to_address();

    event::emit(EscrowCreated {
        escrow_id,
        client: sender,
        agent,
        amount,
    });

    transfer::share_object(escrow);
}

public fun mark_completed(
    escrow: &mut Escrow,
    ctx: &TxContext
) {
    assert!(ctx.sender() == escrow.agent, E_NOT_AGENT);
    escrow.work_completed = true;

    event::emit(WorkCompleted {
        escrow_id: escrow.id.to_address(),
        agent: escrow.agent,
    });
}

public fun release_payment(
    escrow: Escrow,
    ctx: &mut TxContext
) {
    assert!(ctx.sender() == escrow.client, E_NOT_CLIENT);
    
    let Escrow {
        id, client: _, agent, payment, description: _,
        agent_id: _, created_at: _, timeout_epochs: _, work_completed: _,
    } = escrow;

    let amount = balance::value(&payment);
    let coin = coin::from_balance(payment, ctx);

    event::emit(PaymentReleased {
        escrow_id: id.to_address(),
        agent,
        amount,
    });

    object::delete(id);
    transfer::public_transfer(coin, agent);
}

public fun claim_after_timeout(
    escrow: Escrow,
    ctx: &mut TxContext
) {
    assert!(ctx.sender() == escrow.agent, E_NOT_AGENT);
    assert!(escrow.work_completed, E_WORK_NOT_COMPLETED);
    assert!(ctx.epoch() >= escrow.created_at + escrow.timeout_epochs, E_TIMEOUT_NOT_REACHED);

    let Escrow {
        id, client: _, agent, payment, description: _,
        agent_id: _, created_at: _, timeout_epochs: _, work_completed: _,
    } = escrow;

    let amount = balance::value(&payment);
    let coin = coin::from_balance(payment, ctx);

    event::emit(PaymentReleased {
        escrow_id: id.to_address(),
        agent,
        amount,
    });

    object::delete(id);
    transfer::public_transfer(coin, agent);
}

public fun refund_escrow(
    escrow: Escrow,
    ctx: &mut TxContext
) {
    assert!(ctx.sender() == escrow.client, E_NOT_CLIENT);
    assert!(ctx.epoch() >= escrow.created_at + escrow.timeout_epochs, E_TIMEOUT_NOT_REACHED);
    assert!(!escrow.work_completed, E_WORK_NOT_COMPLETED);

    let Escrow {
        id, client, agent: _, payment, description: _,
        agent_id: _, created_at: _, timeout_epochs: _, work_completed: _,
    } = escrow;

    let amount = balance::value(&payment);
    let coin = coin::from_balance(payment, ctx);

    event::emit(EscrowRefunded {
        escrow_id: id.to_address(),
        client,
        amount,
    });

    object::delete(id);
    transfer::public_transfer(coin, client);
}

public fun get_amount(escrow: &Escrow): u64 { balance::value(&escrow.payment) }
public fun is_completed(escrow: &Escrow): bool { escrow.work_completed }
