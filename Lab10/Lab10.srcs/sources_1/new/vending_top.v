module vending_top (
    input  wire       clk,    
    input  wire       btnC,    
    input  wire       btnU, 
    input  wire [1:0] sw,      
    output wire [3:0] led     
);
    wire manual_clk = btnC;
    wire rst = btnU;

    Vending_Binary_D u_fsm (
        .clk(manual_clk),
        .reset(rst),
        .nickel(sw[0]),
        .dime(sw[1]),
        .dispense(led[3]),
        .value(led[2:0])
    );
endmodule