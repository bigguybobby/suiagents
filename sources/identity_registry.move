/// Identity Registry Module
/// Manages on-chain AI agent identities as owned objects
module suiagents::identity_registry {
    use std::string::String;
    use sui::object::{Self, UID};
    use sui::tx_context::{Self, TxContext};
    use sui::transfer;
    use sui::event;

    /// Agent identity object - owned by the agent owner
    struct AgentIdentity has key, store {
        id: UID,
        /// Unique agent number (e.g., #16699)
        agent_number: u64,
        /// Agent name
        name: String,
        /// Metadata URI (IPFS/Arweave link to agent metadata JSON)
        metadata_uri: String,
        /// Owner address
        owner: address,
        /// Registration timestamp
        registered_at: u64,
    }

    /// Global registry to track agent numbers
    struct Registry has key {
        id: UID,
        /// Total number of registered agents
        total_agents: u64,
    }

    /// Event emitted when a new agent is registered
    struct AgentRegistered has copy, drop {
        agent_id: address,
        agent_number: u64,
        name: String,
        owner: address,
    }

    /// Event emitted when agent metadata is updated
    struct MetadataUpdated has copy, drop {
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
    public entry fun register_agent(
        registry: &mut Registry,
        name: String,
        metadata_uri: String,
        ctx: &mut TxContext
    ) {
        registry.total_agents = registry.total_agents + 1;
        let agent_number = registry.total_agents;
        
        let sender = tx_context::sender(ctx);
        let agent = AgentIdentity {
            id: object::new(ctx),
            agent_number,
            name,
            metadata_uri,
            owner: sender,
            registered_at: tx_context::epoch(ctx),
        };

        let agent_id = object::uid_to_address(&agent.id);

        event::emit(AgentRegistered {
            agent_id,
            agent_number,
            name: agent.name,
            owner: sender,
        });

        transfer::transfer(agent, sender);
    }

    /// Update agent metadata URI
    public entry fun update_metadata(
        agent: &mut AgentIdentity,
        new_metadata_uri: String,
        ctx: &mut TxContext
    ) {
        assert!(agent.owner == tx_context::sender(ctx), 0); // Only owner can update
        agent.metadata_uri = new_metadata_uri;

        event::emit(MetadataUpdated {
            agent_id: object::uid_to_address(&agent.id),
            new_metadata_uri,
        });
    }

    /// Transfer agent identity to new owner
    public entry fun transfer_agent(
        agent: AgentIdentity,
        new_owner: address,
    ) {
        transfer::transfer(agent, new_owner);
    }

    // ===== View Functions =====

    /// Get agent number
    public fun get_agent_number(agent: &AgentIdentity): u64 {
        agent.agent_number
    }

    /// Get agent name
    public fun get_name(agent: &AgentIdentity): String {
        agent.name
    }

    /// Get metadata URI
    public fun get_metadata_uri(agent: &AgentIdentity): String {
        agent.metadata_uri
    }

    /// Get owner address
    public fun get_owner(agent: &AgentIdentity): address {
        agent.owner
    }

    /// Get total agents count from registry
    public fun get_total_agents(registry: &Registry): u64 {
        registry.total_agents
    }
}
