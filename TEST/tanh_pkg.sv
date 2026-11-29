package tanh_pkg;
  localparam int DATA_WIDTH = 8; //Se pueden usar en la instancia de un módulo tang_hiper
  localparam int COEF_WIDTH = 7; 
  `include "tanh_transaction.svh"
  `include "tanh_driver.svh"
  `include "tanh_monitor.svh"
  `include "tanh_scoreboard.svh"

endpackage