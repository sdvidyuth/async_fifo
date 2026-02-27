`timescale 1ns/1ps
module sync_read_to_write #(parameter address_size = 4)
(
    input                       write_reset_n,
    input                       write_clk,
    input      [address_size:0] read_pointer,
    output reg [address_size:0] write_to_read_pointer
);

    reg [address_size:0] sync_stage1;

    always @(posedge write_clk or negedge write_reset_n) begin
        if (!write_reset_n) begin
            sync_stage1           <= 0;
            write_to_read_pointer <= 0;
        end
        else begin
            sync_stage1           <= read_pointer;        // stage 1
            write_to_read_pointer <= sync_stage1;         // stage 2
        end
    end

endmodule
