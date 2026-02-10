/// Identity Registry Module
/// Manages on-chain AI agent identities as owned objects
module suiagents::identity_registry;

use std::string::String;
use sui::event;

/// Agent identity object - owned by the agent owner
public struct AgentIdentity has key, store {
    id: UID,
    agent_number: u64,
    name: String,
    metadata_uri: String,
    owner: address,
    registered_at: u64,
}

/// Global registry to track agent numbers
public struct Registry has key {
    id: UID,
    total_agents: u64,
}

/// Event emitted when a new agent is registered
public struct AgentRegistered has copy, drop {
    agent_id: address,
    agent_number: u64,
    name: String,
    owner: address,
}

/// Event emitted when agent metadata is updated
public struct MetadataUpdated has copy, drop {
    agent_id: address,
    new_metadata_uri: String,
}

/// Initialize the registry (called once on deployment)
fun init(ctx: &mut TxContext) {
    let registry = Registry {
        id: object::new(ctx),
        total_agents: 0,
    };
    transfer::share_object(registry);
}

/// Register a new agent identity
public fun register_agent(
    registry: &mut Registry,
    name: String,
    metadata_uri: String,
    ctx: &mut TxContext
) {
    registry.total_agents = registry.total_agents + 1;
    let agent_number = registry.total_agents;
    
    let sender = ctx.sender();
    let agent = AgentIdentity {
        id: object::new(ctx),
        agent_number,
        name,
        metadata_uri,
        owner: sender,
        registered_at: ctx.epoch(),
    };

    let agent_id = agent.id.to_address();

    event::emit(AgentRegistered {
        agent_id,
        agent_number,
        name: agent.name,
        owner: sender,
    });

    transfer::transfer(agent, sender);
}

/// Update agent metadata URI
public fun update_metadata(
    agent: &mut AgentIdentity,
    new_metadata_uri: String,
    ctx: &TxContext
) {
    assert!(agent.owner == ctx.sender(), 0);
    agent.metadata_uri = new_metadata_uri;

    event::emit(MetadataUpdated {
        agent_id: agent.id.to_address(),
        new_metadata_uri,
    });
}

/// Transfer agent identity to new owner
public fun transfer_agent(
    agent: AgentIdentity,
    new_owner: address,
) {
    transfer::transfer(agent, new_owner);
}

/// Get agent number
public fun get_agent_number(agent: &AgentIdentity): u64 { agent.agent_number }
public fun get_name(agent: &AgentIdentity): String { agent.name }
public fun get_metadata_uri(agent: &AgentIdentity): String { agent.metadata_uri }
public fun get_owner(agent: &AgentIdentity): address { agent.owner }
public fun get_total_agents(registry: &Registry): u64 { registry.total_agents }
