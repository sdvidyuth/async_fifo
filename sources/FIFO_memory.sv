`timescale 1ns/1ps
module FIFO_memory #(parameter data_size = 8, parameter address_size = 4)
(
    input  [data_size-1:0]        write_data,
    input  [address_size-1:0]     write_address,
    input  [address_size-1:0]     read_address,
    input                         write_clk_en,
    input                         write_full,
    input                         write_clk,
    input                         read_clk,
    output reg [data_size-1:0]    read_data
);

   //internal logic
endmodule