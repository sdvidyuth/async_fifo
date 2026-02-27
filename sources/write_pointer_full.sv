`timescale 1ns/1ps

module write_pointer_full
#(
    parameter address_size = 4
)
(
    input  wire                     write_clk,
    input  wire                     write_reset_n,
    input  wire                     write_increment,
    input  wire [address_size:0]    write_to_read_pointer,

    output wire [address_size-1:0]  write_address,
    output reg  [address_size:0]    write_pointer,
    output reg                      write_full
);

    reg [address_size:0] write_binary;
    wire write_enable;

    //internal logic
endmodule