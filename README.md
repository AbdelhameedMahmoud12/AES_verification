# AES Implementation & Verification

This repository contains the RTL design and a UVM-based verification environment for an Advanced Encryption Standard (AES) core. The RTL design is based on the [michaelehab/AES-Verilog](https://github.com/michaelehab/AES-Verilog) repository.

## Table of Contents
- [Overview](#overview)
- [Directory Structure](#directory-structure)
- [Design Documentation](#design-documentation)
- [Verification Documentation](#verification-documentation)
- [API Documentation](#api-documentation)
- [Getting Started](#getting-started)
- [Running the Verification](#running-the-verification)
- [Test Plan](#test-plan)
- [Requirements](#requirements)
- [References](#references)

## Overview

This project implements a fully functional AES-128 encryption core in Verilog RTL, accompanied by a comprehensive Universal Verification Methodology (UVM) testbench. The implementation follows the FIPS-197 standard for AES encryption and includes:

- **RTL Design**: Modular Verilog implementation of AES-128 encryption
- **UVM Verification Environment**: Complete testbench with scoreboarding, reference modeling, and coverage collection
- **Test Sequences**: Comprehensive test suite including random, NIST KAT, boundary condition, and avalanche tests
- **Documentation**: Detailed documentation covering design, verification, and API references

## Directory Structure

```
AES_verification/
├── README.md
├── .gitignore
├── design/
│   ├── AES_Encrypt.v        # Top-level AES encryption module
│   ├── addRoundKey.v        # AddRoundKey transformation
│   ├── encryptRound.v       # Combined round transformation (for rounds 1-9)
│   ├── keyExpansion.v       # Key schedule generation
│   ├── mixColumns.v         # MixColumns transformation
│   ├── sbox.v               # AES S-box lookup table
│   ├── shiftRows.v          # ShiftRows transformation
│   └── subBytes.v           # SubBytes transformation
├── docs/
│   ├── DESIGN.md            # Detailed design documentation
│   ├── VERIFICATION.md      # Verification environment documentation
│   └── API.md               # API reference documentation
└── verification/
    ├── aes_pkg.sv           # AES package with common definitions
    ├── aes_ref_model.sv     # Reference model for scoreboarding
    ├── coverage_report.txt  # Coverage report from last simulation
    ├── intf.sv              # Testbench interface
    ├── my_agent.sv          # UVM agent
    ├── my_driver.sv         # UVM driver
    ├── my_env.sv            # UVM environment
    ├── my_monitor.sv        # UVM monitor
    ├── my_scoreboard.sv     # UVM scoreboard
    ├── my_sequence.sv       # Test sequences
    ├── my_sequence_item.sv  # UVM sequence item (transaction)
    ├── my_sequencer.sv      # UVM sequencer
    ├── my_subscriber.sv     # UVM subscriber (coverage)
    ├── my_test.sv           # Base test
    ├── pack_1.sv            # Additional package
    ├── run.do               # Simulation script
    └── top.sv               # Top-level testbench
```

## Design Documentation

Detailed information about the RTL implementation can be found in [docs/DESIGN.md](docs/DESIGN.md), including:
- Module descriptions and interfaces
- Algorithm implementation details
- Design characteristics and considerations
- Resource utilization estimates

## Verification Documentation

Information about the UVM verification environment is available in [docs/VERIFICATION.md](docs/VERIFICATION.md), covering:
- Testbench architecture and components
- Test sequences and strategies
- Coverage collection methodology
- How to run and extend the verification environment

## API Documentation

Interface and API details are documented in [docs/API.md](docs/API.md), including:
- Top-level module interfaces
- Sub-module interfaces
- UVM transaction-level interface
- Interface signals and timing

## Getting Started

### Prerequisites
- SystemVerilog IEEE 1800-2012 compatible HDL simulator (e.g., ModelSim/Questa, VCS, Xcelium)
- UVM 1.1d or 1.2 library
- Basic knowledge of AES algorithm and UVM methodology

### Files You'll Need
All necessary files are included in this repository. No external dependencies are required beyond a compatible simulator and UVM library.

## Running the Verification

### Quick Start
1. Navigate to the verification directory:
   ```bash
   cd verification
   ```

2. Run the simulation using the provided script:
   ```bash
   vsim -do run.do
   ```
   (For ModelSim/Questa - adjust command for other simulators)

3. Examine the output:
   - Simulation logs will show test progress and results
   - Coverage report will be generated at `coverage_report.txt`
   - Final status will indicate PASSED or FAILED

### Manual Compilation and Simulation
If you prefer to run commands manually:

```bash
# Library compilation
vlib work
vmap work work

# Compile design files
vlog +acc ../design/addRoundKey.v
vlog +acc ../design/subBytes.v
vlog +acc ../design/sbox.v
vlog +acc ../design/shiftRows.v
vlog +acc ../design/mixColumns.v
vlog +acc ../design/keyExpansion.v
vlog +acc ../design/encryptRound.v
vlog +acc ../design/AES_Encrypt.v

# Compile verification files
vlog aes_pkg.sv
vlog intf.sv
vlog pack_1.sv
vlog top.sv
vlog my_test.sv
vlog my_env.sv
vlog my_agent.sv
vlog my_sequencer.sv
vlog my_driver.sv
vlog my_monitor.sv
vlog my_sequencer.sv
vlog my_sequence.sv
vlog my_sequence_item.sv
vlog my_scoreboard.sv
vlog my_subscriber.sv
vlog aes_ref_model.sv

# Run simulation
vsim -c top -voptargs=+acc -coverage +UVM_TESTNAME=my_test -do "run -all; coverage save my_test.ucdb; quit -sim"
vcover report -details my_test.ucdb -output coverage_report.txt
```

## Test Plan

The verification environment executes the following test sequences:

### 1. Random Sequence
- 1000+ random plaintext/key pairs
- Exercises the DUT with varied inputs
- Tests basic functionality across input space

### 2. NIST KAT Sequence
- FIPS-197 Appendix B Known Answer Test
- Plaintext: 3243f6a8885a308d313198a2e0370734
- Key: 2b7e151628aed2a6abf7158809cf4f3c
- Expected Output: 3925841d02dc09fbdc118597196a0b32
- Validates against official test vector

### 3. Boundary Condition Tests
- All-Zeros Sequence: plaintext=0, key=0
- All-Ones Sequence: plaintext=all 1s, key=all 1s
- Tests edge cases and extreme input values

### 4. Avalanche Test Sequences
- Key Avalanche: Flips each bit of the key one at a time (128 tests)
- Plaintext Avalanche: Flips each bit of the plaintext one at a time (128 tests)
- Verifies the avalanche effect - a critical cryptographic property
- Ensures small input changes produce significant output changes

## Requirements

### Software Requirements
- **HDL Simulator**: 
  - ModelSim/Questa (recommended)
  - Alternative: VCS, Xcelium, or other SystemVerilog IEEE 1800-2012 compliant simulator
- **UVM Library**: Version 1.1d or 1.2
- **Operating System**: Linux or Windows (with appropriate simulator)

### Hardware Requirements
- No specific hardware requirements for simulation
- For FPGA synthesis (not covered in this repo):
  - FPGA development board
  - Synthesis tool (Xilinx Vivado, Intel Quartus, etc.)

## References

### Standards
- [FIPS PUB 197: Advanced Encryption Standard (AES)](https://nvlpubs.nist.gov/nistpubs/FIPS/NIST.FIPS.197.pdf)
- [UVM 1.2 Class Reference](https://www.accellera.org/downloads/standards/uvm)

### Related Projects
- Original RTL design: [michaelehab/AES-Verilog](https://github.com/michaelehab/AES-Verilog)
- UVM Tutorial: [Accellera UVM Resources](https://www.accellera.org/downloads/standards/uvm)

### Books and Papers
- "Principles of CMOS VLSI Design" by Weste and Harris
- "Digital Design and Computer Architecture" by Harris and Harris
- Various papers on AES FPGA implementations

## Contributing

Contributions to improve the design, verification, or documentation are welcome. Please feel free to:
1. Fork the repository
2. Make your changes
3. Submit a pull request

## License

This project is open source and available under the [MIT License](LICENSE).

## Acknowledgments

- The original RTL design is based on work by [michaelehab](https://github.com/michaelehab)
- UVM methodology and training materials from Accellera
- Open source hardware verification community