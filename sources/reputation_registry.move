/// Reputation Registry Module
/// Tracks feedback and reputation scores for AI agents
module suiagents::reputation_registry;

use std::string::String;
use sui::event;
use sui::table::{Self, Table};

/// Individual feedback entry
public struct Feedback has key, store {
    id: UID,
    agent_id: ID,
    rating: u8,
    comment: String,
    task_reference: String,
    submitter: address,
    submitted_at: u64,
}

/// Reputation score aggregate
public struct ReputationScore has store, copy, drop {
    total_ratings: u64,
    sum_ratings: u64,
    average_rating: u64,
}

/// Global reputation registry
public struct ReputationRegistry has key {
    id: UID,
    scores: Table<ID, ReputationScore>,
}

/// Event emitted when feedback is submitted
public struct FeedbackSubmitted has copy, drop {
    feedback_id: address,
    agent_id: ID,
    rating: u8,
    submitter: address,
}

fun init(ctx: &mut TxContext) {
    let registry = ReputationRegistry {
        id: object::new(ctx),
        scores: table::new(ctx),
    };
    transfer::share_object(registry);
}

/// Submit feedback for an agent
public fun submit_feedback(
    registry: &mut ReputationRegistry,
    agent_id: ID,
    rating: u8,
    comment: String,
    task_reference: String,
    ctx: &mut TxContext
) {
    assert!(rating >= 1 && rating <= 5, 0);

    let sender = ctx.sender();
    let feedback = Feedback {
        id: object::new(ctx),
        agent_id,
        rating,
        comment,
        task_reference,
        submitter: sender,
        submitted_at: ctx.epoch(),
    };

    let feedback_id = feedback.id.to_address();

    if (registry.scores.contains(agent_id)) {
        let score = registry.scores.borrow_mut(agent_id);
        score.total_ratings = score.total_ratings + 1;
        score.sum_ratings = score.sum_ratings + (rating as u64);
        score.average_rating = (score.sum_ratings * 100) / score.total_ratings;
    } else {
        let new_score = ReputationScore {
            total_ratings: 1,
            sum_ratings: rating as u64,
            average_rating: (rating as u64) * 100,
        };
        registry.scores.add(agent_id, new_score);
    };

    event::emit(FeedbackSubmitted {
        feedback_id,
        agent_id,
        rating,
        submitter: sender,
    });

    transfer::transfer(feedback, sender);
}

public fun get_reputation_score(registry: &ReputationRegistry, agent_id: ID): (u64, u64, u64) {
    if (registry.scores.contains(agent_id)) {
        let score = registry.scores.borrow(agent_id);
        (score.total_ratings, score.sum_ratings, score.average_rating)
    } else {
        (0, 0, 0)
    }
}

public fun get_rating(feedback: &Feedback): u8 { feedback.rating }
public fun get_agent_id(feedback: &Feedback): ID { feedback.agent_id }
