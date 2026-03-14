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

## Part 3: Interface Signals (Verification)

The verification environment uses a SystemVerilog interface to connect the testbench to the DUT. This interface defines the protocol and timing requirements for communication between the UVM testbench and the AES core.

### Interface: `intf.sv`

**Signal Descriptions:**
| Signal | Direction | Width | Description | Timing Details |
|--------|-----------|-------|-------------|----------------|
| clk    | Input     | 1-bit | Clock signal | Rising edge triggered |
| in     | Input     | 128-bit | Plaintext input to DUT | Sampled on rising edge of clk when valid is high |
| key    | Input     | 128-bit | Encryption key to DUT | Sampled on rising edge of clk when valid is high |
| out    | Output    | 128-bit | Ciphertext output from DUT | Valid after combinational delay from inputs |
| valid  | Input     | 1-bit | Handshake signal indicating valid input | Must be high for one clock cycle to indicate valid in/key |

**Clocking Block:**
- `cb`: Synchronous clocking block @(posedge clk)
  - Drives: in, key, valid (driven by testbench/Driver)
  - Samples: out (sampled by Monitor)

**Modports:**
- `DRV`: For driver (can drive inputs, clock input) - Used by UVM driver
- `MON`: For monitor (clock input, input sampling) - Used by UVM monitor

### Protocol Timing Details

The interface follows a simple handshake protocol:

1. **Data Valid Indication**: The testbench asserts `valid` high for one clock cycle to indicate that `in` and `key` contain valid data
2. **Input Sampling**: The AES core samples `in` and `key` on the rising edge of `clk` when `valid` is high
3. **Output Availability**: The AES core produces `out` after a combinational delay from the sampled inputs
4. **Output Capture**: The testbench monitors `out` on subsequent clock cycles (typically the next rising edge after input sampling)

**Timing Diagram Detail:**
```
clk:      ___‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾
in:       XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
key:      XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
valid:    ________________________‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾
out:      XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
                                          ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
                                          Valid output appears after combinational delay from sampled inputs
```

### Electrical Characteristics

- **Input Capacitance**: Standard CMOS input loading
- **Output Drive Strength**: Sufficient for typical FPGA routing loads
- **Setup/Hold Times**: Defined by the AES core's combinational logic delay
- **Clock Frequency**: Limited by the critical path through the AES core (SubBytes → ShiftRows → MixColumns → AddRoundKey)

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

## Part 5: Performance and Resource Considerations

### Timing Characteristics

**Combinational Delay:**
The AES core is purely combinational between input sampling and output availability. The critical path determines the maximum operating frequency:

1. **Input Registration**: Inputs sampled on rising edge of clk
2. **Computational Delay**: 
   - SubBytes (S-box lookup)
   - ShiftRows (routing)
   - MixColumns (GF(2^8) arithmetic)
   - AddRoundKey (XOR)
   - Repeated for 10 rounds (AES-128)
3. **Output Availability**: Result appears after combinational delay from inputs

**Typical Path Delay Components:**
- S-box lookup: ~1-2 logic levels
- ShiftRows: Wire routing only
- MixColumns: ~3-4 logic levels (GF multiplication)
- AddRoundKey: 1 logic level (XOR)
- Per round: ~6-8 logic levels
- Total (10 rounds): ~60-80 logic levels

**Maximum Frequency Estimate:**
Actual achievable frequency depends on:
- Target FPGA technology (speed grade)
- Synthesis optimization settings
- Place and route quality
- Typical range: 100-300 MHz for mid-range FPGAs

### Resource Utilization (FPGA Implementation Approximates)

**Look-Up Tables (LUTs):**
- S-box implementations: Primary consumer
- Each S-box: ~16-32 LUTs (depending on encoding and optimization)
- 16 S-boxes per round × 10 rounds + key expansion: ~2,500-4,000 LUTs
- Control logic and routing: ~500-1,000 LUTs
- **Total**: ~3,000-5,000 LUTs

