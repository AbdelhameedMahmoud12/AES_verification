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

## Requirements

- SystemVerilog IEEE 1800-2012 compatible HDL simulator (ModelSim/Questa, VCS, Xcelium)
- UVM 1.1d or 1.2 library