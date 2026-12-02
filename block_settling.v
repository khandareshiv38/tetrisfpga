`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 03/15/2025 05:26:05 PM
// Design Name: 
// Module Name: block_settling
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


module block_settling(
    input [3:0] x_vga2, 
    input [4:0] y_vga2,
    input clk, reset,
    input [4:0] y1,y2,y3,y4,
    input [3:0] x1,x2,x3,x4,
    input [2:0] block_type,
    output [11:0] color,
    output reg block_logic_reset,
    input [3:0] x1_next_out, x2_next_out, x3_next_out, x4_next_out,
    input [4:0] y1_next_out, y2_next_out, y3_next_out, y4_next_out,
    input [2:0] movement,
    output reg [3:0] changed_x1, changed_x2, changed_x3, changed_x4,
    output reg [4:0] changed_y1, changed_y2, changed_y3, changed_y4,
    output reg [15:0] score,
    input ce,
    output game_over_logic
    );
    
    (* rom_style = "block" *)
    
    //localparam middle = 12'b1111_0111_0000;
    localparam middle = {12{1'b0}};
    localparam white = {12{1'b1}};
    reg [0:9] matrix [0:20];
    reg [3:0] color_matrix [0:19][0:9];
    
    
    wire [4:0] y1p, y2p, y3p, y4p;
    
    assign y1p = y1 + 5'd1;
    assign y2p = y2 + 5'd1;
    assign y3p = y3 + 5'd1;
    assign y4p = y4 + 5'd1;
    
    
    wire oob = matrix[y1p][x1] | matrix[y2p][x2] | matrix[y3p][x3] | matrix[y4p][x4];
    assign game_over_logic = matrix[2][3] | matrix[2][4] | matrix[2][5] | matrix[2][6]; 
    integer i,j,a,new_a,l,m;
    reg row_found;
    
    always @(posedge clk) begin
        if (reset) begin
            for (i = 0; i < 20; i = i + 1) begin
                matrix[i] <= 10'b0;
                for (j = 0; j < 10; j = j + 1)
                    color_matrix[i][j] <= 4'd0;
            end
            matrix[20] <= {10{1'b1}};
            block_logic_reset <= 1'b0;
            score <= 0;

        end
        else if (ce)  begin
            if (oob && !block_logic_reset) begin
                matrix[y1][x1] <= 1'b1;
                matrix[y2][x2] <= 1'b1;
                matrix[y3][x3] <= 1'b1;
                matrix[y4][x4] <= 1'b1;
                color_matrix[y1][x1] <= {1'b0, block_type};
                color_matrix[y2][x2] <= {1'b0, block_type};
                color_matrix[y3][x3] <= {1'b0, block_type};
                color_matrix[y4][x4] <= {1'b0, block_type};
                block_logic_reset <= 1'b1;
            end
            else block_logic_reset <= 1'b0;

            row_found = 1'b0;
            for (a = 19; a >= 0; a = a - 1)
                begin
                    if (!row_found && (&matrix[a]))
                        begin
                            row_found = 1'b1;
                            score <= score + 16'd1;
                            for (new_a = a; new_a > 0; new_a = new_a - 1)
                                begin
                                    matrix[new_a] <= matrix[new_a - 1];
                                    for (l = 0; l < 10; l = l + 1)
                                        color_matrix[new_a][l] <= color_matrix[new_a - 1][l];
                                end
                                
                            matrix[0] <= {10{1'b0}};
                            for (l = 0; l < 10; l = l + 1)
                                color_matrix[0][l] <= 4'd0;
                        end
                end
        end
    end
    
    localparam yellow = 12'b0000_1111_1111;
    localparam magenta = 12'b1111_0000_1111;
    localparam green = 12'b0000_1111_1000;
    localparam orange = 12'b0000_1000_1111;
    localparam red = 12'b0000_0000_1111;
    localparam blue = 12'b1111_0000_0000;
    localparam light_blue = 12'b1101_1101_0100;
    
    reg [11:0] color_out;
    wire vga_in_bounds = (y_vga2 <= 5'd19) && (x_vga2 <= 4'd9);
    wire [4:0] sy_vga2 = (y_vga2 <= 5'd19) ? y_vga2 : 5'd0;
    wire [3:0] sx_vga2 = (x_vga2 <= 4'd9) ? x_vga2 : 4'd0;
    
    always @(*) begin
        case(color_matrix[sy_vga2][sx_vga2])
            4'd0: color_out = middle;
            4'd1: color_out = blue;
            4'd2: color_out = yellow;
            4'd3: color_out = magenta;
            4'd4: color_out = green;
            4'd5: color_out = orange;
            4'd6: color_out = red;
            4'd7: color_out = light_blue;
            default: color_out = middle;
        endcase
    end
    
    wire x_next_oob = (x1_next_out > 4'd9) | (x2_next_out > 4'd9) | (x3_next_out > 4'd9) | (x4_next_out > 4'd9);
    wire y_next_oob = (y1_next_out > 5'd19) | (y2_next_out > 5'd19) | (y3_next_out > 5'd19) | (y4_next_out > 5'd19);
    
    wire [3:0] sx1 = (x1_next_out > 4'd9) ? 4'd0 : x1_next_out;
    wire [3:0] sx2 = (x2_next_out > 4'd9) ? 4'd0 : x2_next_out;
    wire [3:0] sx3 = (x3_next_out > 4'd9) ? 4'd0 : x3_next_out;
    wire [3:0] sx4 = (x4_next_out > 4'd9) ? 4'd0 : x4_next_out;
    
    wire [4:0] sy1 = (y1_next_out > 5'd19) ? 5'd0 : y1_next_out;
    wire [4:0] sy2 = (y2_next_out > 5'd19) ? 5'd0 : y2_next_out;
    wire [4:0] sy3 = (y3_next_out > 5'd19) ? 5'd0 : y3_next_out;
    wire [4:0] sy4 = (y4_next_out > 5'd19) ? 5'd0 : y4_next_out;
    
    wire condition = x_next_oob | matrix[y1][sx1] | matrix[y2][sx2] | matrix[y3][sx3] | matrix[y4][sx4];
    wire condition1 = x_next_oob | y_next_oob | matrix[sy1][sx1] | matrix[sy2][sx2] | matrix[sy3][sx3] | matrix[sy4][sx4];
    
    always @(*) begin
        casex (movement)
        3'b011: begin
            changed_x1 = (condition) ? x1 : x1_next_out;
            changed_x2 = (condition) ? x2 : x2_next_out;
            changed_x3 = (condition) ? x3 : x3_next_out;
            changed_x4 = (condition) ? x4 : x4_next_out;
            changed_y1 = y1_next_out;
            changed_y2 = y2_next_out;
            changed_y3 = y3_next_out;
            changed_y4 = y4_next_out;
        end
        3'b100: begin
            changed_x1 = (condition) ? x1 : x1_next_out;
            changed_x2 = (condition) ? x2 : x2_next_out;
            changed_x3 = (condition) ? x3 : x3_next_out;
            changed_x4 = (condition) ? x4 : x4_next_out;
            changed_y1 = y1_next_out;
            changed_y2 = y2_next_out;
            changed_y3 = y3_next_out;
            changed_y4 = y4_next_out;
            
        end
        3'b00x: begin
            changed_x1 = (condition1) ? x1 : x1_next_out;
            changed_x2 = (condition1) ? x2 : x2_next_out;
            changed_x3 = (condition1) ? x3 : x3_next_out;
            changed_x4 = (condition1) ? x4 : x4_next_out;
            changed_y1 = (condition1) ? y1 : y1_next_out;
            changed_y2 = (condition1) ? y2 : y2_next_out;
            changed_y3 = (condition1) ? y3 : y3_next_out;
            changed_y4 = (condition1) ? y4 : y4_next_out;
        end
        default: begin
            changed_x1 = (condition1) ? x1 : x1_next_out;
            changed_x2 = (condition1) ? x2 : x2_next_out;
            changed_x3 = (condition1) ? x3 : x3_next_out;
            changed_x4 = (condition1) ? x4 : x4_next_out;
            changed_y1 = (condition1) ? y1 : y1_next_out;
            changed_y2 = (condition1) ? y2 : y2_next_out;
            changed_y3 = (condition1) ? y3 : y3_next_out;
            changed_y4 = (condition1) ? y4 : y4_next_out;
        end
        endcase
    end
    
    assign color = (vga_in_bounds && matrix[sy_vga2][sx_vga2]) ? color_out : middle;

endmodule