**Flip-Flops (FFs):**
- Input registers: 128 (plaintext) + 128 (key) + 1 (valid) = 257
- Output registers: 128 (ciphertext)
- Pipeline registers (if added): Variable
- Key expansion registers: 1408 (for full key schedule)
- **Total**: ~1,800-2,000 FFs (without pipelining)

**Memory Resources:**
- Block RAM: Not used (S-box implemented as distributed ROM)
- Distributed ROM: Used for S-box tables (~2 KB)
- **Total Block RAM**: 0 blocks
- **Total Distributed RAM**: ~2 KB

### Pipelining Options

For higher frequency applications, the design can be pipelined:

**Stage 1**: Input sampling + Round 0 AddRoundKey
**Stage 2**: Rounds 1-3 transformations
**Stage 3**: Rounds 4-6 transformations
**Stage 4**: Rounds 7-9 transformations
**Stage 5**: Final round (SubBytes, ShiftRows, AddRoundKey)

**Benefits**:
- Increased maximum frequency (typically 2-5x)
- Better timing closure in large FPGAs
- Higher throughput for sustained operations

**Trade-offs**:
- Increased latency (5 clock cycles vs 0 combinational)
- Additional register resources (~128×5 = 640 FFs)
- More complex control logic

### Power Consumption Considerations

**Dynamic Power**:
- Dominated by switching activity in datapath
- S-box and MixColumns contribute significantly
- Activity factor depends on input data pattern
- Typical: 10-50 mW at 100 MHz (technology dependent)

**Static Power**:
- Minimal for combinational core
- Primarily from register leakage
- Scales with FF count and technology node

**Optimization Opportunities**:
- Clock gating for idle periods
- S-box power balancing (if security-critical)
- Glitch reduction in arithmetic units

### Area/Performance Trade-offs

**Area-Optimized Implementation**:
- Minimal sharing of resources
- Fully parallel S-boxes
- Standard cell library mapping
- Target: Smallest footprint

**Performance-Optimized Implementation**:
- Pipelined stages
- Optimized S-box encoding
- Aggressive timing-driven synthesis
- Target: Maximum frequency

**Balanced Implementation** (Current):
- Combinational core with registered I/O
- Moderate resource usage
- Good frequency for most applications
- Simple control logic

### Design for Testability (DFT) Features

**Built-In Self-Test (BIST) Hooks**:
- The modular design facilitates unit testing
- Each transformation can be independently verified
- Known answer tests (like NIST KAT) validate correctness

**Scan Chain Compatibility**:
- All registers are flip-flop based
- Compatible with standard scan insertion
- No latches or clock gating in core logic

**Observability Points**:
- Intermediate state values available through hierarchy
- Round outputs accessible for debugging
- Key schedule visible for validation

### Synthesis Recommendations

**For FPGA Implementation**:
```
# Generic synthesis commands (technology-specific)
synthesize -flatten -fsm_extract
retime -verify  # If pipelining added
map -speed X    # Where X depends on timing requirements
place_and_route
```

**For ASIC Implementation**:
- Add scan chains during DFT insertion
- Consider clock gating for power reduction
- Verify timing corners (slow/slow, fast/fast, etc.)
- Perform power analysis with representative vectors

### Portability Notes

**Technology Independence**:
- Pure RTL description
- No technology-specific primitives
- Synthesizable to FPGA, ASIC, or structured ASIC

**Parameterization**:
- Key size (N): Currently fixed at 128 for AES-128
- Rounds (Nr): Currently fixed at 10 for AES-128
- Key words (Nk): Currently fixed at 4 for AES-128
- To support AES-192/AES-256: Adjust parameters and verify key expansion

**Coding Standards**:
- Sensitive to reset (asynchronous/synchronous based on target)
- Uses blocking combinational assignments appropriately
- Non-blocking assignments for sequential logic
- Avoids latches through complete case/if statements