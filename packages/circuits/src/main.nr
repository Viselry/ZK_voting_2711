use std::hash::poseidon::bn254::hash_1;
use std::hash::poseidon::bn254::hash_2;
// Checkpoint 4: Import Merkle Root library
use binary_merkle_root::binary_merkle_root;

fn main(
    // Public inputs
    nullifier_hash: pub Field,
    root: pub Field,      // Checkpoint 4: Current Merkle Root
    vote: pub bool,       // Checkpoint 4: Vote choice (Yes/No)
    depth: pub u32,       // Checkpoint 4: Tree depth

    // Private inputs
    nullifier: Field,
    secret: Field,
    index: Field,         // Checkpoint 4: Leaf index
    siblings: [Field; 16] // Checkpoint 4: Merkle Path
) {
    // --- Checkpoint 3 Logic ---
    // 1. Calculate nullifier hash and verify
    let computed_nullifier_hash: Field = hash_1([nullifier]);
    assert(computed_nullifier_hash == nullifier_hash);

    // 2. Create commitment from nullifier and secret
    let commitment: Field = hash_2([nullifier, secret]);

    // --- Checkpoint 4 Logic ---
    // 3. Count active siblings (path length)
    // Since siblings array has fixed length 16, we count actual path length
    let mut siblings_num = 0;
    for i in 0..siblings.len() {
        if siblings[i] != 0 {
            siblings_num += 1;
        }
    }
    // Ensure declared depth does not exceed array limit
    assert(depth <= siblings.len());

    // 4. Convert index to bits (little-endian) for path direction
    let index_bits: [u1; 16] = index.to_le_bits();

    // 5. Re-compute Merkle Root from commitment and siblings path
    let computed_root = binary_merkle_root(hash_2, commitment, siblings_num, index_bits, siblings);

    // 6. Verify if computed root matches public root
    assert(computed_root == root);

    // 7. Bind vote variable (constrain to Field and verify integrity)
    // This ensures vote variable is used in the circuit to avoid unused warning
    let vote_field = vote as Field;
    assert((vote_field * vote_field) == vote_field);
}