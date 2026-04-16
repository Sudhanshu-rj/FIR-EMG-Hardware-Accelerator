`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Project: EMG Signal DSP Accelerator
// Module Name: FIR_EMG_Accelerator
// Description: 51-Tap 50 Hz Notch Filter (Downsampled to 200 Hz)
// Optimized for: Xilinx Zynq-7000 (xc7z020)
//////////////////////////////////////////////////////////////////////////////////

module FIR_EMG_Accelerator #(
    parameter TAPS = 51,            
    parameter DATA_WIDTH = 16,      
    parameter COEFF_WIDTH = 16,     
    parameter ACCUM_WIDTH = 32      
)(
    input wire clk,                 // System Clock (50 MHz)
    input wire rst_n,               // Active-low asynchronous reset
    input wire signed [DATA_WIDTH-1:0] data_in,
    input wire data_in_valid,       // Pulsed high at 200 Hz sample rate
    
    output reg signed [ACCUM_WIDTH-1:0] data_out,
    output reg data_out_valid
);

    // --- 1. Filter Coefficients (200 Hz Downsampled Notch) ---
    reg signed [COEFF_WIDTH-1:0] tap [0:TAPS-1];
    
    initial begin
        tap[  0] = 16'h0000; tap[  1] = 16'h002B; tap[  2] = 16'h0000;
        tap[  3] = 16'hFFDF; tap[  4] = 16'h0000; tap[  5] = 16'h0000;
        tap[  6] = 16'h0000; tap[  7] = 16'h0058; tap[  8] = 16'h0000;
        tap[  9] = 16'hFEF9; tap[ 10] = 16'h0000; tap[ 11] = 16'h0222;
        tap[ 12] = 16'h0000; tap[ 13] = 16'hFC55; tap[ 14] = 16'h0000;
        tap[ 15] = 16'h058D; tap[ 16] = 16'h0000; tap[ 17] = 16'hF864;
        tap[ 18] = 16'h0000; tap[ 19] = 16'h099B; tap[ 20] = 16'h0000;
        tap[ 21] = 16'hF4B9; tap[ 22] = 16'h0000; tap[ 23] = 16'h0C64;
        tap[ 24] = 16'h0000; tap[ 25] = 16'h7309; tap[ 26] = 16'h0000;
        tap[ 27] = 16'h0C64; tap[ 28] = 16'h0000; tap[ 29] = 16'hF4B9;
        tap[ 30] = 16'h0000; tap[ 31] = 16'h099B; tap[ 32] = 16'h0000;
        tap[ 33] = 16'hF864; tap[ 34] = 16'h0000; tap[ 35] = 16'h058D;
        tap[ 36] = 16'h0000; tap[ 37] = 16'hFC55; tap[ 38] = 16'h0000;
        tap[ 39] = 16'h0222; tap[ 40] = 16'h0000; tap[ 41] = 16'hFEF9;
        tap[ 42] = 16'h0000; tap[ 43] = 16'h0058; tap[ 44] = 16'h0000;
        tap[ 45] = 16'h0000; tap[ 46] = 16'h0000; tap[ 47] = 16'hFFDF;
        tap[ 48] = 16'h0000; tap[ 49] = 16'h002B; tap[ 50] = 16'h0000;
    end

    // --- 2. Internal Hardware Registers ---
    reg signed [DATA_WIDTH-1:0]  delay_line [0:TAPS-1];
    reg signed [ACCUM_WIDTH-1:0] mult_pipeline [0:TAPS-1];
    reg valid_pipeline;
    
    // Declarations for loops (Outside always block for Synthesis)
    integer i, j;
    reg signed [ACCUM_WIDTH-1:0] temp_sum;

    // --- 3. Sequential Logic Path ---
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            valid_pipeline <= 0;
            data_out       <= 0;
            data_out_valid <= 0;
            for (i = 0; i < TAPS; i = i + 1) begin
                delay_line[i]    <= 0;
                mult_pipeline[i] <= 0;
            end
        end else begin
        
            // Stage 1 & 2: Data Shifting & Multiplication
            if (data_in_valid) begin
                delay_line[0] <= data_in;
                for (i = 1; i < TAPS; i = i + 1) begin
                    delay_line[i] <= delay_line[i-1];
                end
                
                for (i = 0; i < TAPS; i = i + 1) begin
                    mult_pipeline[i] <= tap[i] * delay_line[i];
                end
                valid_pipeline <= 1;
            end else begin
                valid_pipeline <= 0;
            end
            
            // Stage 3: Accumulation
            if (valid_pipeline) begin
                temp_sum = 0; 
                for (j = 0; j < TAPS; j = j + 1) begin
                    temp_sum = temp_sum + mult_pipeline[j];
                end
                data_out       <= temp_sum;
                data_out_valid <= 1;
            end else begin
                data_out_valid <= 0;
            end
            
        end
    end

endmodule