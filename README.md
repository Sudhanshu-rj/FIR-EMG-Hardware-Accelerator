# EMG Signal Hardware Accelerator (FIR Notch Filter)

## Overview
This repository contains the RTL design, verification environment, and mathematical tooling for a custom **Hardware DSP Accelerator** designed to clean Electromyography (EMG) biopotential signals. 

Targeting a **Xilinx Zynq-7000 SoC**, this IP core implements a highly optimized **51-tap FIR Notch Filter** using a pipelined Multiply-Accumulate (MAC) architecture to eliminate 50 Hz power-line interference while preserving the 30 Hz physiological muscle signal.

## The Engineering Pivot: Resolving Spectral Leakage
Initially, the filter was designed for a 1 kHz ADC sample rate. However, behavioral simulation revealed severe spectral leakage. A 51-tap filter at 1 kHz physically lacks the mathematical resolution to cleanly separate a 30 Hz signal from 50 Hz noise.

**The Solution:** The system architecture was pivoted to employ **Decimation**. By downsampling the input data rate to **200 Hz**, the 51-tap hardware gained the exact frequency resolution needed to draw a razor-sharp notch over the 50 Hz noise. This successfully eliminated the interference without increasing silicon area or power consumption.

## Hardware Architecture
* **Arithmetic:** Q1.15 Signed Fixed-Point (High precision without floating-point overhead).
* **Datapath:** Parameterized Shift-Register Delay Line with a 32-bit Combinational Adder Tree to absorb mathematical bit-growth.
* **Control:** AXI-Stream style handshaking (`valid_in` / `valid_out`), ensuring power-efficient, data-driven parallel execution.

## Performance & Synthesis Metrics (Xilinx Zynq-7020)
* **Clock Frequency:** 50 MHz (20 ns period)
* **Worst Negative Slack (WNS):** +5.803 ns (Timing Closure Achieved)
* **DSP Utilization:** 51 Slices (~23%)
* **Logic Utilization:** < 1% LUTs/FFs
* **Estimated On-Chip Power:** 161 mW

## Repository Structure
* `/rtl/` : Verilog source code for the DSP hardware core.
* `/tb/` : SystemVerilog testbench generating simulated physiological analog waveforms.
* `/scripts/` : MATLAB script for IFFT coefficient generation and fixed-point hardware quantization.
* `/docs/` : Analog waveform proofs and Vivado synthesis/timing reports.

## Verification
Behavioral simulation was performed using Vivado's integrated simulator. The testbench injects a mathematically combined 30 Hz target signal and a 50 Hz noise signal. The analog waveform outputs (available in `/docs`) visually prove the complete isolation and extraction of the 30 Hz frequency component post-pipeline.
