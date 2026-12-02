`timescale 1ns/1ps


module NextPClogic_tb();


    // DUT inputs
    reg  [63:0] CurrentPC;
    reg  [63:0] SignExtImm64;
    reg         Branch;
    reg         ALUZero;
    reg         Uncondbranch;


    // DUT output
    wire [63:0] NextPC;


    // Instantiate the DUT
    NextPClogic DUT (
        .NextPC(NextPC),
        .CurrentPC(CurrentPC),
        .SignExtImm64(SignExtImm64),
        .Branch(Branch),
        .ALUZero(ALUZero),
        .Uncondbranch(Uncondbranch)
    );


    // Reference (expected) value
    reg [63:0] expected;
    integer errors;
    integer i;


    //===========================================================
    // Task to compute expected output
    //===========================================================
    task compute_expected;
        begin
            expected = CurrentPC + 64'd4; // default sequential next PC
            if (Uncondbranch)
                expected = CurrentPC + SignExtImm64;
            else if (Branch && ALUZero)
                expected = CurrentPC + SignExtImm64;
        end
    endtask


    //===========================================================
    // Task to check DUT output vs expected
    //===========================================================
    task check_output;
        begin
            if (NextPC !== expected) begin
                $display("ERROR: Branch=%b, ALUZero=%b, Uncond=%b", Branch, ALUZero, Uncondbranch);
                $display("CurrentPC=%h, SignExtImm64=%h", CurrentPC, SignExtImm64);
                $display("Expected NextPC=%h, Got=%h", expected, NextPC);
                errors = errors + 1;
            end
        end
    endtask


    //===========================================================
    // Main test procedure
    //===========================================================
    initial begin
        errors = 0;


        // Create VCD dump for GTKWave
        $dumpfile("NextPClogic_tb.vcd");
        $dumpvars(0, NextPClogic_tb);


        $display("====================================================");
        $display("       Starting NextPClogic Randomized Testing       ");
        $display("====================================================");


        // Loop over all combinations of control signals (3 bits -> 8 combos)
        for (integer ctrl = 0; ctrl < 8; ctrl = ctrl + 1) begin
            // Decode control combination
            {Uncondbranch, Branch, ALUZero} = ctrl[2:0];


            $display("Testing combo: Uncondbranch=%b, Branch=%b, ALUZero=%b", 
                     Uncondbranch, Branch, ALUZero);


            // Perform 10 random data input tests for each control combination
            for (i = 0; i < 10; i = i + 1) begin
                CurrentPC = $random;               // random 64-bit value
                SignExtImm64 = $random;            // random 64-bit signed offset
                compute_expected();
                #1;                                // wait for combinational output
                check_output();
            end
        end


        $display("====================================================");
        if (errors == 0)
            $display("All tests PASSED!");
        else
            $display("%0d TESTS FAILED.", errors);
        $display("====================================================");


        $finish;
    end


endmodule