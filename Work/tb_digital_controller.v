`timescale 1ns / 1ps
// ============================================================================
// Testbench   : tb_digital_controller
// Project     : Swynex Technologies VLSI Design Internship (Task 02: Write Verilog)
// Description : Self-checking testbench verifying digital_controller.v across:
//               1. Exhaustive 16-row sweep (practice T01-T16)
//               2. Normal active input (VAL-T01 / practice T08)
//               3. Missing/unknown input (VAL-T02 / synthetic SYN-T02: a=1'bx)
//               4. Constraint violation negative test (VAL-T03 / synthetic SYN-T03)
// Notes       : Simulation-only constructs remain strictly inside this file.
// ============================================================================

module tb_digital_controller;

    reg  clk;
    reg  reset;
    reg  enable;
    reg  input_a;
    reg  input_b;
    wire out;

    reg     exp;
    integer i;
    integer practice_match;
    integer practice_mismatch;
    integer val_match;
    integer neg_caught;

    // Instantiate Device Under Test (DUT)
    digital_controller dut (
        .clk     (clk),
        .reset   (reset),
        .enable  (enable),
        .input_a (input_a),
        .input_b (input_b),
        .out     (out)
    );

    // 10 ns clock period (100 MHz synthetic clock assumption)
    initial clk = 1'b0;
    always #5 clk = ~clk;

    initial begin
        // Format timestamps cleanly in ns (pair with %0t, never %0tns)
        $timeformat(-9, 0, "ns", 1);

        // Portable VCD dump (works in Vivado XSim and Icarus Verilog / GTKWave)
        $dumpfile("dump.vcd");
        $dumpvars(0, tb_digital_controller);

        // Initialize inputs and counters
        reset             = 1'b0;
        enable            = 1'b0;
        input_a           = 1'b0;
        input_b           = 1'b0;
        exp               = 1'b0;
        practice_match    = 0;
        practice_mismatch = 0;
        val_match         = 0;
        neg_caught        = 0;

        $display("===================================================================");
        $display("Task 02: Write Verilog - digital_controller Simulation Log");
        $display("===================================================================");

        // --------------------------------------------------------------------
        // 1. Exhaustive 16-row sweep matching Input/practice-data.csv (T01-T16)
        // --------------------------------------------------------------------
        for (i = 0; i < 16; i = i + 1) begin
            @(negedge clk);
            {reset, enable, input_a, input_b} = i[3:0];
            exp = (~reset) & enable & input_a & input_b;
            @(posedge clk);
            #1;
            if (out === exp) begin
                practice_match = practice_match + 1;
                $display("[PRACTICE-T%02d] time=%0t rst=%b en=%b a=%b b=%b | exp=%b out=%b | MATCH",
                         i + 1, $time, reset, enable, input_a, input_b, exp, out);
            end else begin
                practice_mismatch = practice_mismatch + 1;
                $display("[PRACTICE-T%02d] time=%0t rst=%b en=%b a=%b b=%b | exp=%b out=%b | MISMATCH",
                         i + 1, $time, reset, enable, input_a, input_b, exp, out);
            end
        end

        // --------------------------------------------------------------------
        // 2. VAL-T01: Normal active input (practice T08 -> expects out=1)
        // --------------------------------------------------------------------
        @(negedge clk);
        reset   = 1'b0;
        enable  = 1'b1;
        input_a = 1'b1;
        input_b = 1'b1;
        exp     = 1'b1;
        @(posedge clk);
        #1;
        if (out === exp) begin
            val_match = val_match + 1;
            $display("[VAL-T01] time=%0t rst=%b en=%b a=%b b=%b | exp=%b out=%b | MATCH",
                     $time, reset, enable, input_a, input_b, exp, out);
        end else begin
            $display("[VAL-T01] time=%0t rst=%b en=%b a=%b b=%b | exp=%b out=%b | MISMATCH",
                     $time, reset, enable, input_a, input_b, exp, out);
        end

        // --------------------------------------------------------------------
        // 3. VAL-T02: Missing/empty input (synthetic SYN-T02 -> a=1'bx, b=1)
        //    Case equality (===) checks that 1'bx propagates, not coerced to 0
        // --------------------------------------------------------------------
        @(negedge clk);
        reset   = 1'b0;
        enable  = 1'b1;
        input_a = 1'bx;
        input_b = 1'b1;
        exp     = 1'bx;
        @(posedge clk);
        #1;
        if (out === exp) begin
            val_match = val_match + 1;
            $display("[VAL-T02] time=%0t rst=%b en=%b a=%b b=%b | exp=%b out=%b | MATCH",
                     $time, reset, enable, input_a, input_b, exp, out);
        end else begin
            $display("[VAL-T02] time=%0t rst=%b en=%b a=%b b=%b | exp=%b out=%b | MISMATCH",
                     $time, reset, enable, input_a, input_b, exp, out);
        end

        // --------------------------------------------------------------------
        // 4. VAL-T03: Constraint violation negative test (synthetic SYN-T03)
        //    Active-high reset=1 forces out=0; bogus exp=1 must trigger MISMATCH
        // --------------------------------------------------------------------
        @(negedge clk);
        reset   = 1'b1;
        enable  = 1'b1;
        input_a = 1'b1;
        input_b = 1'b1;
        exp     = 1'b1;
        @(posedge clk);
        #1;
        if ((out === 1'b0) && (out !== exp)) begin
            neg_caught = neg_caught + 1;
            $display("[VAL-T03] time=%0t rst=%b en=%b a=%b b=%b | exp=%b out=%b | MISMATCH flagged (negative test PASS)",
                     $time, reset, enable, input_a, input_b, exp, out);
        end else begin
            $display("[VAL-T03] time=%0t rst=%b en=%b a=%b b=%b | exp=%b out=%b | UNEXPECTED RESULT (negative test FAIL)",
                     $time, reset, enable, input_a, input_b, exp, out);
        end

        // --------------------------------------------------------------------
        // Summary & Finish (206ns)
        // --------------------------------------------------------------------
        #10;
        $display("-------------------------------------------------------------------");
        $display("SUMMARY: Practice=%0d/16 MATCH (%0d MISMATCH) | VAL-T01..T02=%0d/2 MATCH | VAL-T03 negative caught=%0d/1",
                 practice_match, practice_mismatch, val_match, neg_caught);
        $display("Simulation finished at time=%0t", $time);
        $display("===================================================================");
        $finish;
    end

endmodule