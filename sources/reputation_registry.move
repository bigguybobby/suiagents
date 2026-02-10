/// Reputation Registry Module
/// Tracks feedback and reputation scores for AI agents
module suiagents::reputation_registry {
    use std::string::String;
    use sui::object::{Self, UID, ID};
    use sui::tx_context::{Self, TxContext};
    use sui::transfer;
    use sui::event;
    use sui::table::{Self, Table};

    /// Individual feedback entry - owned object
    struct Feedback has key, store {
        id: UID,
        /// Agent ID this feedback is for
        agent_id: ID,
        /// Rating (1-5)
        rating: u8,
        /// Comment
        comment: String,
        /// Task reference (optional identifier)
        task_reference: String,
        /// Feedback submitter
        submitter: address,
        /// Timestamp
        submitted_at: u64,
    }

    /// Reputation score aggregate - stored in shared registry
    struct ReputationScore has store, copy, drop {
        total_ratings: u64,
        sum_ratings: u64,
        average_rating: u64, // Stored as rating * 100 (e.g., 450 = 4.50)
    }

    /// Global reputation registry
    struct ReputationRegistry has key {
        id: UID,
        /// Map agent_id -> ReputationScore
        scores: Table<ID, ReputationScore>,
    }

    /// Event emitted when feedback is submitted
    struct FeedbackSubmitted has copy, drop {
        feedback_id: address,
        agent_id: ID,
        rating: u8,
        submitter: address,
    }

    /// Initialize the reputation registry
    fun init(ctx: &mut TxContext) {
        let registry = ReputationRegistry {
            id: object::new(ctx),
            scores: table::new(ctx),
        };
        transfer::share_object(registry);
    }

    /// Submit feedback for an agent
    public entry fun submit_feedback(
        registry: &mut ReputationRegistry,
        agent_id: ID,
        rating: u8,
        comment: String,
        task_reference: String,
        ctx: &mut TxContext
    ) {
        // Validate rating is between 1 and 5
        assert!(rating >= 1 && rating <= 5, 0);

        let sender = tx_context::sender(ctx);
        let feedback = Feedback {
            id: object::new(ctx),
            agent_id,
            rating,
            comment,
            task_reference,
            submitter: sender,
            submitted_at: tx_context::epoch(ctx),
        };

        let feedback_id = object::uid_to_address(&feedback.id);

        // Update aggregate score
        if (table::contains(&registry.scores, agent_id)) {
            let score = table::borrow_mut(&mut registry.scores, agent_id);
            score.total_ratings = score.total_ratings + 1;
            score.sum_ratings = score.sum_ratings + (rating as u64);
            score.average_rating = (score.sum_ratings * 100) / score.total_ratings;
        } else {
            let new_score = ReputationScore {
                total_ratings: 1,
                sum_ratings: rating as u64,
                average_rating: (rating as u64) * 100,
            };
            table::add(&mut registry.scores, agent_id, new_score);
        };

        event::emit(FeedbackSubmitted {
            feedback_id,
            agent_id,
            rating,
            submitter: sender,
        });

        // Transfer feedback to submitter as proof
        transfer::transfer(feedback, sender);
    }

    // ===== View Functions =====

    /// Get reputation score for an agent
    public fun get_reputation_score(registry: &ReputationRegistry, agent_id: ID): (u64, u64, u64) {
        if (table::contains(&registry.scores, agent_id)) {
            let score = table::borrow(&registry.scores, agent_id);
            (score.total_ratings, score.sum_ratings, score.average_rating)
        } else {
            (0, 0, 0)
        }
    }

    /// Get feedback details
    public fun get_feedback_details(feedback: &Feedback): (ID, u8, String, address) {
        (feedback.agent_id, feedback.rating, feedback.comment, feedback.submitter)
    }

    /// Get feedback rating
    public fun get_rating(feedback: &Feedback): u8 {
        feedback.rating
    }

    /// Get feedback agent ID
    public fun get_agent_id(feedback: &Feedback): ID {
        feedback.agent_id
    }
}
