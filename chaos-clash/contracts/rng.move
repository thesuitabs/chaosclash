module chaos_clash::rng {
    use sui::address;

    // Generate a deterministic seed for deck generation (without hashing)
    public fun derive_seed(match_id: vector<u8>, role: u8, addr: address): vector<u8> {
        let mut seed_data = match_id;
        
        // Add role (1 for p1, 2 for p2)
        vector::push_back(&mut seed_data, role);
        
        // Add address bytes
        let addr_bytes = address::to_bytes(addr);
        let mut i = 0;
        while (i < vector::length(&addr_bytes)) {
            vector::push_back(&mut seed_data, *vector::borrow(&addr_bytes, i));
            i = i + 1;
        };
        
        // Simple mixing without hash function
        let mut mixed = vector::empty<u8>();
        let len = vector::length(&seed_data);
        let mut i = 0;
        while (i < 32) { // Create 32-byte seed
            let idx = i % len;
            let byte_val = *vector::borrow(&seed_data, idx);
            let mixed_val = ((byte_val + (i as u8)) % 255u8 + 1u8);
            vector::push_back(&mut mixed, mixed_val);
            i = i + 1;
        };
        
        mixed
    }

    // Generate a fresh random seed (simplified version)
    public fun fresh_seed(): vector<u8> {
        // For now, return a fixed seed - in production this would use sui::random
        b"chaos_clash_random_seed_placeholder"
    }

    // Generate a deck of cards for a player
    public fun generate_deck(match_id: vector<u8>, role: u8, addr: address): vector<u8> {
        let _seed = derive_seed(match_id, role, addr);
        
        // Create a standard deck with card types
        // Card types: 1=Strike, 2=Defend, 3=Fireball, 4=Heal
        let mut deck = vector::empty<u8>();
        
        // Add multiple copies of each card type
        let mut i = 0;
        while (i < 7) { // 7 Strike cards
            vector::push_back(&mut deck, 1);
            i = i + 1;
        };
        
        i = 0;
        while (i < 5) { // 5 Defend cards
            vector::push_back(&mut deck, 2);
            i = i + 1;
        };
        
        i = 0;
        while (i < 3) { // 3 Fireball cards
            vector::push_back(&mut deck, 3);
            i = i + 1;
        };
        
        i = 0;
        while (i < 2) { // 2 Heal cards
            vector::push_back(&mut deck, 4);
            i = i + 1;
        };
        
        // For now, return deck without shuffling to avoid complex RNG
        // In production, we'd use the seed to shuffle deterministically
        deck
    }

    // Draw a hand of cards from a deck
    public fun draw_hand(deck: &mut vector<u8>, hand_size: u64): vector<u8> {
        let mut hand = vector::empty<u8>();
        let deck_size = vector::length(deck);
        
        let actual_hand_size = if (hand_size > deck_size) deck_size else hand_size;
        
        let mut i = 0;
        while (i < actual_hand_size) {
            let card = vector::pop_back(deck);
            vector::push_back(&mut hand, card);
            i = i + 1;
        };
        
        hand
    }

    // Get card name for display
    public fun get_card_name(card_type: u8): vector<u8> {
        if (card_type == 1) b"Strike"
        else if (card_type == 2) b"Defend"
        else if (card_type == 3) b"Fireball"
        else if (card_type == 4) b"Heal"
        else b"Unknown"
    }

    // Get card description
    public fun get_card_description(card_type: u8): vector<u8> {
        if (card_type == 1) b"Deal 6 damage. Costs 1 energy."
        else if (card_type == 2) b"Gain 5 block. Costs 1 energy."
        else if (card_type == 3) b"Deal 12 damage. Costs 2 energy."
        else if (card_type == 4) b"Heal 8 HP. Costs 1 energy."
        else b"Unknown card."
    }

    // Validate that a seed is properly formatted
    public fun validate_seed(seed: vector<u8>): bool {
        vector::length(&seed) >= 8
    }

    // Create a test seed for development/testing
    public fun create_test_seed(value: u64): vector<u8> {
        let mut seed = vector::empty<u8>();
        let mut i = 0;
        while (i < 32) {
            vector::push_back(&mut seed, ((value + i) % 255u64 + 1u64 as u8));
            i = i + 1;
        };
        seed
    }
}

