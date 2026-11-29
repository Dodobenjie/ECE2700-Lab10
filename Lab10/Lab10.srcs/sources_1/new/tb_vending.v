`timescale 1ns / 1ps

module tb_vending;
    reg clk;
    reg reset;
    reg nickel;
    reg dime;

    wire [3:0] dispense_out;
    wire [3:0] val_out [0:3];

    integer pass_count = 0;
    integer fail_count = 0;

    Vending_Binary_D  u_bin_d (.clk(clk), .reset(reset), .nickel(nickel), .dime(dime), .dispense(dispense_out[0]), .value(val_out[0]));
    Vending_Binary_JK u_bin_jk(.clk(clk), .reset(reset), .nickel(nickel), .dime(dime), .dispense(dispense_out[1]), .value(val_out[1]));
    Vending_OneHot_D  u_oh_d  (.clk(clk), .reset(reset), .nickel(nickel), .dime(dime), .dispense(dispense_out[2]), .value(val_out[2]));
    Vending_OneHot_JK u_oh_jk (.clk(clk), .reset(reset), .nickel(nickel), .dime(dime), .dispense(dispense_out[3]), .value(val_out[3]));

    always #5 clk = ~clk;

    task insert_nickel;
        begin
            @(negedge clk);
            nickel = 1; dime = 0;
            @(negedge clk);
            nickel = 0; dime = 0;
        end
    endtask

    task insert_dime;
        begin
            @(negedge clk);
            nickel = 0; dime = 1;
            @(negedge clk);
            nickel = 0; dime = 0;
        end
    endtask

    task check_status(input [3:0] expected_val, input expected_dispense);
        integer i;
        begin
            for (i = 0; i < 4; i = i + 1) begin
                if (val_out[i] === expected_val && dispense_out[i] === expected_dispense) begin
                    pass_count = pass_count + 1;
                end else begin
                    $display("FAIL [Module %0d]: Expected val=%0d, disp=%0b | Got val=%0d, disp=%0b at time %0t",
                             i, expected_val, expected_dispense, val_out[i], dispense_out[i], $time);
                    fail_count = fail_count + 1;
                end
            end
        end
    endtask

    initial begin

        clk = 0;
        reset = 1;
        nickel = 0;
        dime = 0;
        #20;
        @(negedge clk);
        reset = 0;

        insert_nickel(); check_status(4'd1, 1'b0);
        insert_nickel(); check_status(4'd2, 1'b0);
        insert_nickel(); check_status(4'd3, 1'b1);
        @(negedge clk);  check_status(4'd0, 1'b0);
        insert_dime();   check_status(4'd2, 1'b0);
        insert_nickel(); check_status(4'd3, 1'b1);
        @(negedge clk);  check_status(4'd0, 1'b0);

        insert_nickel(); check_status(4'd1, 1'b0);
        insert_dime();   check_status(4'd3, 1'b1);
        @(negedge clk);  check_status(4'd0, 1'b0); 

        insert_dime();   check_status(4'd2, 1'b0);
        insert_dime();   check_status(4'd3, 1'b1);
        @(negedge clk);  check_status(4'd0, 1'b0);             

        #20;
        $display("========================================");
        $display("TEST RESULTS: %0d PASSED, %0d FAILED", pass_count, fail_count);
        $display("========================================");
        $finish;
    end
endmodule
