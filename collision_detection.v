`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 03/15/2025 04:22:11 PM
// Design Name: 
// Module Name: collision_detection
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


module collision_detection(
    input [3:0] x1,x2,x3,x4,
    output reg [3:0] x1_out, x2_out, x3_out, x4_out
    );
    
    
    wire left_oob_2 = (x1 == 4'd14) | (x2 == 4'd14) | (x3 == 4'd14) | (x4 == 4'd14);
    wire left_oob_1 = (x1 == 4'd15) | (x2 == 4'd15) | (x3 == 4'd15) | (x4 == 4'd15);
    wire right_oob_2 = (x1 == 4'd11) | (x2 == 4'd11) | (x3 == 4'd11) | (x4 == 4'd11);
    wire right_oob_1 = (x1 == 4'd10) | (x2 == 4'd10) | (x3 == 4'd10) | (x4 == 4'd10);

    always @(*) begin
        if (left_oob_2) begin
            x1_out = x1 + 4'd2;
            x2_out = x2 + 4'd2;
            x3_out = x3 + 4'd2;
            x4_out = x4 + 4'd2;
        end
        else if (left_oob_1) begin
            x1_out = x1 + 4'd1;
            x2_out = x2 + 4'd1;
            x3_out = x3 + 4'd1;
            x4_out = x4 + 4'd1;
        end
        else if (right_oob_2) begin
            x1_out = x1 - 4'd2;
            x2_out = x2 - 4'd2;
            x3_out = x3 - 4'd2;
            x4_out = x4 - 4'd2;
        end
        else if (right_oob_1) begin
            x1_out = x1 - 4'd1;
            x2_out = x2 - 4'd1;
            x3_out = x3 - 4'd1;
            x4_out = x4 - 4'd1;
        end
        else begin
            x1_out = x1;
            x2_out = x2;
            x3_out = x3;
            x4_out = x4;
        end
    end

endmodule
