module chaos_clash::battle {
    use std::option::{Self, Option};
    use sui::coin::{Self, Coin};
    use sui::sui::SUI;
    use sui::clock::{Self, Clock};
    use sui::tx_context::{Self, TxContext};
    use sui::event;
    use sui::object::{Self, UID};
    use sui::transfer;

    // Error codes
    const E_NOT_ACTOR: u64 = 10;
    const E_DEADLINE: u64 = 12;
    const E_INVALID_MOVE: u64 = 13;
    const E_GAME_OVER: u64 = 14;

    // Game constants
    const TURN_TIMEOUT_MS: u64 = 3600000; // 1 hour in milliseconds
    const STARTING_HP: u64 = 50;
    const STARTING_ENERGY: u64 = 3;
    const MAX_ENERGY: u64 = 10;

    // Card types
    const CARD_STRIKE: u8 = 1;
    const CARD_DEFEND: u8 = 2;
    const CARD_FIREBALL: u8 = 3;
    const CARD_HEAL: u8 = 4;

    public struct Match has key, store {
        id: UID,
        match_id: vector<u8>,
        p1: address,
        p2: address,
        pot: Coin<SUI>,
        seed: vector<u8>,
        actor: u8, // 1 for p1, 2 for p2
        last_move_ms: u64,
        turn_deadline_ms: u64,
        winner: Option<address>,
        // Game state
        p1_hp: u64,
        p2_hp: u64,
        p1_block: u64,
        p2_block: u64,
        p1_energy: u64,
        p2_energy: u64,
        turn_count: u64,
    }

    public struct GameState has copy, drop {
        match_id: vector<u8>,
        p1_hp: u64,
        p2_hp: u64,
        p1_block: u64,
        p2_block: u64,
        p1_energy: u64,
        p2_energy: u64,
        current_actor: u8,
        turn_count: u64,
    }

    // Events
    public struct MatchCreated has copy, drop {
        match_id: vector<u8>,
        p1: address,
        p2: address,
        pot_amount: u64,
    }

    public struct CardPlayed has copy, drop {
        match_id: vector<u8>,
        player: address,
        card_type: u8,
        damage_dealt: u64,
        block_gained: u64,
        healing_done: u64,
    }

    public struct MatchEnded has copy, drop {
        match_id: vector<u8>,
        winner: address,
        pot_amount: u64,
    }

    public struct TurnTimeout has copy, drop {
        match_id: vector<u8>,
        winner: address,
    }

    // Create a new match
    public entry fun create_match(
        match_id: vector<u8>,
        p1: address,
        p2: address,
        pot: Coin<SUI>,
        seed: vector<u8>,
        clock: &Clock,
        ctx: &mut TxContext
    ) {
        let current_time = clock::timestamp_ms(clock);
        let pot_amount = coin::value(&pot);
        
        let match_obj = Match {
            id: object::new(ctx),
            match_id,
            p1,
            p2,
            pot,
            seed,
            actor: 1, // p1 starts
            last_move_ms: current_time,
            turn_deadline_ms: current_time + TURN_TIMEOUT_MS,
            winner: option::none(),
            p1_hp: STARTING_HP,
            p2_hp: STARTING_HP,
            p1_block: 0,
            p2_block: 0,
            p1_energy: STARTING_ENERGY,
            p2_energy: STARTING_ENERGY,
            turn_count: 1,
        };

        event::emit(MatchCreated {
            match_id,
            p1,
            p2,
            pot_amount,
        });

        transfer::share_object(match_obj);
    }

