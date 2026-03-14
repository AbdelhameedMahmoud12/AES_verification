# AES Core API Documentation

This document describes the interfaces and APIs of the AES encryption core implementation.

## Top-Level Module: AES_Encrypt

### Module Signature
```verilog
module AES_Encrypt#(parameter N=128,parameter Nr=10,parameter Nk=4)(
    input  [127:0] in,      // Plaintext input
    input  [N-1:0] key,     // Encryption key
    output [127:0] out      // Ciphertext output
);
```

### Parameters
| Parameter | Default Value | Description |
|-----------|---------------|-------------|
| N         | 128           | Key size in bits (128 for AES-128) |
| Nr        | 10            | Number of rounds (10 for AES-128) |
| Nk        | 4             | Number of 32-bit words in key (4 for AES-128) |

### Ports
| Port | Direction | Width | Description |
|------|-----------|-------|-------------|
| in   | Input     | 128-bit | Plaintext input block |
| key  | Input     | N-bit  | Encryption key (128-bit for AES-128) |
| out  | Output    | 128-bit | Ciphertext output block |

### Functional Description
The AES_Encrypt module implements the AES encryption algorithm according to FIPS-197 standard. It accepts a 128-bit plaintext block and a 128-bit key, producing a 128-bit ciphertext block after 10 rounds of processing (for AES-128).

The module implements:
1. Initial AddRoundKey operation
9. Rounds of SubBytes, ShiftRows, MixColumns, and AddRoundKey
10. Final round of SubBytes, ShiftRows, and AddRoundKey (no MixColumns)

## Sub-Modules

### 1. Key Expansion (`keyExpansion.v`)
Expands the cipher key into a key schedule.

**Interface:**
```verilog
module keyExpansion #(parameter Nk=4, parameter Nr=10)(
    input  [N*32-1:0] key,                    // Input key
    output [((128*(Nr+1))-1):0] fullkeys      // Expanded keys
);
```

### 2. Add Round Key (`addRoundKey.v`)
XORs the state with a round key.

**Interface:**
```verilog
module addRoundKey(
    input  [127:0] in,        // Input state
    output [127:0] out,       // Output state
    input  [127:0] key        // Round key
);
```

### 3. SubBytes (`subBytes.v`)
Applies the AES S-box to each byte of the state.

**Interface:**
```verilog
module subBytes(
    input  [127:0] in,   // Input state
    output [127:0] out   // Output state
);
```

### 4. ShiftRows (`shiftRows.v`)
Performs row-wise cyclic shifts on the state.

**Interface:**
```verilog
module shiftRows(
    input  [127:0] in,   // Input state
    output [127:0] out   // Output state
);
```

### 5. MixColumns (`mixColumns.v`)
Performs column-wise mixing using finite field multiplication.

**Interface:**
```verilog
module mixColumns(
    input  [127:0] in,   // Input state
    output [127:0] out   // Output state
);
```

### 6. Encryption Round (`encryptRound.v`)
Combines SubBytes, ShiftRows, MixColumns, and AddRoundKey for rounds 1-9.

**Interface:**
```verilog
module encryptRound(
    input  [127:0] in,        // Input state
    input  [127:0] key,       // Round key
    output [127:0] out        // Output state
);
```

### 7. S-Box (`sbox.v`)
Contains the AES substitution box lookup table.

**Interface:**
```verilog
module sbox(
    input  [7:0] in,   // Input byte
    output [7:0] out   // Output byte (S-box lookup)
);
```

## Interface Signals (Verification)

The verification environment uses a SystemVerilog interface to connect the testbench to the DUT.

### Interface: `intf.sv`

**Signals:**
| Signal | Direction | Width | Description |
|--------|-----------|-------|-------------|
| clk    | Input     | 1-bit | Clock signal |
| in     | Input     | 128-bit | Plaintext input to DUT |
| key    | Input     | 128-bit | Encryption key to DUT |
| out    | Output    | 128-bit | Ciphertext output from DUT |
| valid  | Input     | 1-bit | Handshake signal indicating valid input |

**Clocking Block:**
- `cb`: Synchronous clocking block @(posedge clk)
  - Drives: in, key, valid
  - Samples: out

**Modports:**
- `DRV`: For driver (can drive inputs, clock input)
- `MON`: For monitor (clock input, input sampling)

## Transaction-Level Interface (UVM)

The verification environment uses UVM sequence items to abstract the pin-level interface.

### Sequence Item: `my_sequence_item.sv`

**Fields:**
| Field | Type | Direction | Description |
|-------|------|-----------|-------------|
| plaintext | rand bit [127:0] | Randomized | Input plaintext to encrypt |
| key | rand bit [127:0] | Randomized | Encryption key |
| ciphertext | bit [127:0] | Observed | Output ciphertext from DUT |

## Usage Examples

### Direct Module Instantiation
```verilog
// Instantiate AES core
AES_Encrypt #(.N(128), .Nr(10), .Nk(4)) aes_inst (
    .in   (plaintext_input),
    .key  (encryption_key),
    .out  (ciphertext_output)
);
```

### Testbench Usage (UVM Sequence)
```systemverilog
// Create and randomize a transaction
my_sequence_item txn = my_sequence_item::type_id::create("txn");
assert(txn.randomize()) else `uvm_error("SEQ", "Randomization failed!");

// Send to DUT via sequencer
start_item(txn);
  txn.plaintext = 128'h3243f6a8885a308d313198a2e0370734;
  txn.key       = 128'h2b7e151628aed2a6abf7158809cf4f3c;
finish_item(txn);

// Monitor will capture the output in txn.ciphertext
```

## Timing Diagram

The AES core is combinational with registered inputs/outputs through the interface:

```
clk:      __|‾‾|__|‾‾|__|‾‾|__|‾‾|__|‾‾|__|‾‾|__|‾‾|__|‾‾|
in:       XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
key:      XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
valid:    ________________________‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾
out:      XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
                                          ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
                                          Valid output appears after combinational delay
```

Notes:
- Inputs are sampled on the rising edge of clk when valid is high
- Output becomes available after combinational logic delay
- No internal pipelining - each encryption is a combinational process