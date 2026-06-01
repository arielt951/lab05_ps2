`timescale 1ns / 10ps
////////////////////////////////////////////////////////////////////////////////////
//// Company: Tel Aviv University
//// Engineer: Ariel Turnowski & Ofek Goshen
//// 
//// Create Date: 04/23/2025 03:25:13 PM
//// Design Name: 
//// Module Name: Ps2_Interface
//// Project Name: 
//// Target Devices: 
//// Tool Versions: 
//// Description: 
//// 
//// Dependencies: 
//// 
//// Revision:
//// Revision 0.01 - File Created
//// Additional Comments:
//// 
////////////////////////////////////////////////////////////////////////////////////
module Ps2_Interface(
    input PS2Clk,
    input rstn,
    input PS2Data,
    output reg [7:0] scancode,
    output reg keyPressed
    );

    reg [21:0] shift_reg; // Shift register to collect incoming bits (up to 22 bits)
    reg [3:0] bit_count;  // Bit counter to count bits in the current packet
    reg [7:0] last_code; // Temporary variable to store the last scan code
    reg waiting_for_f0; // Flag to indicate break code

    // Capture data bits on falling edge of PS2Clk
    always @(negedge PS2Clk or negedge rstn) begin
        if (!rstn) begin
            shift_reg <= 0;
            bit_count <= 0;
        end else begin
            shift_reg <= {PS2Data, shift_reg[21:1]}; // MSB first
            
            if (bit_count == 4'd10) // 0-10 => 11 bits
                bit_count <= 0;
            else
                bit_count <= bit_count + 1;
        end
    end

    // Process collected bits on rising edge of PS2Clk
    always @(posedge PS2Clk or negedge rstn) begin
        if (!rstn) begin
            scancode <= 8'd0;
            keyPressed <= 1'b0;
            last_code <= 8'd0;
            waiting_for_f0 <= 1'b0;
        end else begin
            keyPressed <= 1'b0; 

            if (bit_count == 4'd10) begin // full 11 bits collected
                last_code <= shift_reg[21:11]; // last code

                if (shift_reg[21] == 1'b1 && shift_reg[11] == 1'b0 && ^shift_reg[20:12]) begin
                    waiting_for_f0 <= 1;
                    scancode <= shift_reg[20:13];
                    keyPressed <= 1;
                end
                else begin 
                    scancode <= 8'd0;
                    keyPressed <= 1'b0;
            end
        end
    end

endmodule
