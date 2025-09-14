module chaos_clash::escrow {
    use sui::coin::{Self, Coin};
    use sui::sui::SUI;
    use sui::clock::{Self, Clock};
    use sui::tx_context::{Self, TxContext};
    use sui::event;
    use sui::object::{Self, UID};
    use sui::transfer;
    use std::option::{Self, Option};
    use std::vector;
    use chaos_clash::battle;
    use chaos_clash::rng;

    // Error codes
    const E_INVALID_TIER: u64 = 1;
    const E_INSUFFICIENT_STAKE: u64 = 2;
    const E_CHALLENGE_EXPIRED: u64 = 3;
    const E_ALREADY_ACCEPTED: u64 = 4;
    const E_NOT_CHALLENGER: u64 = 5;
    const E_SELF_CHALLENGE: u64 = 6;
    const E_CHALLENGE_NOT_FOUND: u64 = 7;

    // Challenge tiers (in SUI)
    const TIER_SHRIMP: u64 = 1000000000; // 1 SUI
    const TIER_DOLPHIN: u64 = 5000000000; // 5 SUI
    const TIER_WHALE: u64 = 10000000000; // 10 SUI

    // Challenge expiration time (24 hours in milliseconds)
    const CHALLENGE_EXPIRATION_MS: u64 = 86400000;

    // Structs
    public struct Challenge has key, store {
        id: UID,
        challenger: address,
        tier: u64,
        stake: Coin<SUI>,
        created_at: u64,
        expires_at: u64,
    }

    public struct ChallengeRegistry has key {
        id: UID,
        challenges: vector<address>, // List of challenge object IDs
    }

    // Events
    public struct ChallengeCreated has copy, drop {
        challenge_id: address,
        challenger: address,
        tier: u64,
        stake_amount: u64,
        expires_at: u64,
    }

    public struct ChallengeAccepted has copy, drop {
        challenge_id: address,
        challenger: address,
        acceptor: address,
        tier: u64,
        total_pot: u64,
        match_id: vector<u8>,
    }

    public struct ChallengeCancelled has copy, drop {
        challenge_id: address,
        challenger: address,
        tier: u64,
        stake_amount: u64,
    }

    public struct ChallengeExpired has copy, drop {
        challenge_id: address,
        challenger: address,
        tier: u64,
        stake_amount: u64,
    }

    // Initialize the challenge registry (called once during deployment)
    fun init(ctx: &mut TxContext) {
        let registry = ChallengeRegistry {
            id: object::new(ctx),
            challenges: vector::empty(),
        };
        transfer::share_object(registry);
    }

    // Create a new challenge
    public entry fun create_challenge(
        registry: &mut ChallengeRegistry,
        tier: u64,
        stake: Coin<SUI>,
        clock: &Clock,
        ctx: &mut TxContext
    ) {
        let challenger = tx_context::sender(ctx);
        let current_time = clock::timestamp_ms(clock);
        let stake_amount = coin::value(&stake);
        
        // Validate tier and stake amount
        assert!(
            tier == TIER_SHRIMP || tier == TIER_DOLPHIN || tier == TIER_WHALE,
            E_INVALID_TIER
        );
        assert!(stake_amount >= tier, E_INSUFFICIENT_STAKE);
        
        let challenge_id = object::id_address(&object::new(ctx));
        let expires_at = current_time + CHALLENGE_EXPIRATION_MS;
        
        let challenge = Challenge {
            id: object::new(ctx),
            challenger,
            tier,
            stake,
            created_at: current_time,
            expires_at,
        };
        
        // Add to registry
        vector::push_back(&mut registry.challenges, challenge_id);
        
        event::emit(ChallengeCreated {
            challenge_id,
            challenger,
            tier,
            stake_amount,
            expires_at,
        });
        
        transfer::share_object(challenge);
    }

    // Accept a challenge and create a match
    public entry fun accept_challenge(
        registry: &mut ChallengeRegistry,
        challenge: Challenge,
        acceptor_stake: Coin<SUI>,
        clock: &Clock,
        ctx: &mut TxContext
    ) {
        let acceptor = tx_context::sender(ctx);
        let current_time = clock::timestamp_ms(clock);
        
        // Validate challenge hasn't expired
        assert!(current_time <= challenge.expires_at, E_CHALLENGE_EXPIRED);
        
        // Validate acceptor is not the challenger
        assert!(acceptor != challenge.challenger, E_SELF_CHALLENGE);
        
        // Validate acceptor stake matches challenge tier
        let acceptor_stake_amount = coin::value(&acceptor_stake);
        assert!(acceptor_stake_amount >= challenge.tier, E_INSUFFICIENT_STAKE);
        
        let Challenge {
            id: challenge_id,
            challenger,
            tier,
            stake: mut challenger_stake,
            created_at: _,
            expires_at: _,
        } = challenge;
        
        // Combine stakes into total pot
        coin::join(&mut challenger_stake, acceptor_stake);
        let total_pot = coin::value(&challenger_stake);
        
        // Generate match ID and seed
        let match_id = object::id_to_bytes(&challenge_id);
        let seed = rng::fresh_seed();
        
        // Create the battle match
        battle::create_match(
            match_id,
            challenger,
            acceptor,
            challenger_stake,
            seed,
            clock,
            ctx
        );
        
        // Remove challenge from registry
        let challenge_addr = object::id_to_address(&challenge_id);
        let (found, index) = vector::index_of(&registry.challenges, &challenge_addr);
        if (found) {
            vector::remove(&mut registry.challenges, index);
        };
        
        event::emit(ChallengeAccepted {
            challenge_id: challenge_addr,
            challenger,
            acceptor,
            tier,
            total_pot,
            match_id,
        });
        
        object::delete(challenge_id);
    }

    // Cancel a challenge (only by challenger)
    public entry fun cancel_challenge(
        registry: &mut ChallengeRegistry,
        challenge: Challenge,
        ctx: &mut TxContext
    ) {
        let sender = tx_context::sender(ctx);
        
        // Only challenger can cancel
        assert!(sender == challenge.challenger, E_NOT_CHALLENGER);
        
        let Challenge {
            id: challenge_id,
            challenger,
            tier,
            stake,
            created_at: _,
            expires_at: _,
        } = challenge;
        
        let stake_amount = coin::value(&stake);
        let challenge_addr = object::id_to_address(&challenge_id);
        
        // Remove from registry
        let (found, index) = vector::index_of(&registry.challenges, &challenge_addr);
        if (found) {
            vector::remove(&mut registry.challenges, index);
        };
        
        // Return stake to challenger
        transfer::public_transfer(stake, challenger);
        
        event::emit(ChallengeCancelled {
            challenge_id: challenge_addr,
            challenger,
            tier,
            stake_amount,
        });
        
        object::delete(challenge_id);
    }

    // Clean up expired challenge (can be called by anyone)
    public entry fun cleanup_expired_challenge(
        registry: &mut ChallengeRegistry,
        challenge: Challenge,
        clock: &Clock,
        ctx: &mut TxContext
    ) {
        let current_time = clock::timestamp_ms(clock);
        
        // Validate challenge has expired
        assert!(current_time > challenge.expires_at, E_CHALLENGE_EXPIRED);
        
        let Challenge {
            id: challenge_id,
            challenger,
            tier,
            stake,
            created_at: _,
            expires_at: _,
        } = challenge;
        
        let stake_amount = coin::value(&stake);
        let challenge_addr = object::id_to_address(&challenge_id);
        
        // Remove from registry
        let (found, index) = vector::index_of(&registry.challenges, &challenge_addr);
        if (found) {
            vector::remove(&mut registry.challenges, index);
        };
        
        // Return stake to challenger
        transfer::public_transfer(stake, challenger);
        
        event::emit(ChallengeExpired {
            challenge_id: challenge_addr,
            challenger,
            tier,
            stake_amount,
        });
        
        object::delete(challenge_id);
    }

    // View functions
    public fun get_challenge_info(challenge: &Challenge): (address, u64, u64, u64, u64) {
        (
            challenge.challenger,
            challenge.tier,
            coin::value(&challenge.stake),
            challenge.created_at,
            challenge.expires_at
        )
    }

    public fun get_active_challenges(registry: &ChallengeRegistry): vector<address> {
        registry.challenges
    }

    public fun is_valid_tier(tier: u64): bool {
        tier == TIER_SHRIMP || tier == TIER_DOLPHIN || tier == TIER_WHALE
    }

    public fun get_tier_amounts(): (u64, u64, u64) {
        (TIER_SHRIMP, TIER_DOLPHIN, TIER_WHALE)
    }
}

