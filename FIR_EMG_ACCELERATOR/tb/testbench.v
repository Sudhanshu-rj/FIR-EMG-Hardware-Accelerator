`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Testbench: Physiological Signal Generator & FIR Verification
// Simulates a 50 MHz FPGA clock and 200 Hz ADC Sample Rate
//////////////////////////////////////////////////////////////////////////////////

module testbench();

    // --- 1. UUT Connections ---
    reg clk;
    reg rst_n;
    reg signed [15:0] data_in;
    reg data_in_valid;
    wire signed [31:0] data_out;
    wire data_out_valid;

    // --- 2. Instantiate the Filter ---
    FIR_EMG_Accelerator #(
        .TAPS(51),
        .DATA_WIDTH(16),
        .COEFF_WIDTH(16),
        .ACCUM_WIDTH(32)
    ) uut (
        .clk(clk),
        .rst_n(rst_n),
        .data_in(data_in),
        .data_in_valid(data_in_valid),
        .data_out(data_out),
        .data_out_valid(data_out_valid)
    );

    // --- 3. The Heartbeat (50 MHz Clock = 20ns period) ---
    always #10 clk = ~clk;

    // --- 4. The Analog Math Variables ---
    real pi = 3.14159265359;
    real time_sec = 0.0;
    real sig_30hz;
    real noise_50hz;
    integer i;

    // --- 5. Main Simulation Sequence ---
    initial begin
        // Initialize all inputs to 0
        clk = 0;
        rst_n = 0;
        data_in = 0;
        data_in_valid = 0;

        // System Reset
        #100;
        rst_n = 1;
        #100;

        // --- Generate Data (Running for 200 loops) ---
        for (i = 0; i < 200; i = i + 1) begin
            
            // Clean 30 Hz muscle signal (Amplitude: 10,000)
            sig_30hz = 10000.0 * $sin(2.0 * pi * 30.0 * time_sec);
            
            // 50 Hz power-line noise (Amplitude: 10,000)
            noise_50hz = 10000.0 * $sin(2.0 * pi * 50.0 * time_sec);

            // Convert to 16-bit integer
            data_in = $rtoi(sig_30hz + noise_50hz);

            // Pulse the valid signal high for exactly 1 clock cycle (20ns)
            data_in_valid = 1;
            #20;
            data_in_valid = 0;

            // Wait the remainder of the 5 millisecond sample period
            // 5 ms = 5,000,000 ns. We already consumed 20ns above.
            #4999980; 
            
            // Advance our math time variable by 5 milliseconds (200 Hz)
            time_sec = time_sec + 0.005;
        end

        // Wait to flush the final calculation
        #50000;
        
        $display("Simulation Complete! Check the Waveforms.");
        $finish; 
    end

endmodule