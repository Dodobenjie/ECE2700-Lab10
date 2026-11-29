module Vending_OneHot_D (
    input  wire       clk,
    input  wire       reset,
    input  wire       nickel,
    input  wire       dime,
    output wire       dispense,
    output wire [3:0] value
);
    reg [3:0] state;
    reg [3:0] next_state;

    always @(*) begin
        next_state[0] = state[3] | (state[0] & ~nickel & ~dime);
        next_state[1] = (state[0] & nickel) | (state[1] & ~nickel & ~dime);
        next_state[2] = (state[0] & dime) | (state[1] & nickel) | (state[2] & ~nickel & ~dime);
        next_state[3] = (state[1] & dime) | (state[2] & (nickel | dime));
    end

    always @(posedge clk) begin
        if (reset)
            state <= 4'b0001; 
        else
            state <= next_state;
    end

    assign dispense = state[3];
    assign value    = state[0] ? 4'd0 :
                      state[1] ? 4'd1 :
                      state[2] ? 4'd2 : 4'd3;
endmodule