module Vending_Binary_JK (
    input  wire       clk,
    input  wire       reset,
    input  wire       nickel,
    input  wire       dime,
    output wire       dispense,
    output wire [3:0] value
);
    reg [1:0] state;
    wire J1, K1, J0, K0;
    wire D1, D0;

    assign J1 = dime | (state[0] & nickel);
    assign K1 = state[0];

    assign J0 = nickel | (state[1] & dime);
    assign K0 = nickel | state[1];

    assign D1 = (J1 & ~state[1]) | (~K1 & state[1]);
    assign D0 = (J0 & ~state[0]) | (~K0 & state[0]);

    always @(posedge clk) begin
        if (reset)
            state <= 2'b00;
        else
            state <= {D1, D0};
    end

    assign dispense = (state == 2'b11);
    assign value    = {2'b00, state};
endmodule