`timescale 1ns/1ps
module sync_write_to_read #(parameter address_size = 4) 
( 
    input  [address_size:0] write_pointer, 
    input                   read_reset_n,
    input                   read_clk,  
    output reg [address_size:0] read_to_write_pointer
);

    reg [address_size:0] tmp1_write_pointer; 

    always @(posedge read_clk or negedge read_reset_n) 
    begin
        if (!read_reset_n)
        begin
            read_to_write_pointer <= 0;
            tmp1_write_pointer    <= 0;
        end 
        else
        begin
            tmp1_write_pointer    <= write_pointer;
            read_to_write_pointer <= tmp1_write_pointer;
        end
    end

endmodule
