`timescale 1ns/1ps
module read_pointer_empty #(parameter address_size = 4)
(
    input                        read_reset_n,
    input                        read_increment,
    input                        read_clk,
    input      [address_size:0]  read_to_write_pointer,

    output     [address_size-1:0] read_address,
    output reg [address_size:0]   read_pointer,
    output reg                    read_empty
);

    reg [address_size:0] read_binary;

    wire read_enable;
    assign read_enable = read_increment & ~read_empty;

    wire [address_size:0] read_binary_next;
    assign read_binary_next = read_binary + read_enable;

    wire [address_size:0] read_gray_next;
   //internal logic
endmodule