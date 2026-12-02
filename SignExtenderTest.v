`timescale 1ns/1ps


`define Itype  2'b00
`define Dtype  2'b01
`define CBtype 2'b10
`define Btype  2'b11


module SignExtender_tb();


    // DUT inputs
    reg  [25:0] Instruction;
    reg  [1:0]  SignOp;
    // DUT output
    wire [63:0] SignExOut;


    // Reference output (for checking)
    reg  [63:0] expected;


    // Instantiate DUT
    SignExtender DUT (
        .SignExOut(SignExOut),
        .Instruction(Instruction),
        .SignOp(SignOp)
    );


    integer i;
    integer errors;


    //===========================================================
    // Task to check each test
    //===========================================================
    task check_output;
        begin
            if (SignExOut !== expected) begin
                $display("ERROR: SignOp=%b, Instruction=%b", SignOp, Instruction);
                $display("Expected=%h, Got=%h", expected, SignExOut);
                errors = errors + 1;
            end
        end
    endtask


    //===========================================================
    // Reference model for expected value
    //===========================================================
    task compute_expected;
        begin
            case (SignOp)
                `Itype: expected = {{52{1'b0}}, Instruction[21:10]};
                `Dtype: expected = {{55{Instruction[20]}}, Instruction[20:12]};
                `CBtype: expected = {{45{Instruction[23]}}, Instruction[23:5], 2'b00};
                `Btype:  expected = {{36{Instruction[25]}}, Instruction[25:0], 2'b00};
                default: expected = 64'b0;
            endcase
        end
    endtask


    //===========================================================
    // Testbench Procedure
    //===========================================================
    initial begin
        errors = 0;


        // Create waveform dump for GTKWave
        $dumpfile("SignExtender_tb.vcd");
        $dumpvars(0, SignExtender_tb);


        $display("====================================================");
        $display("   Starting SignExtender Randomized Self-Check TB   ");
        $display("====================================================");


        // -------------------------------------------------------
        // Test each SignOp type with 100 random instruction values
        // -------------------------------------------------------
        for (SignOp = 0; SignOp < 4; SignOp = SignOp + 1) begin
            $display("Testing SignOp = %b ...", SignOp);
            for (i = 0; i < 100; i = i + 1) begin
                Instruction = $random;  // Random 26-bit value
                compute_expected();
                #1; // Wait for combinational output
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