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

    localparam FIFO_depth = 1<<address_size;

    reg [data_size-1:0] mem [0:FIFO_depth-1];

    // WRITE (synchronous)
    always @(posedge write_clk)
    begin
        if (write_clk_en && !write_full)
            mem[write_address] = write_data;
    end

    // READ (synchronous — THIS FIXES RANDOM TEST)
   // always @(posedge read_clk)
    //begin
      assign  read_data = mem[read_address];
    //end

endmodule
