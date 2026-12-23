# histogram-hls-optimization
Hardware implementation and optimization of histogram computation using High-Level Synthesis (HLS).
# Hardware Acceleration of Histogram Computation Using HLS

## Overview

This project focuses on the hardware implementation and optimization of a histogram computation algorithm using High-Level Synthesis (HLS).

The design processes 128 input samples, each 8 bits wide, and calculates the frequency of valid values ranging from 0 to 15 across 16 histogram bins. Invalid input values are ignored.

The main objective is to explore different HLS optimization techniques and evaluate their impact on hardware performance and FPGA resource utilization.

## Design Specifications

- Input Size: 128 samples
- Input Width: 8 bits
- Number of Histogram Bins: 16
- Valid Input Range: 0–15
- Invalid Values: 16–255

## Implementation

The histogram algorithm was initially developed in C and synthesized into RTL using Xilinx Vivado HLS 2019.1.

Four hardware architectures were implemented and evaluated:

1. **Baseline:** Original implementation without optimization directives.
2. **Pipeline:** Application of HLS pipelining directives.
3. **Array Partitioning + Pipeline:** Complete partitioning of the histogram array combined with pipelining.
4. **Loop Unrolling (Factor 4) + Array Partitioning:** Additional loop unrolling to explore increased hardware parallelism.

## Performance Comparison

The synthesized architectures were evaluated based on latency, clock period, and FPGA resource utilization.

| Architecture | Latency (Cycles) | LUT | FF |
|---|---:|---:|---:|
| Baseline | 402 | 189 | 31 |
| Pipeline | 276 | 214 | 35 |
| Partition + Pipeline | 148 | 477 | 20 |
| Unroll ×4 + Partition | 135 | 1158 | 53 |

All four implementations reported zero BRAM_18K and DSP48E utilization.

### Key Observations

- Pipelining reduced the baseline latency from 402 to 276 cycles.
- Combining complete array partitioning with pipelining reduced latency to 148 cycles, achieving approximately 63.2% improvement over the baseline.
- Adding loop unrolling with a factor of 4 further reduced latency to 135 cycles, but significantly increased LUT utilization.
- The results demonstrate the trade-off between execution latency and hardware resource consumption.

The Partition + Pipeline architecture was selected for the final RTL implementation as a more balanced solution.

## RTL Verification

A VHDL testbench was developed to verify the generated RTL design.

Five test scenarios were considered:

1. Uniform distribution of valid input values.
2. Identical input values.
3. Mixed valid and invalid input values.
4. All input values outside the valid range.
5. Deterministic pseudo-random input data generated using an 8-bit LFSR.

The testbench models the input memory, histogram storage, and HLS control signals, including `ap_start`, `ap_done`, and `ap_ready`.

## Tools & Technologies

- C Programming
- High-Level Synthesis (HLS)
- Xilinx Vivado HLS 2019.1
- Xilinx Vivado
- VHDL
- RTL Simulation
- FPGA Resource Analysis

## Key Concepts

- Hardware Optimization
- High-Level Synthesis
- Pipelining
- Array Partitioning
- Loop Unrolling
- RTL Verification
- FPGA Resource Utilization

## Project Context

Academic project – FPGA-Based Systems Design

Alzahra University

