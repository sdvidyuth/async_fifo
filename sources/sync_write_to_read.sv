`timescale 1ns/1ps
module sync_write_to_read #(parameter address_size = 4) 
( 
    input  [address_size:0] write_pointer, 
    input                   read_reset_n,
    input                   read_clk,  
    output reg [address_size:0] read_to_write_pointer
);

    reg [address_size:0] tmp1_write_pointer; 

   //intenal logic
endmodule