# AES UVM Verification Environment

This document describes the UVM-based verification environment for the AES encryption core.

## Overview

The verification environment follows the Universal Verification Methodology (UVM) and consists of standard UVM components that work together to verify the functionality of the AES core through various test scenarios.

## Testbench Architecture

```
┌─────────────────┐
│     TEST        │◄── my_test.sv
└─────────────────┘
          │
          ▼
┌─────────────────┐
│   SEQUENCER     │◄── my_sequencer.sv
└─────────────────┘
          │
          ▼
┌─────────────────┐     ┌─────────────────┐
│   DRIVER        │◄──► │   SEQUENCE      │◄── my_sequence.sv, my_sequence_item.sv
└─────────────────┘     └─────────────────┘
          │
          ▼
┌─────────────────┐
│   INTERFACE     │◄── intf.sv
└─────────────────┘
          │
          ▼
┌─────────────────┐
│      DUT        │◄── AES_Encrypt.v and submodules
└─────────────────┘
          │
          ▼
┌─────────────────┐
│   MONITOR       │◄── my_monitor.sv
└─────────────────┘
          │
          ▼
┌─────────────────┐
│   SCOREBOARD    │◄── my_scoreboard.sv
└─────────────────┘
          │
          ▼
┌─────────────────┐
│ REFERENCE MODEL │◄── aes_ref_model.sv
└─────────────────┘
```

## Part 1: UVM Testbench Architecture Deep Dive

### Component Responsibilities and Interactions

#### Test (`my_test.sv`)
The test class serves as the entry point for the verification environment. It:
- Instantiates the environment (`my_env`) during the build phase
- Launches the main sequence (`main_sequence`) during the run phase
- Manages test synchronization using UVM phase objections
- Provides a hook for test-specific configuration through parameters or command-line plusargs

#### Environment (`my_env.sv`)
The environment acts as a container that:
- Instantiates and connects all verification components (agent, subscriber)
- Provides configuration interfaces for customizing component behavior
- Implements hierarchical UVM phasing to ensure proper initialization and cleanup
- Can be extended or reused in larger testbenches through UVM factory overrides

#### Agent (`my_agent.sv`)
The agent follows the UVM agent pattern with:
- **Configurable Modes**: Can operate in active (sequencer/driver/monitor) or passive (monitor-only) mode
- **Hierarchical Encapsulation**: Groups related components (sequencer, driver, monitor) for reuse
- **TLM Connections**: Uses UVM TLM ports to connect sequencer to driver
- **Configuration Propagation**: Passes configuration objects to child components

#### Sequencer (`my_sequencer.sv`)
The sequencer controls stimulus flow by:
- Arbitrating between multiple sequences using UVM's built-in arbitration mechanisms
- Providing sequence item routing from sequences to driver
- Supporting both random and directed stimulus generation
- Enabling sequence layering and virtual sequences for complex scenarios

#### Driver (`my_driver.sv`)
The driver translates UVM transactions to pin-level activity through:
- **Protocol Awareness**: Understands the interface timing requirements
- **Handshake Management**: Properly handles the valid signal protocol
- **Cycle-Accurate Driving**: Ensures inputs are applied at correct clock edges
- **Response Handling**: Can be extended to handle DUT responses if needed

#### Monitor (`my_monitor.sv`)
The monitor observes and captures DUT activity by:
- **Protocol Checking**: Validates that observed activity follows expected protocols
- **Data Collection**: Captures all relevant signals and associates them with timestamps
- **Transaction Creation**: Converts pin-level activity to UVM transactions
- **Performance Metrics**: Can collect timing and throughput information

#### Sequence Item (`my_sequence_item.sv`)
The transaction object defines:
- **Randomizable Fields**: Plaintext and key are randomized for stimulus generation
- **Observed Fields**: Ciphertext is captured from the DUT for verification
- **Utility Methods**: Copy, compare, print, and pack/unpack methods for debugging
- **Extension Hooks**: Can be extended for additional transaction types

#### Scoreboard (`my_scoreboard.sv`)
The scoreboard ensures correctness by:
- **Transaction FIFO**: Maintains separate FIFOs for expected and actual transactions
- **Reference Modeling**: Uses `aes_ref_model.sv` to generate expected outputs
- **Comparison Logic**: Performs field-by-field comparison with configurable error handling
- **Error Tracking**: Maintains error counts and provides detailed error reporting
- **Final Reporting**: Provides pass/fail status at end of test

#### Reference Model (`aes_ref_model.sv`)
The golden reference provides:
- **Functional Equivalence**: Implementing AES encryption exactly as per FIPS-197
- **Predictable Behavior**: Deterministic outputs for given inputs
- **Debug Visibility**: Intermediate values available for waveform debugging
- **Performance Optimization**: Efficient implementation suitable for simulation

