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
    assign read_gray_next = (read_binary_next >> 1) ^ read_binary_next;

    //---------------------------------------------------------
    // Sequential logic
    //---------------------------------------------------------
    always @(posedge read_clk or negedge read_reset_n) begin
        if (!read_reset_n) begin
            read_binary  <= 0;
            read_pointer <= 0;
            read_empty   <= 1'b1;
        end
        else begin
            read_binary  <= read_binary_next;
            read_pointer <= read_gray_next;
            read_empty   <= (read_gray_next == read_to_write_pointer);
        end
    end

    //---------------------------------------------------------
    // Address
    //---------------------------------------------------------
    assign read_address = read_binary[address_size-1:0];

endmodule


// `timescale 1ns/1ps
// module read_pointer_empty
// #(
//     parameter address_size = 4
// )
// (
//     input                       read_reset_n,
//     input                       read_increment,
//     input                       read_clk,
//     input  [address_size:0]     read_to_write_pointer,

//     output wire [address_size-1:0] read_address,
//     output reg  [address_size:0]   read_pointer,
//     output reg                     read_empty
// );

//     reg [address_size:0] read_binary;
//     reg [address_size:0] read_binary_next;
//     reg [address_size:0] read_gray_next;

//     wire read_enable;

//     assign read_enable = read_increment & ~read_empty;

//     always @(*) begin
//         read_binary_next = read_binary + read_enable;
//     end

//     always @(*) begin
//         read_gray_next = (read_binary_next >> 1) ^ read_binary_next;
//     end

//     wire empty_next;
//     assign empty_next = (read_gray_next == read_to_write_pointer);

//     always @(posedge read_clk or negedge read_reset_n) begin
//         if (!read_reset_n) begin
//             read_binary  <= 0;
//             read_pointer <= 0;
//             read_empty   <= 1'b1;
//         end
//         else begin
//             read_binary  <= read_binary_next;
//             read_pointer <= read_gray_next;
//             read_empty   <= empty_next;
//         end
//     end

//     assign read_address = read_binary[address_size-1:0];

// endmodule