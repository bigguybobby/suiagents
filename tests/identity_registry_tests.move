#[test_only]
module suiagents::identity_registry_tests {
    use std::string;
    use sui::test_scenario;
    use sui::test_utils::assert_eq;
    use suiagents::identity_registry::{Self, Registry, AgentIdentity};

    #[test]
    fun test_register_agent() {
        let admin = @0xAD;
        let user = @0xB0B;
        
        let mut scenario = test_scenario::begin(admin);
        
        // Initialize registry
        {
            identity_registry::init(test_scenario::ctx(&mut scenario));
        };
        
        test_scenario::next_tx(&mut scenario, user);
        
        // Register agent
        {
            let mut registry = test_scenario::take_shared<Registry>(&scenario);
            
            identity_registry::register_agent(
                &mut registry,
                string::utf8(b"Bobby"),
                string::utf8(b"ipfs://QmTest"),
                test_scenario::ctx(&mut scenario)
            );
            
            assert_eq(identity_registry::get_total_agents(&registry), 1);
            
            test_scenario::return_shared(registry);
        };
        
        test_scenario::next_tx(&mut scenario, user);
        
        // Verify agent was created
        {
            let agent = test_scenario::take_from_sender<AgentIdentity>(&scenario);
            
            assert_eq(identity_registry::get_agent_number(&agent), 1);
            assert_eq(identity_registry::get_name(&agent), string::utf8(b"Bobby"));
            assert_eq(identity_registry::get_owner(&agent), user);
            
            test_scenario::return_to_sender(&scenario, agent);
        };
        
        test_scenario::end(scenario);
    }

    #[test]
    fun test_update_metadata() {
        let admin = @0xAD;
        let user = @0xB0B;
        
        let mut scenario = test_scenario::begin(admin);
        
        // Initialize and register
        {
            identity_registry::init(test_scenario::ctx(&mut scenario));
        };
        
        test_scenario::next_tx(&mut scenario, user);
        {
            let mut registry = test_scenario::take_shared<Registry>(&scenario);
            identity_registry::register_agent(
                &mut registry,
                string::utf8(b"Bobby"),
                string::utf8(b"ipfs://QmOld"),
                test_scenario::ctx(&mut scenario)
            );
            test_scenario::return_shared(registry);
        };
        
        test_scenario::next_tx(&mut scenario, user);
        
        // Update metadata
        {
            let mut agent = test_scenario::take_from_sender<AgentIdentity>(&scenario);
            let new_uri = string::utf8(b"ipfs://QmNew");
            
            identity_registry::update_metadata(
                &mut agent,
                new_uri,
                test_scenario::ctx(&mut scenario)
            );
            
            assert_eq(identity_registry::get_metadata_uri(&agent), new_uri);
            
            test_scenario::return_to_sender(&scenario, agent);
        };
        
        test_scenario::end(scenario);
    }

    #[test]
    fun test_transfer_agent() {
        let admin = @0xAD;
        let user1 = @0xB0B;
        let user2 = @0xCA7;
        
        let mut scenario = test_scenario::begin(admin);
        
        // Initialize and register
        {
            identity_registry::init(test_scenario::ctx(&mut scenario));
        };
        
        test_scenario::next_tx(&mut scenario, user1);
        {
            let mut registry = test_scenario::take_shared<Registry>(&scenario);
            identity_registry::register_agent(
                &mut registry,
                string::utf8(b"Bobby"),
                string::utf8(b"ipfs://QmTest"),
                test_scenario::ctx(&mut scenario)
            );
            test_scenario::return_shared(registry);
        };
        
        test_scenario::next_tx(&mut scenario, user1);
        
        // Transfer to user2
        {
            let agent = test_scenario::take_from_sender<AgentIdentity>(&scenario);
            identity_registry::transfer_agent(agent, user2);
        };
        
        test_scenario::next_tx(&mut scenario, user2);
        
        // Verify user2 received the agent
        {
            let agent = test_scenario::take_from_sender<AgentIdentity>(&scenario);
            assert_eq(identity_registry::get_owner(&agent), user1); // Owner field not auto-updated
            test_scenario::return_to_sender(&scenario, agent);
        };
        
        test_scenario::end(scenario);
    }
}
