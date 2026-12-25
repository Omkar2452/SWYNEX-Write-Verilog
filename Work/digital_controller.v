`timescale 1ns / 1ps
// ============================================================================
// Module      : digital_controller
// Project     : Swynex Technologies VLSI Design Internship (Task 02: Write Verilog)
// Description : Synthesizable synchronous digital controller derived from the
//               Task 01 specification (Input/practice-data.csv, 16 rows).
// Function    : out <= (~reset) & enable & input_a & input_b (on posedge clk)
// Assumptions : 1. Synthetic 10 ns (100 MHz) rising-edge clock added for RTL.
//               2. Synchronous active-high reset overrides enable and inputs.
//               3. enable = 0 drives out to 0 (does not hold previous state).
//               4. Missing inputs are modeled as 1'bx only in the testbench.
// Standard    : Verilog-2001 (synthesizable subset only).
// ============================================================================

module digital_controller (
    input  wire clk,
    input  wire reset,
    input  wire enable,
    input  wire input_a,
    input  wire input_b,
    output reg  out
);

    always @(posedge clk) begin
        if (reset) begin
            out <= 1'b0;
        end else if (enable) begin
            out <= input_a & input_b;
        end else begin
            out <= 1'b0;
        end
    end

endmodule