    // Play a card
    public entry fun play_card(
        game: &mut Match,
        card_type: u8,
        clock: &Clock,
        ctx: &mut TxContext
    ) {
        let sender = tx_context::sender(ctx);
        let current_time = clock::timestamp_ms(clock);
        
        // Check if game is already over
        assert!(option::is_none(&game.winner), E_GAME_OVER);
        
        // Check if it's the sender's turn
        let is_p1 = sender == game.p1;
        let is_p2 = sender == game.p2;
        assert!(is_p1 || is_p2, E_NOT_ACTOR);
        
        let player_num = if (is_p1) 1 else 2;
        assert!(game.actor == player_num, E_NOT_ACTOR);
        
        // Check deadline
        assert!(current_time <= game.turn_deadline_ms, E_DEADLINE);
        
        // Check if player has enough energy
        let player_energy = if (is_p1) game.p1_energy else game.p2_energy;
        let energy_cost = get_card_energy_cost(card_type);
        assert!(player_energy >= energy_cost, E_INVALID_MOVE);
        
        // Apply card effects
        let (damage, block, healing) = get_card_effects(card_type);
        
        if (is_p1) {
            game.p1_energy = game.p1_energy - energy_cost;
            game.p1_block = game.p1_block + block;
            game.p1_hp = if (game.p1_hp + healing > STARTING_HP) STARTING_HP else game.p1_hp + healing;
            
            // Apply damage to opponent
            if (damage > game.p2_block) {
                game.p2_hp = if (damage - game.p2_block >= game.p2_hp) 0 else game.p2_hp - (damage - game.p2_block);
            };
            game.p2_block = if (damage >= game.p2_block) 0 else game.p2_block - damage;
        } else {
            game.p2_energy = game.p2_energy - energy_cost;
            game.p2_block = game.p2_block + block;
            game.p2_hp = if (game.p2_hp + healing > STARTING_HP) STARTING_HP else game.p2_hp + healing;
            
            // Apply damage to opponent
            if (damage > game.p1_block) {
                game.p1_hp = if (damage - game.p1_block >= game.p1_hp) 0 else game.p1_hp - (damage - game.p1_block);
            };
            game.p1_block = if (damage >= game.p1_block) 0 else game.p1_block - damage;
        };

        event::emit(CardPlayed {
            match_id: game.match_id,
            player: sender,
            card_type,
            damage_dealt: damage,
            block_gained: block,
            healing_done: healing,
        });

        // Check for winner
        if (game.p1_hp == 0) {
            game.winner = option::some(game.p2);
            event::emit(MatchEnded {
                match_id: game.match_id,
                winner: game.p2,
                pot_amount: coin::value(&game.pot),
            });
        } else if (game.p2_hp == 0) {
            game.winner = option::some(game.p1);
            event::emit(MatchEnded {
                match_id: game.match_id,
                winner: game.p1,
                pot_amount: coin::value(&game.pot),
            });
        } else {
            // Switch turns and reset energy/block for new turn
            game.actor = if (game.actor == 1) 2 else 1;
            game.turn_count = game.turn_count + 1;
            game.last_move_ms = current_time;
            game.turn_deadline_ms = current_time + TURN_TIMEOUT_MS;
            
            // Add energy each turn (up to max)
            game.p1_energy = if (game.p1_energy + 1 > MAX_ENERGY) MAX_ENERGY else game.p1_energy + 1;
            game.p2_energy = if (game.p2_energy + 1 > MAX_ENERGY) MAX_ENERGY else game.p2_energy + 1;
            
            // Block decays each turn
            game.p1_block = game.p1_block / 2;
            game.p2_block = game.p2_block / 2;
        };
    }

    // Claim victory due to timeout
    public entry fun claim_timeout(
        game: &mut Match,
        clock: &Clock,
        ctx: &mut TxContext
    ) {
        let sender = tx_context::sender(ctx);
        let current_time = clock::timestamp_ms(clock);
        
        // Check if game is already over
        assert!(option::is_none(&game.winner), E_GAME_OVER);
        
        // Check if deadline has passed
        assert!(current_time > game.turn_deadline_ms, E_DEADLINE);
        
        // Winner is the player who is NOT the current actor
        let winner = if (game.actor == 1) game.p2 else game.p1;
        assert!(sender == winner, E_NOT_ACTOR);
        
        game.winner = option::some(winner);
        
        event::emit(TurnTimeout {
            match_id: game.match_id,
            winner,
        });
        
        event::emit(MatchEnded {
            match_id: game.match_id,
            winner,
            pot_amount: coin::value(&game.pot),
        });
    }

    // Settle the match and distribute winnings
    public entry fun settle_match(
        game: Match,
        _ctx: &mut TxContext
    ) {
        let Match {
            id,
            match_id: _,
            p1: _,
            p2: _,
            pot,
            seed: _,
            actor: _,
            last_move_ms: _,
            turn_deadline_ms: _,
            winner,
            p1_hp: _,
            p2_hp: _,
            p1_block: _,
            p2_block: _,
            p1_energy: _,
            p2_energy: _,
            turn_count: _,
        } = game;
        
        object::delete(id);
        
        // Transfer pot to winner
        if (option::is_some(&winner)) {
            let mut winner_option = winner;
            let winner_addr = option::extract(&mut winner_option);
            transfer::public_transfer(pot, winner_addr);
        } else {
            // If no winner, destroy the pot (shouldn't happen in normal flow)
            coin::destroy_zero(pot);
        };
    }

    // Helper functions
    fun get_card_energy_cost(card_type: u8): u64 {
        if (card_type == CARD_STRIKE) 1
        else if (card_type == CARD_DEFEND) 1
        else if (card_type == CARD_FIREBALL) 2
        else if (card_type == CARD_HEAL) 1
        else 1 // default
    }

    fun get_card_effects(card_type: u8): (u64, u64, u64) {
        // Returns (damage, block, healing)
        if (card_type == CARD_STRIKE) (6, 0, 0)
        else if (card_type == CARD_DEFEND) (0, 5, 0)
        else if (card_type == CARD_FIREBALL) (12, 0, 0)
        else if (card_type == CARD_HEAL) (0, 0, 8)
        else (1, 0, 0) // default weak attack
    }

    // View functions
    public fun get_game_state(game: &Match): GameState {
        GameState {
            match_id: game.match_id,
            p1_hp: game.p1_hp,
            p2_hp: game.p2_hp,
            p1_block: game.p1_block,
            p2_block: game.p2_block,
            p1_energy: game.p1_energy,
            p2_energy: game.p2_energy,
            current_actor: game.actor,
            turn_count: game.turn_count,
        }
    }

    public fun get_winner(game: &Match): Option<address> {
        game.winner
    }

    public fun get_pot_value(game: &Match): u64 {
        coin::value(&game.pot)
    }
}

