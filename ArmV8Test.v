`timescale 1ns/1ps

module RegisterFile_tb;

    // DUT interface
    reg  [63:0] BusW;
    reg  [4:0]  RA, RB, RW;
    reg         RegWr, Clk;
    wire [63:0] BusA, BusB;

    // Instantiate DUT
    RegisterFile dut (
        .BusA(BusA),
        .BusB(BusB),
        .BusW(BusW),
        .RA(RA),
        .RB(RB),
        .RW(RW),
        .RegWr(RegWr),
        .Clk(Clk)
    );

    // reference model of register file state
    reg [63:0] ref_regs [0:30];  // we only track regs 0..30, R31 = XZR always zero

    integer i;
    integer errors = 0;

    // clock generation
    initial begin
        Clk = 0;
        forever #5 Clk = ~Clk;   // 10ns clock period
    end

    // task to check outputs against expected
    task check_outputs(input [63:0] expectedA, input [63:0] expectedB, input [4:0] regnum);
    begin
        if (BusA !== expectedA) begin
            $display("ERROR: Reg %0d BusA mismatch: expected=%h got=%h", regnum, expectedA, BusA);
            errors = errors + 1;
        end
        if (BusB !== expectedB) begin
            $display("ERROR: Reg %0d BusB mismatch: expected=%h got=%h", regnum, expectedB, BusB);
            errors = errors + 1;
        end
    end
    endtask

    // main stimulus
    initial begin
        $dumpfile("RegisterFile_tb.vcd");
        $dumpvars(0, RegisterFile_tb);

        RegWr = 0;
        RA = 0; RB = 0; RW = 0; BusW = 64'd0;

        // --- Test writes & reads for all general registers (0..30) ---
        for (i = 0; i < 31; i = i + 1) begin
            // random value
            BusW = {$random, $random};
            RW   = i;
            RegWr = 1;

            // perform write on rising edge
            @(posedge Clk);

            // update reference model
            ref_regs[i] = BusW;

            // allow outputs to settle
            #5;

            // read back using RA and RB
            RA = i; RB = i;
            #5; // allow #3 delay inside DUT to take effect
            check_outputs(ref_regs[i], ref_regs[i], i);

            // now disable write enable and attempt another write
            BusW = {$random, $random};
            RegWr = 0;
            @(posedge Clk); // no update should happen

            // outputs must remain unchanged
            #5;
            RA = i; RB = i;
            #5;
            check_outputs(ref_regs[i], ref_regs[i], i);
        end

        // --- Test XZR register (R31) ---
        RW = 31;
        BusW = {$random, $random};
        RegWr = 1;
        @(posedge Clk);
        #5;

        // read R31 from both ports
        RA = 31; RB = 31;
        #5;
        check_outputs(64'd0, 64'd0, 31);

        // try writing to R31 with RegWr=0
        RegWr = 0;
        BusW = {$random, $random};
        @(posedge Clk);
        #5;
        RA = 31; RB = 31;
        #5;
        check_outputs(64'd0, 64'd0, 31);

        // --- Final report ---
        if (errors == 0)
            $display("ALL TESTS PASSED");
        else
            $display("TESTS FAILED : %0d errors", errors);

        $display("Testbench completed.");
        $finish;
    end

endmodule
