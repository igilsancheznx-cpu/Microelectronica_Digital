`timescale 1ns/1ps
package tanh_pkg;
  localparam int DATA_WIDTH = 8; //Se pueden usar en la instancia de un módulo tang_hiper
  localparam int COEF_WIDTH = 7; 
  // Resultado de la asercion a_entrada_salida (tanh_tb)
  int checks_sva  = 0; // Datos que la cumplen
  int errores_sva = 0; // Datos que la incumplen
  int errores_reset = 0; // Fallos de la asercion a_reset (tanh_tb)
  `include "tanh_transaction.svh"
  `include "tanh_transaction_manual.svh"
  `include "tanh_driver.svh"
  `include "tanh_monitor.svh"
  `include "tanh_scoreboard.svh"

endpackage