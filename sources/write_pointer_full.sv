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

    //---------------------------------------------------------
    // Write enable (CRITICAL FIX)
    //---------------------------------------------------------
    assign write_enable = write_increment & ~write_full;

    //---------------------------------------------------------
    // Binary next
    //---------------------------------------------------------
    wire [address_size:0] write_binary_next;
    assign write_binary_next = write_binary + write_enable;

    //---------------------------------------------------------
    // Gray next
    //---------------------------------------------------------
    wire [address_size:0] write_gray_next;
    assign write_gray_next = (write_binary_next >> 1) ^ write_binary_next;

    //---------------------------------------------------------
    // Full condition
    //---------------------------------------------------------
    wire full_next;

    assign full_next =
        (write_gray_next ==
         {~write_to_read_pointer[address_size:address_size-1],
           write_to_read_pointer[address_size-2:0]});

    //---------------------------------------------------------
    // Sequential logic
    //---------------------------------------------------------
    always @(posedge write_clk or negedge write_reset_n) begin
        if (!write_reset_n) begin
            write_binary  <= 0;
            write_pointer <= 0;
            write_full    <= 0;
        end
        else begin
            write_binary  <= write_binary_next;
            write_pointer <= write_gray_next;
            write_full    <= full_next;
        end
    end

    //---------------------------------------------------------
    // Address
    //---------------------------------------------------------
    assign write_address = write_binary[address_size-1:0];

endmodule