#### Subscriber (`my_subscriber.sv`)
The coverage collector enables:
- **Functional Coverage**: Collects covergroups for key functionality
- **Code Coverage Integration**: Works with simulator code coverage tools
- **Custom Metrics**: Can be extended to collect domain-specific metrics
- **Threshold Checking**: Can fail tests if coverage goals aren't met

### Communication Flow

1. **Stimulus Generation**: Sequences generate `my_sequence_item` objects
2. **Transaction Routing**: Sequencer sends items to driver via TLM connection
3. **Pin-Level Activity**: Driver toggles interface signals according to transactions
4. **DUT Processing**: AES core processes inputs and produces outputs
5. **Observation**: Monitor captures interface activity and creates transactions
6. **Verification**: Scoreboard compares monitor transactions with reference model outputs
7. **Coverage Collection**: Subscriber observes transactions for coverage metrics

## Components Description

### Test (`my_test.sv`)
- Base test class that creates and runs the verification environment
- Instantiates the environment and launches the main sequence
- Manages test lifecycle through UVM phases

### Environment (`my_env.sv`)
- Contains and connects all verification components
- Instantiates the agent and subscriber

### Agent (`my_agent.sv`)
- Contains the sequencer, driver, and monitor
- Provides configurability for active/passive modes

### Sequencer (`my_sequencer.sv`)
- Controls the flow of sequences to the driver
- Sequences generate stimulus (transaction objects)

### Driver (`my_driver.sv`)
- Drives signals to the DUT via the interface based on sequence items
- Converts UVM transactions to pin-level activity

### Monitor (`my_monitor.sv`)
- Observes and captures signal activity from the DUT interface
- Converts pin-level activity to UVM transactions for the scoreboard

### Sequence Item (`my_sequence_item.sv`)
- Defines the transaction object structure
- Contains randomized plaintext and key fields, and observed ciphertext

### Sequences (`my_sequence.sv`)
Various test sequences that generate different types of stimulus:
- Random sequence: 1000+ random plaintext/key pairs
- NIST KAT sequence: FIPS-197 Appendix B known answer test
- All-zeros/all-ones sequences: Boundary condition tests
- Avalanche sequences: Test sensitivity to single-bit changes in key/plaintext

### Scoreboard (`my_scoreboard.sv`)
- Compares DUT output with expected results from reference model
- Maintains pass/fail status and error counting

### Reference Model (`aes_ref_model.sv`)
- Functional model of AES encryption implemented in SystemVerilog
- Used as golden reference for verifying DUT correctness
- Implements all AES transformations: SubBytes, ShiftRows, MixColumns, AddRoundKey, Key Expansion

### Subscriber (`my_subscriber.sv`)
- Collects coverage information during simulation
- Can be extended to collect functional coverage metrics

## Running Tests

The verification environment can be run using the provided script:

```bash
# Navigate to verification directory
cd verification

# Run simulation with ModelSim/Questa
vsim -do run.do
```

The `run.do` script performs the following steps:
1. Compiles all design and verification files
2. Runs the simulation with UVM test `my_test`
3. Executes all sequences (random, NIST KAT, boundary, avalanche tests)
4. Generates coverage report

## Test Sequences Explained

### 1. Random Sequence
Generates 1000+ random plaintext and key pairs to thoroughly exercise the DUT with varied inputs.

### 2. NIST KAT Sequence
Tests the DUT against the known answer test vector from FIPS-197 Appendix B:
- Plaintext: 3243f6a8885a308d313198a2e0370734
- Key: 2b7e151628aed2a6abf7158809cf4f3c
- Expected Output: 3925841d02dc09fbdc118597196a0b32

### 3. Boundary Condition Sequences
- All-Zeros: Tests with plaintext=0, key=0
- All-Ones: Tests with plaintext=all 1s, key=all 1s

### 4. Avalanche Test Sequences
These test the avalanche effect - a critical cryptographic property where changing a single input bit should change approximately half of the output bits:
- Key Avalanche: Flips each bit of the key one at a time while keeping plaintext constant
- Plaintext Avalanche: Flips each bit of the plaintext one at a time while keeping key constant

## Coverage Collection

The environment includes a subscriber for collecting coverage data. Coverage reports are generated at the end of simulation and saved to `coverage_report.txt`.

## Part 2: Detailed Test Sequence Analysis

### 1. Random Sequence (`random_sequence`)
**Purpose**: Exhaustive input space exercise
**Configuration**: 
- `num_transactions`: Default 1000, configurable via plusargs or direct assignment
**Randomization Constraints**:
- Plaintext: Fully random 128-bit values
- Key: Fully random 128-bit values
**Coverage Goals**:
- Achieve uniform distribution across input space
- Exercise all S-box input combinations
- Test key expansion with varied key patterns
**Typical Findings Detected**:
- Stuck-at faults in data paths
- Incorrect handling of specific input patterns
- Timing-related issues in combinational logic

