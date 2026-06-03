module pipeline_register #(
    parameter int DATA_WIDTH = 32
)(
    input  logic                   clk,
    input  logic                   rst_n,

    // Input interface
    input  logic [DATA_WIDTH-1:0]  in_data,
    input  logic                   in_valid,
    output logic                   in_ready,

    // Output interface
    output logic [DATA_WIDTH-1:0]  out_data,
    output logic                   out_valid,
    input  logic                   out_ready
);

    logic [DATA_WIDTH-1:0] data_reg;
    logic                  valid_reg;

    // Input is ready when:
    // 1. Buffer is empty
    // OR
    // 2. Current data is being accepted downstream
    assign in_ready = !valid_reg || out_ready;

    // Output assignments
    assign out_data  = data_reg;
    assign out_valid = valid_reg;

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            data_reg  <= '0;
            valid_reg <= 1'b0;
        end
        else begin

            // Load new data whenever input handshake succeeds
            if (in_valid && in_ready) begin
                data_reg  <= in_data;
                valid_reg <= 1'b1;
            end

            // Clear valid when output handshake succeeds
            // and no replacement data arrives
            else if (out_ready && valid_reg) begin
                valid_reg <= 1'b0;
            end

        end
    end

endmodule
