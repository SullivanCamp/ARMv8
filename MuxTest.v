`timescale 1ns/1ps

module tb_mux2to1_8;

    // Testbench signals
    reg  [7:0] in0;
    reg  [7:0] in1;
    reg        sel;
    wire [7:0] out;

    // Loop counters (must be declared here in Verilog, not inside initial)
    integer i, j;

    // Instantiate the DUT (Device Under Test)
    mux2to1_8 dut (
        .in0(in0),
        .in1(in1),
        .sel(sel),
        .out(out)
    );

    // Generate VCD file for waveform viewing
    initial begin
        $dumpfile("mux2to1_8_tb.vcd");
        $dumpvars(0, tb_mux2to1_8);
    end

    // Main stimulus process
    initial begin
        $display("Starting exhaustive 8-bit mux test...");

        // Loop through all possible 8-bit values for in0 and in1
        for (i = 0; i < 256; i = i + 1) begin
            for (j = 0; j < 256; j = j + 1) begin
                // Try both values of sel
                in0 = i;
                in1 = j;

                sel = 0;
                #5; // Wait 5 ticks before checking output
                $display("sel=%b in0=%h in1=%h -> out=%h (expected=%h)",
                          sel, in0, in1, out, in0);
                if (out !== in0)
                    $display("ERROR: Expected %h, got %h", in0, out);

                sel = 1;
                #5;
                $display("sel=%b in0=%h in1=%h -> out=%h (expected=%h)",
                          sel, in0, in1, out, in1);
                if (out !== in1)
                    $display("ERROR: Expected %h, got %h", in1, out);
            end
        end

        $display("All tests finished.");
        $finish;
    end
    initial begin
        $timeformat(-9, 1, " ns", 10);
        $display("Simulation finished at %t", $time);
    end

endmodule
