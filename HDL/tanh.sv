`timescale 1ns/1ps
//////////////////////////////////////////////////////////////////////////////////
// Module Name: tang_hiper
// Description: Modulo principal (top) que aproxima la tangente hiperbolica en
//              punto fijo mediante su desarrollo en serie de Taylor:
//                  tanh(x) ~ x + a3*x^3 + a5*x^5   (a3 = -1/3, a5 = 2/15)
//              El dato de entrada se registra en un flip-flop. A partir de el, cinco
//              multiplicadores (multi) calculan x^2, x^3, x^5, a3*x^3 y a5*x^5, y
//              un sumador de tres operandos (Sumador) obtiene el resultado. La
//              salida se registra en otro flip-flop, sincronizada con el flanco de
//              subida de clk. El reset (rst_n) es asincrono y activo a nivel bajo.
//////////////////////////////////////////////////////////////////////////////////
import tanh_pkg::*;
module tanh (
    tanh_bus.tg tanh_if
);

logic signed [0:-DATA_WIDTH] x; //Entrada y entrada al sumador
logic signed [0:-DATA_WIDTH] aux_out; 
logic signed [0:-DATA_WIDTH] op2; //Entrada sumador
logic signed [0:-DATA_WIDTH] op3; //Entrada sumador
logic signed [0:-DATA_WIDTH] x2;
logic signed [0:-DATA_WIDTH] x3;
logic signed [0:-DATA_WIDTH] x5;

// Coeficientes constantes en formato Q1.7 ([0:-COEF_WIDTH] = 8 bits con signo)
// Valor entero = coeficiente * 2^7, redondeado y en complemento a 2
localparam logic signed [0:-COEF_WIDTH] A3 = 8'sb1_1010101; // -43/128 = -0,3359 (~ -1/3)
localparam logic signed [0:-COEF_WIDTH] A5 = 8'sb0_0010001; //  17/128 =  0,1328 (~ 2/15)

logic en_out;

// Sincronizar el dato de entrada con el reloj
always_ff @(posedge tanh_if.clk, negedge tanh_if.rst_n)
begin

    if (~tanh_if.rst_n) begin
        x <= '0;
    end else begin
        if (tanh_if.we) begin
            x <= tanh_if.data_in;
        end
    end
end

// Sincronizar la salida de la operacion con rising clk
always_ff @(posedge tanh_if.clk, negedge tanh_if.rst_n)
begin
    if (~tanh_if.rst_n) begin
        en_out            <= 1'b0;
        tanh_if.DataValid <= 1'b0;
    end else begin
        en_out            <= tanh_if.we;   // en_out recibe lo que valía 'we' antes del flanco
        tanh_if.DataValid <= en_out;       // DataValid recibe lo que valía 'en_out' ANTES del flanco
    end
end

always_ff @(posedge tanh_if.clk, negedge tanh_if.rst_n)
begin
    if (~tanh_if.rst_n) begin
        tanh_if.tang_out <= '0;
    end else begin
        if (en_out) begin                  // CAMBIO
            tanh_if.tang_out <= aux_out;
        end
    end
end

    
// OPERACION: cinco multiplicadores de dos entradas y un sumador de tres entradas 
// Combinacional

// Calcular el tiempo que tardaremos en realizar operacion -- Restricion del ciclo de reloj

// PIPELINE ()
// Sincronizar operaciones con el reloj a la salida de la multiplicacion
//       La multiplicacion de los coeficientes con los datos son dependientes del reloj
//       

multi #(.DATA_WIDTH(DATA_WIDTH), .OP1_WIDTH(DATA_WIDTH)) Multi1(
    .x1(x),
    .x2(x),
    .y(x2)
);

multi #(.DATA_WIDTH(DATA_WIDTH), .OP1_WIDTH(DATA_WIDTH)) Multi2(
    .x1(x),
    .x2(x2),
    .y(x3)
);

multi #(.DATA_WIDTH(DATA_WIDTH), .OP1_WIDTH(DATA_WIDTH)) Multi3(
    .x1(x2),
    .x2(x3),
    .y(x5)
);

multi #(.DATA_WIDTH(DATA_WIDTH), .OP1_WIDTH(COEF_WIDTH))Multi4(
    .x1(A3), //a
    .x2(x3), //x
    .y(op2)
);

multi #(.DATA_WIDTH(DATA_WIDTH), .OP1_WIDTH(COEF_WIDTH))Multi5(
    .x1(A5), //a
    .x2(x5), //x
    .y(op3)
);

Sumador sumador (
    .operando_1(x),
    .operando_2(op2),
    .operando_3(op3),
    .resultado_suma(aux_out)
);

endmodule
