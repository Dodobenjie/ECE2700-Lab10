module Vending_Binary_D (
    input  wire       clk,
    input  wire       reset,
    input  wire       nickel,
    input  wire       dime,
    output wire       dispense,
    output wire [3:0] value
);
    reg [1:0] state;
    reg [1:0] next_state;

    always @(*) begin
        case (state)
            2'b00: begin
                if (dime)        next_state = 2'b10;
                else if (nickel) next_state = 2'b01;
                else             next_state = 2'b00;
            end
            2'b01: begin
                if (dime)        next_state = 2'b11;
                else if (nickel) next_state = 2'b10;
                else             next_state = 2'b01;
            end
            2'b10: begin
                if (dime || nickel) next_state = 2'b11;
                else                next_state = 2'b10;
            end
            2'b11: begin
                next_state = 2'b00;
            end
            default: next_state = 2'b00;
        endcase
    end

    always @(posedge clk) begin
        if (reset)
            state <= 2'b00;
        else
            state <= next_state;
    end

    assign dispense = (state == 2'b11);
    assign value    = {2'b00, state};
endmodule