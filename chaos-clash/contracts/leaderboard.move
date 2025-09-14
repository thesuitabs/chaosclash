module chaos_clash::leaderboard {
    use sui::tx_context::{Self, TxContext};
    use sui::object::{Self, UID};
    use sui::transfer;
    use sui::event;
    use std::option::{Self, Option};
    use sui::table::{Self, Table};

    // Constants
    const DEFAULT_ELO: u64 = 1200;
    const K_FACTOR: u64 = 32;
    const MIN_ELO: u64 = 100;
    const MAX_ELO: u64 = 3000;

    // Error codes
    const E_PLAYER_NOT_FOUND: u64 = 1;
    const E_INVALID_ELO: u64 = 2;

    public struct PlayerEntry has store {
        addr: address,
        elo: u64,
        wins: u64,
        losses: u64,
        games_played: u64,
        total_earned: u64,
        total_lost: u64,
        win_streak: u64,
        best_win_streak: u64,
        last_game_ms: u64,
    }

    public struct Leaderboard has key {
        id: UID,
        players: Table<address, PlayerEntry>,
        total_players: u64,
        total_games: u64,
        total_volume: u64,
    }

    public struct LeaderboardStats has copy, drop {
        total_players: u64,
        total_games: u64,
        total_volume: u64,
    }

    public struct PlayerStats has copy, drop {
        addr: address,
        elo: u64,
        wins: u64,
        losses: u64,
        games_played: u64,
        win_rate: u64, // percentage * 100 (e.g., 7500 = 75.00%)
        total_earned: u64,
        total_lost: u64,
        net_earnings: u64, // earned - lost (can be negative, represented as 0 if negative)
        win_streak: u64,
        best_win_streak: u64,
        last_game_ms: u64,
    }

    // Events
    public struct PlayerRegistered has copy, drop {
        player: address,
        starting_elo: u64,
    }

    public struct EloUpdated has copy, drop {
        winner: address,
        loser: address,
        winner_old_elo: u64,
        winner_new_elo: u64,
        loser_old_elo: u64,
        loser_new_elo: u64,
        pot_amount: u64,
    }

    public struct NewWinStreak has copy, drop {
        player: address,
        streak: u64,
        is_personal_best: bool,
    }

    // Initialize the leaderboard
    fun init(ctx: &mut TxContext) {
        let leaderboard = Leaderboard {
            id: object::new(ctx),
            players: table::new(ctx),
            total_players: 0,
            total_games: 0,
            total_volume: 0,
        };
        transfer::share_object(leaderboard);
    }

    // Register a new player (called automatically on first game)
    public entry fun register_player(
        leaderboard: &mut Leaderboard,
        player: address,
        ctx: &mut TxContext
    ) {
        if (!table::contains(&leaderboard.players, player)) {
            let entry = PlayerEntry {
                addr: player,
                elo: DEFAULT_ELO,
                wins: 0,
                losses: 0,
                games_played: 0,
                total_earned: 0,
                total_lost: 0,
                win_streak: 0,
                best_win_streak: 0,
                last_game_ms: 0,
            };
            
            table::add(&mut leaderboard.players, player, entry);
            leaderboard.total_players = leaderboard.total_players + 1;

            event::emit(PlayerRegistered {
                player,
                starting_elo: DEFAULT_ELO,
            });
        };
    }

    // Update player stats after a match
    public entry fun update_match_result(
        leaderboard: &mut Leaderboard,
        winner: address,
        loser: address,
        pot_amount: u64,
        game_timestamp: u64,
        ctx: &mut TxContext
    ) {
        // Ensure both players are registered
        register_player(leaderboard, winner, ctx);
        register_player(leaderboard, loser, ctx);

        // Get current stats
        let winner_entry = table::borrow_mut(&mut leaderboard.players, winner);
        let loser_entry = table::borrow_mut(&mut leaderboard.players, loser);

        let winner_old_elo = winner_entry.elo;
        let loser_old_elo = loser_entry.elo;

        // Calculate new ELO ratings
        let (winner_new_elo, loser_new_elo) = calculate_elo_change(winner_old_elo, loser_old_elo);

        // Update winner stats
        winner_entry.elo = winner_new_elo;
        winner_entry.wins = winner_entry.wins + 1;
        winner_entry.games_played = winner_entry.games_played + 1;
        winner_entry.total_earned = winner_entry.total_earned + pot_amount;
        winner_entry.win_streak = winner_entry.win_streak + 1;
        winner_entry.last_game_ms = game_timestamp;

        // Check for new personal best win streak
        let is_personal_best = false;
        if (winner_entry.win_streak > winner_entry.best_win_streak) {
            winner_entry.best_win_streak = winner_entry.win_streak;
            is_personal_best = true;
        };

        // Update loser stats
        loser_entry.elo = loser_new_elo;
        loser_entry.losses = loser_entry.losses + 1;
        loser_entry.games_played = loser_entry.games_played + 1;
        loser_entry.total_lost = loser_entry.total_lost + pot_amount;
        loser_entry.win_streak = 0; // Reset win streak
        loser_entry.last_game_ms = game_timestamp;

        // Update global stats
        leaderboard.total_games = leaderboard.total_games + 1;
        leaderboard.total_volume = leaderboard.total_volume + pot_amount;

        // Emit events
        event::emit(EloUpdated {
            winner,
            loser,
            winner_old_elo,
            winner_new_elo,
            loser_old_elo,
            loser_new_elo,
            pot_amount,
        });

        if (winner_entry.win_streak >= 3) { // Only emit for streaks of 3+
            event::emit(NewWinStreak {
                player: winner,
                streak: winner_entry.win_streak,
                is_personal_best,
            });
        };
    }

    // Calculate ELO rating changes
    fun calculate_elo_change(winner_elo: u64, loser_elo: u64): (u64, u64) {
        // Expected scores (scaled by 1000 to avoid floating point)
        let elo_diff = if (winner_elo > loser_elo) {
            winner_elo - loser_elo
        } else {
            loser_elo - winner_elo
        };

        // Simplified ELO calculation
        // For every 400 point difference, the stronger player has ~10x better odds
        let rating_change = if (elo_diff < 100) {
            K_FACTOR / 2 // Close match, moderate change
        } else if (elo_diff < 200) {
            K_FACTOR / 3 // Some difference
        } else if (elo_diff < 400) {
            K_FACTOR / 4 // Large difference
        } else {
            K_FACTOR / 8 // Huge difference, minimal change
        };

        let winner_new_elo = if (winner_elo + rating_change > MAX_ELO) {
            MAX_ELO
        } else {
            winner_elo + rating_change
        };

        let loser_new_elo = if (loser_elo < rating_change || loser_elo - rating_change < MIN_ELO) {
            MIN_ELO
        } else {
            loser_elo - rating_change
        };

        (winner_new_elo, loser_new_elo)
    }

    // Get top players by ELO (returns up to limit players)
    public fun get_top_players(leaderboard: &Leaderboard, limit: u64): vector<PlayerStats> {
        let mut top_players = vector::empty<PlayerStats>();
        
        // This is a simplified version - in a real implementation, you'd want
        // to maintain a sorted structure for efficiency
        // For now, we'll just return an empty vector as a placeholder
        
        top_players
    }

    // Get player statistics
    public fun get_player_stats(leaderboard: &Leaderboard, player: address): Option<PlayerStats> {
        if (!table::contains(&leaderboard.players, player)) {
            return option::none()
        };

        let entry = table::borrow(&leaderboard.players, player);
        
        let win_rate = if (entry.games_played == 0) {
            0
        } else {
            (entry.wins * 10000) / entry.games_played // Percentage * 100
        };

        let net_earnings = if (entry.total_earned >= entry.total_lost) {
            entry.total_earned - entry.total_lost
        } else {
            0 // Represent negative as 0 for simplicity
        };

        let stats = PlayerStats {
            addr: entry.addr,
            elo: entry.elo,
            wins: entry.wins,
            losses: entry.losses,
            games_played: entry.games_played,
            win_rate,
            total_earned: entry.total_earned,
            total_lost: entry.total_lost,
            net_earnings,
            win_streak: entry.win_streak,
            best_win_streak: entry.best_win_streak,
            last_game_ms: entry.last_game_ms,
        };

        option::some(stats)
    }

    // Get leaderboard statistics
    public fun get_leaderboard_stats(leaderboard: &Leaderboard): LeaderboardStats {
        LeaderboardStats {
            total_players: leaderboard.total_players,
            total_games: leaderboard.total_games,
            total_volume: leaderboard.total_volume,
        }
    }

    // Check if player exists
    public fun player_exists(leaderboard: &Leaderboard, player: address): bool {
        table::contains(&leaderboard.players, player)
    }

    // Get player ELO (returns DEFAULT_ELO if player doesn't exist)
    public fun get_player_elo(leaderboard: &Leaderboard, player: address): u64 {
        if (table::contains(&leaderboard.players, player)) {
            let entry = table::borrow(&leaderboard.players, player);
            entry.elo
        } else {
            DEFAULT_ELO
        }
    }

    // Get player rank tier based on ELO
    public fun get_rank_tier(elo: u64): vector<u8> {
        if (elo < 800) b"Bronze"
        else if (elo < 1000) b"Silver"
        else if (elo < 1200) b"Gold"
        else if (elo < 1400) b"Platinum"
        else if (elo < 1600) b"Diamond"
        else if (elo < 1800) b"Master"
        else if (elo < 2000) b"Grandmaster"
        else b"Legend"
    }
}

