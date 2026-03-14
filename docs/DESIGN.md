# AES Core Design Documentation

This document provides detailed information about the RTL implementation of the AES encryption core.

## Overview

The AES core is a combinational encryption engine that implements the Advanced Encryption Standard (AES) as defined in FIPS-197. The design is optimized for FPGA implementation and follows a modular architecture where each major transformation is implemented as a separate module.

## Algorithm Description

AES is a symmetric block cipher that operates on 128-bit blocks with key sizes of 128, 192, or 256 bits. This implementation focuses on AES-128 (128-bit key).

The AES encryption process consists of:
1. Initial AddRoundKey
2. 9 rounds of:
   - SubBytes
   - ShiftRows
   - MixColumns
   - AddRoundKey
3. Final round of:
   - SubBytes
   - ShiftRows
   - AddRoundKey

## Module Hierarchy

```
AES_Encrypt (Top Level)
├── keyExpansion
├── addRoundKey (Initial)
├── generate loop (Rounds 1-9)
│   ├── encryptRound (combines SubBytes, ShiftRows, MixColumns, AddRoundKey)
│   │   ├── subBytes
│   │   ├── shiftRows
│   │   ├── mixColumns
│   │   └── addRoundKey
├── subBytes (Final round)
├── shiftRows (Final round)
└── addRoundKey (Final round)
```

## Detailed Module Descriptions

### AES_Encrypt (aes_encrypt.v)
Top-level module that orchestrates the AES encryption process.

**Key Features:**
- Parameterizable for different key sizes (though currently configured for AES-128)
- Generates round keys using keyExpansion module
- Implements initial and final AddRoundKey operations
- Uses generate loop for rounds 1-9
- Separate handling of final round (no MixColumns)

**Signal Flow:**
1. Input plaintext undergoes initial AddRoundKey with round key 0
2. For rounds 1-9: State processed through encryptRound modules
3. Final round processes through separate SubBytes, ShiftRows, and AddRoundKey modules
4. Output is the state after final AddRoundKey

### keyExpansion (keyExpansion.v)
Generates the key schedule required for AES encryption.

**Functionality:**
- Takes 128-bit cipher key as input
- Produces 11 round keys (1408 bits total) for AES-128
- Implements Rijndael's key schedule:
  - First 4 words are the cipher key itself
  - Subsequent words generated using RotWord, SubWord, XOR with Rcon
  - For words where i mod 4 = 0: apply RotWord + SubWord + Rcon
  - Otherwise: word[i] = word[i-4] XOR word[i-1]

**Parameters:**
- Nk: Number of 32-bit words in key (4 for AES-128)
- Nr: Number of rounds (10 for AES-128)

### encryptRound (encryptRound.v)
Implements one full AES round (SubBytes → ShiftRows → MixColumns → AddRoundKey).

**Functionality:**
Combines four AES transformations in sequence:
1. SubBytes: Non-linear byte substitution using S-box
2. ShiftRows: Row-wise cyclic shifts
3. MixColumns: Column-wise mixing using finite field mathematics
4. AddRoundKey: XOR with round key

This module is instantiated 9 times (for rounds 1-9) in the AES_Encrypt module.

### SubBytes Transformation (subBytes.v & sbox.v)
Implements the non-linear byte substitution step of AES.

**subBytes.v:**
- Applies S-box lookup to each of the 16 bytes in the state
- Fully parallel implementation - all 16 substitutions occur simultaneously

**sbox.v:**
- Contains the AES S-box as a lookup table
- Implemented as a ROM with fixed values per FIPS-197
- 8-bit input, 8-bit output mapping

### ShiftRows Transformation (shiftRows.v)
Implements the row-wise cyclic shift operation.

**Functionality:**
Treats the 128-bit state as a 4x4 matrix of bytes and performs:
- Row 0: No shift
- Row 1: Shift left by 1 byte
- Row 2: Shift left by 2 bytes
- Row 3: Shift left by 3 bytes

The implementation accounts for the bit ordering in the Verilog vector representation.

### MixColumns Transformation (mixColumns.v)
Implements the column mixing operation using finite field multiplication in GF(2^8).

**Functionality:**
Treats each column of the state as a four-term polynomial and multiplies modulo x^4+1 with a fixed polynomial a(x) = {03}x^3 + {01}x^2 + {01}x + {02}

The implementation uses:
- Galois Field multiplication by 2 (xtime function)
- Combination of xtime and XOR operations to achieve the matrix multiplication

### AddRoundKey Transformation (addRoundKey.v)
Implements the XOR operation between the state and round key.

**Functionality:**
Simple bitwise XOR of 128-bit state and 128-bit round key
- Each byte of state is XORed with corresponding byte of round key

## Design Characteristics

### Combinational Nature
The core is purely combinational - outputs depend only on current inputs with no internal state or registers (when viewed at the top level). Registers exist at the interface level in the verification environment for synchronization.

### Resource Utilization (Estimated for FPGA)
- **Look-Up Tables (LUTs):** Primarily used for S-box implementations and logic
- **Flip-Flops:** Only at input/output boundaries for synchronization
- **Block RAM:** Not used (S-box implemented as distributed ROM)
- **DSP Slices:** Not used (finite field multiplication implemented with LUTs)

### Critical Path
The critical path typically runs through:
1. S-box lookup (SubBytes)
2. ShiftRows wiring
3. MixColumns finite field mathematics
4. AddRoundKey XOR
5. Repeated for 10 rounds

### Timing Considerations
- Designed for single-cycle operation at moderate frequencies
- For high-frequency applications, consider adding pipeline registers between rounds
- Maximum frequency depends heavily on target FPGA technology and synthesis options

## Implementation Notes

### Endianness
The implementation assumes a specific byte ordering where:
- State[127:120] represents the first byte (most significant)
- State[7:0] represents the sixteenth byte (least significant)
This matches the typical AES representation where the state is viewed as a column-major 4x4 byte matrix.

### Parameterization
While the modules are parameterized, the current implementation is optimized for AES-128:
- Key size: 128 bits (N=128)
- Number of rounds: 10 (Nr=10)
- Key words: 4 (Nk=4)

To adapt for AES-192 or AES-256 would require adjusting these parameters and potentially modifying the key expansion logic.

### Testability
The modular design facilitates unit testing of each transformation independently, which is leveraged in the verification environment.

## References
- FIPS PUB 197: Advanced Encryption Standard (AES)
- "The Design of Rijndael" by Joan Daemen and Vincent Rijmen
- Various AES implementation guides and FPGA optimization techniques