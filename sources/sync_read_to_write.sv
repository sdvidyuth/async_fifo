`timescale 1ns/1ps
module sync_read_to_write #(parameter address_size = 4)
(
    input                       write_reset_n,
    input                       write_clk,
    input      [address_size:0] read_pointer,
    output reg [address_size:0] write_to_read_pointer
);

    reg [address_size:0] sync_stage1;

   //internal logic
endmodule