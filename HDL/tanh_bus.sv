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

endinterface
