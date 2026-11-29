package tanh_pkg;
  localparam int DATA_WIDTH = 8; //Se pueden usar en la instancia de un módulo tang_hiper
  localparam int COEF_WIDTH = 7; 
  typedef enum {DIRIGIDO, ALEATORIO, FICHERO} fase_t; // Fases del test
  `include "tanh_transaction.svh"
  `include "tanh_driver.svh"
  `include "tanh_monitor.svh"
  `include "tanh_coverage.svh"
  `include "tanh_scoreboard.svh"

endpackage