### 2. NIST KAT Sequence (`nist_kat_sequence`)
**Purpose**: Formal validation against standard test vectors
**Test Vector Source**: FIPS-197 Appendix B
**Values**:
- Plaintext: 3243f6a8885a308d313198a2e0370734
- Key: 2b7e151628aed2a6abf7158809cf4f3c
- Expected Ciphertext: 3925841d02dc09fbdc118597196a0b32
**Validation Scope**:
- Confirms correct implementation of all AES transformations
- Validates key expansion for standard test key
- Tests specific data-dependent paths in the algorithm
**Importance**: 
- Required for cryptographic module validation
- Baseline regression test for algorithm correctness
- Reference for third-party validation efforts

### 3. Boundary Condition Sequences
#### All-Zeros Sequence (`all_zeros_sequence`)
**Purpose**: Test minimum values and zero handling
**Values**:
- Plaintext: 128'h00000000000000000000000000000000
- Key: 128'h00000000000000000000000000000000
**Specific Tests**:
- Zero key expansion (all round keys should be zero)
- Zero data path through S-box (S-box(0) = 0x63)
- Proper handling of zero in finite field operations
**Failure Indicators**:
- Incorrect S-box implementation
- Errors in key scheduling logic
- Problems with GF(2^8) arithmetic

#### All-Ones Sequence (`all_ones_sequence`)
**Purpose**: Test maximum values and overflow handling
**Values**:
- Plaintext: 128'hffffffffffffffffffffffffffffffff
- Key: 128'hffffffffffffffffffffffffffffffff
**Specific Tests**:
- Maximum values in all data paths
- Carry propagation in additive operations
- S-box behavior at boundary (S-box(255) = 0x16)
**Failure Indicators**:
- Overflow/addition errors in key expansion
- Incorrect handling of MSB in shift operations
- Saturation errors in arithmetic units

### 4. Avalanche Test Sequences
#### Key Avalanche Sequence (`key_avalanche_sequence`)
**Purpose**: Validate key sensitivity (avalanche property)
**Methodology**:
1. Establish baseline with fixed plaintext and key
2. For each bit position i (0-127):
   - Flip bit i in the key
   - Keep plaintext constant
   - Measure output difference
**Expected Result**: Changing any single key bit should change approximately 64 output bits (50%)
**Cryptographic Significance**:
- Ensures key diffusion throughout the algorithm
- Tests resistance to related-key attacks
- Validates proper key scheduling implementation
**Implementation Details**:
- Uses same base plaintext: 3243f6a8885a308d313198a2e0370734
- Uses same base key: 2b7e151628aed2a6abf7158809cf4f3c
- Executes 128 + 1 transactions (baseline + 128 flipped-key tests)

#### Plaintext Avalanche Sequence (`plaintext_avalanche_sequence`)
**Purpose**: Validate plaintext sensitivity (avalanche property)
**Methodology**:
1. Establish baseline with fixed plaintext and key
2. For each bit position i (0-127):
   - Flip bit i in the plaintext
   - Keep key constant
   - Measure output difference
**Expected Result**: Changing any single plaintext bit should change approximately 64 output bits (50%)
**Cryptographic Significance**:
- Ensures plaintext diffusion throughout the algorithm
- Tests resistance to differential cryptanalysis
- Validates proper implementation of confusion and diffusion
**Implementation Details**:
- Uses same base plaintext: 3243f6a8885a308d313198a2e0370734
- Uses same base key: 2b7e151628aed2a6abf7158809cf4f3c
- Executes 128 + 1 transactions (baseline + 128 flipped-plaintext tests)

### Sequence Execution Order and Reporting
The `main_sequence` executes all test sequences in this order:
1. Random sequence (statistical validation)
2. NIST KAT sequence (formal validation)
3. All-zeros sequence (boundary test)
4. All-ones sequence (boundary test)
5. Key avalanche sequence (security property)
6. Plaintext avalanche sequence (security property)

**Reporting Mechanism**:
- Each sequence logs start/end messages with `uvm_info`
- Scoreboard tracks and reports any mismatches
- Final test status determined by scoreboard error count
- Coverage report generated at simulation end

### Extending the Test Suite
To add new test sequences:
1. Create new class extending `uvm_sequence #(my_sequence_item)`
2. Implement `body()` method with transaction generation logic
3. Randomize and send sequence items via `start_item`/`finish_item`
4. Add sequence instance to `main_sequence`
5. Execute sequence using `start(m_sequencer)`
6. Consider adding sequence-specific coverage in subscriber

### Debugging Test Failures
When a test fails:
1. Check scoreboard output for expected vs. actual values
2. Examine waveform to verify interface timing
3. Confirm reference model matches DUT for failing transaction
4. Isolate failing transformation unit if possible
5. Check for reset conditions or initialization issues

## Requirements

- SystemVerilog IEEE 1800-2012 compatible HDL simulator (ModelSim/Questa, VCS, Xcelium)
- UVM 1.1d or 1.2 library