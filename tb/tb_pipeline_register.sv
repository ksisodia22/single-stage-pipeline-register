`timescale 1ns/1ps

module tb_pipeline_register;

    localparam DATA_WIDTH = 32;

    logic clk;
    logic rst_n;

    logic [DATA_WIDTH-1:0] in_data;
    logic                  in_valid;
    logic                  in_ready;

    logic [DATA_WIDTH-1:0] out_data;
    logic                  out_valid;
    logic                  out_ready;

    pipeline_register #(
        .DATA_WIDTH(DATA_WIDTH)
    ) dut (
        .clk       (clk),
        .rst_n     (rst_n),

        .in_data   (in_data),
        .in_valid  (in_valid),
        .in_ready  (in_ready),

        .out_data  (out_data),
        .out_valid (out_valid),
        .out_ready (out_ready)
    );

    // Clock generation
    initial clk = 0;
    always #5 clk = ~clk;

    // Stimulus
    initial begin
     
        $dumpfile("wave.vcd");
        $dumpvars(0, tb_pipeline_register);

        rst_n      = 0;
        in_data    = 0;
        in_valid   = 0;
        out_ready  = 0;

        repeat (5) @(posedge clk);

        rst_n = 1;

        $display("\n=== TEST 1: Basic Transfer ===");

        @(posedge clk);
        in_valid  <= 1;
        in_data   <= 32'hAABBCCDD;
        out_ready <= 1;

        @(posedge clk);
        in_valid <= 0;

        repeat (2) @(posedge clk);

        $display("\n=== TEST 2: Backpressure ===");

        @(posedge clk);
        in_valid  <= 1;
        in_data   <= 32'h11223344;
        out_ready <= 1;

        @(posedge clk);

        // Stall downstream
        out_ready <= 0;
        in_data   <= 32'h55667788;

        @(posedge clk);

        // Upstream should stall here
        if (!in_ready)
            $display("PASS: Backpressure propagated correctly");
        else
            $display("FAIL: Backpressure error");

        repeat (3) @(posedge clk);

        // Release stall
        out_ready <= 1;

        @(posedge clk);
        in_valid <= 0;

        repeat (5) @(posedge clk);

        $display("\n=== TEST COMPLETE ===");

        $finish;
    end

    // Monitor
    initial begin
        $monitor(
            "T=%0t | in_v=%0b in_r=%0b in_d=%h | out_v=%0b out_r=%0b out_d=%h",
            $time,
            in_valid,
            in_ready,
            in_data,
            out_valid,
            out_ready,
            out_data
        );
    end

endmodule
