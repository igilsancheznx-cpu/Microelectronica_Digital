`timescale 1ns/1ps
import tanh_pkg::*;
interface tanh_bus (input logic clk);
    logic rst_n;
    logic we;
    logic DataValid;
    logic signed [0:-DATA_WIDTH] data_in;
    logic signed [0:-DATA_WIDTH] tang_out;

    clocking cb @(posedge clk); //usado por el testbench
    default input #1step output #2ns; // Lee las entradas 1 tick después,
                                      //conduce salidas 2ns despues
    //Señales tb -> DUT; tb escribe
      output rst_n, we, data_in;
    //Señales DUT -> tb; tb lee
      input DataValid, tang_out;
    endclocking

    modport tg( //main bus to calculate tangent
      input clk, rst_n, we, data_in,
      output tang_out, DataValid
    );

    modport test( //testbench: driver y monitor
      input clk,
      input rst_n,
      input we,
      input data_in,
      clocking cb
    );


//Aserciones Concurrentes

// Test ID 4: Señalización de dato válido (latencia de 1 ciclo tras we)
    property p_latencia_datavalid;
        @(posedge clk) disable iff (!rst_n)
        we |-> ##1 DataValid;
    endproperty

    assert_latencia: assert property (p_latencia_datavalid)
        else $error("[SVA ERROR] @%0t: DataValid no se activo 1 ciclo despues de we.", $time);

    // Test ID 3: Señal de reset (salidas a 0 mientras rst_n == 0)
    property p_reset_salidas;
        @(posedge clk)
        (!rst_n) |-> (tang_out == '0 && DataValid == 1'b0);
    endproperty

    assert_reset: assert property (p_reset_salidas)
        else $error("[SVA ERROR] @%0t: Salidas distintas de 0 durante el reset.", $time);


endinterface
