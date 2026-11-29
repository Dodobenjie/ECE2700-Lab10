module Vending_OneHot_JK (
    input  wire       clk,
    input  wire       reset,
    input  wire       nickel,
    input  wire       dime,
    output wire       dispense,
    output wire [3:0] value
);
    reg  [3:0] state;
    wire [3:0] J;
    wire [3:0] K;
    wire [3:0] D;
    
    assign J[0] = state[3];
    assign K[0] = nickel | dime;

    assign J[1] = state[0] & nickel;
    assign K[1] = nickel | dime;

    assign J[2] = (state[0] & dime) | (state[1] & nickel);
    assign K[2] = nickel | dime;

    assign J[3] = (state[1] & dime) | (state[2] & (nickel | dime));
    assign K[3] = 1'b1;


    assign D[0] = (J[0] & ~state[0]) | (~K[0] & state[0]);
    assign D[1] = (J[1] & ~state[1]) | (~K[1] & state[1]);
    assign D[2] = (J[2] & ~state[2]) | (~K[2] & state[2]);
    assign D[3] = (J[3] & ~state[3]) | (~K[3] & state[3]);

    always @(posedge clk) begin
        if (reset)
            state <= 4'b0001;
        else
            state <= D;
    end

    assign dispense = state[3];
    assign value    = state[0] ? 4'd0 :
                      state[1] ? 4'd1 :
                      state[2] ? 4'd2 : 4'd3;
endmodule
