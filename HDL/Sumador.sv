`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 25.11.2026 11:57:36
// Design Name: 
// Module Name: Sumador
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: Sumador combinacional de tres operandos en punto fijo con signo
//              (formato [0:-8], Q1.8). Calcula op1 + op2 + op3 en dos etapas:
//              primero op1 + op2 (con bits de guarda para no desbordar) y despues
//              se suma op3. El resultado se trunca al formato [0:-8].
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////

module Sumador( 
    input logic signed [0:-8] operando_1, 
    input logic signed [0:-8] operando_2, 
    input logic signed [0:-8] operando_3, 
    output logic signed [0:-8] resultado_suma 
    );
    
    logic signed[2:-8] resultado_suma1;
    logic signed[1:-8] resultado_suma1_trunc;
    logic signed[2:-8] resultado_suma2;
    
    assign resultado_suma1 = operando_1 + operando_2;
    assign resultado_suma1_trunc = resultado_suma1[0:-8];
    
    assign resultado_suma2 = resultado_suma1_trunc + operando_3;
    assign resultado_suma = resultado_suma2[0:-8];
        
endmodule
