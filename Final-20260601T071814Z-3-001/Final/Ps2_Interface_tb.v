`timescale 1ns / 10ps
//////////////////////////////////////////////////////////////////////////////////
// Company: Tel Aviv University
// Engineer: Ariel Turnowski & Ofek Goshen
// 
// Create Date: 04/21/2025 03:48:27 PM
// Design Name: 
// Module Name: Ps2_Interface_tb
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////
module Ps2_Interface_tb;

    reg clk;
    reg rstn;
    reg PS2Clk;
    reg PS2Data;
    wire [7:0] scancode;
    wire keyPressed;

    // Instantiate the UUT (Unit Under Test)
    Ps2_Interface uut (
        .PS2Clk(PS2Clk),
        .rstn(rstn),
        .PS2Data(PS2Data),
        .scancode(scancode),
        .keyPressed(keyPressed)
    );

    // Clock generator (system clk for visualization, not needed for design)
    initial begin
        clk = 0;
        forever #5 clk = ~clk; // 100MHz
    end

    // PS2 clock emulation: we toggle PS2Clk manually in the test
    task send_ps2_byte(input [7:0] data);
        integer i;
        reg parity;
        begin
            parity = ~^data; // Odd parity
            // Start bit (0)
            PS2Data = 0; toggle_clk();
            // Data bits (LSB first)
            for (i = 0; i < 8; i = i + 1) begin
                PS2Data = data[i];
                toggle_clk();
            end
            // Parity bit
            PS2Data = parity; toggle_clk();
            // Stop bit (1)
            PS2Data = 1; toggle_clk();
        end
    endtask

    task toggle_clk;
        begin
            #50 PS2Clk = 0;
            #50 PS2Clk = 1;
        end
    endtask

    // Simulation
    initial begin
        // Init signals
        PS2Clk = 1;
        PS2Data = 1;
        rstn = 0;
        #100;
        rstn = 1;

        // Send 0x1C (make-code for 'A')
        $display("Sending 0x1C (make-code for A)");
        send_ps2_byte(8'h1C);
        #500;

        // Send 0xF0 (start of break-code)
        $display("Sending 0xF0 (break)");
        send_ps2_byte(8'hF0);
        #500;

        // Send 0x1C again (should be ignored)
        $display("Sending 0x1C (key release of A)");
        send_ps2_byte(8'h1C);
        #500;
        
        // Send extended key: 0xE0 + 0x75 (arrow up)
        $display("Sending extended key: 0xE0 0x75");
        send_ps2_byte(8'hE0);
        send_ps2_byte(8'h75);
        #500;
        
        // Send another make-code: 0x2D (key 'R')
        $display("Sending 0x2D (make-code for R)");
        send_ps2_byte(8'h2D);
        #500;

        $finish;
    end

endmodule
