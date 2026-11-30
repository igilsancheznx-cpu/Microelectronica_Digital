`timescale 1ns/1ps
//////////////////////////////////////////////////////////////////////////////////
// Module Name: multi
// Description: Multiplicador combinacional parametrizable en punto fijo con signo.
//              x1 (formato [0:-OP1_WIDTH]) se multiplica por x2 (formato
//              [0:-DATA_WIDTH]). El producto completo se guarda en aux_multi y
//              despues se trunca al formato de salida [0:-DATA_WIDTH], eliminando
//              los bits fraccionarios menos significativos que sobran.
//              Se usa para calcular las potencias de x y los productos por los
//              coeficientes en tang_hiper.
//////////////////////////////////////////////////////////////////////////////////
module multi #(
    parameter int DATA_WIDTH,
    parameter int OP1_WIDTH
)(
    input  logic signed  [0:-OP1_WIDTH] x1, //a o x
    input  logic signed  [0:-DATA_WIDTH] x2, //x
    output logic signed [0:-DATA_WIDTH] y  //out
    );
    
   logic signed [1:-(OP1_WIDTH+DATA_WIDTH)] aux_multi;
   
   always_comb begin
        aux_multi = x1 * x2;
        y = aux_multi[0:-DATA_WIDTH];
   end
       
endmodule
