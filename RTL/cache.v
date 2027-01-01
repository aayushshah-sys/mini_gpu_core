`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/26/2026 01:00:58 AM
// Design Name: 
// Module Name: cache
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

//cache are determined by how many slots they have (number of storage cells)
//each slot has a tag when occupied (tag is first bits of addy + slot is last bits of addy)
//so tag and slot are address of memory and then there's the content of memory itself
module cache(
input clk, rst, en_change,
input [7:0] addy, change_data,
output reg hit,
output reg [7:0] out_data);
reg valid [0:3];
reg [5:0] tag [0:3];
reg [7:0] store_data [0:3];
reg [1:0] slot;
reg [2:0] i;

always@(*) begin
    slot = addy[1:0];
    hit = 0;
    out_data = 8'b0;
    if((addy[7:2] == tag[slot])&& valid[slot])begin //find a way to check if addy matches tag+slot for correct slot
        hit = 1;
        out_data = store_data[slot];
    end
end

always@(posedge clk) begin //this should change data when rst or en_change
    if(rst) for(i=0; i < 4; i = i+1) valid[i] <= 0; //set all valid bits to 0
    else if (en_change) begin
        valid[slot] <= 1;
        tag[slot] <= addy[7:2];
        store_data[slot] <= change_data;
        end
end
endmodule