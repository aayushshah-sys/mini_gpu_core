`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/29/2026 01:23:13 AM
// Design Name: 
// Module Name: cache_tb
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////

//testbench for cache
module cache_tb;
wire hit;
wire [7:0] out_data;
reg clk, rst, en_change;
reg [7:0] addy, change_data;

cache dut (.clk(clk), .rst(rst), .en_change(en_change), .addy(addy), .change_data(change_data), .hit(hit), .out_data(out_data)); //.clk is the module input () is the testbench reg

always #5 clk = ~clk;

always #5 clk = ~clk;

initial begin
    // reset and start all at 0
    clk = 0; rst = 1; en_change = 0; addy = 0; change_data = 0;
    @(negedge clk);
    rst = 0;

    // look up 200 in an empty cache
    addy = 200; #1;
    $display("1 empty lookup    addy=%0d hit=%b data=%0d", addy, hit, out_data);

    // fill 200 with 55
    en_change = 1; change_data = 55; #1;
    $display("2 fill    before  addy=%0d hit=%b data=%0d", addy, hit, out_data);
    @(negedge clk); #1;
    $display("2 fill    after   addy=%0d hit=%b data=%0d", addy, hit, out_data);

    // change the input data with en_change off
    en_change = 0; change_data = 99; #1;
    $display("3 no fill before  addy=%0d hit=%b data=%0d", addy, hit, out_data);
    @(negedge clk); #1;
    $display("3 no fill after   addy=%0d hit=%b data=%0d", addy, hit, out_data);

    // look up 204, which shares a slot with 200, without filling
    addy = 204; #1;
    $display("4 lookup  before  addy=%0d hit=%b data=%0d", addy, hit, out_data);
    @(negedge clk); #1;
    $display("4 lookup  after   addy=%0d hit=%b data=%0d", addy, hit, out_data);

    // fill 204 with 77, then look up 200 again
    en_change = 1; change_data = 77; #1;
    $display("5 replace before  addy=%0d hit=%b data=%0d", addy, hit, out_data);
    @(negedge clk); #1;
    $display("5 replace after   addy=%0d hit=%b data=%0d", addy, hit, out_data);
    en_change = 0; addy = 200; #1;
    $display("5 old address     addy=%0d hit=%b data=%0d", addy, hit, out_data);

    // fill 201 with 66, then check 204 in the other slot
    en_change = 1; addy = 201; change_data = 66; #1;
    $display("6 slot 1  before  addy=%0d hit=%b data=%0d", addy, hit, out_data);
    @(negedge clk); #1;
    $display("6 slot 1  after   addy=%0d hit=%b data=%0d", addy, hit, out_data);
    en_change = 0; addy = 204; #1;
    $display("6 slot 0          addy=%0d hit=%b data=%0d", addy, hit, out_data);

    // fill 204 again with new data
    en_change = 1; change_data = 88; #1;
    $display("7 refill  before  addy=%0d hit=%b data=%0d", addy, hit, out_data);
    @(negedge clk); #1;
    $display("7 refill  after   addy=%0d hit=%b data=%0d", addy, hit, out_data);

    // reset and fill at the same time, then check the other slot
    rst = 1; change_data = 11; #1;
    $display("8 reset   before  addy=%0d hit=%b data=%0d", addy, hit, out_data);
    @(negedge clk); #1;
    $display("8 reset   after   addy=%0d hit=%b data=%0d", addy, hit, out_data);
    rst = 0; en_change = 0; addy = 201; #1;
    $display("8 other slot      addy=%0d hit=%b data=%0d", addy, hit, out_data);

    $finish;
end
endmodule
