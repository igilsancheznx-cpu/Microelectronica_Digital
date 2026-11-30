package tanh_pkg;
  localparam int DATA_WIDTH = 8; //Se pueden usar en la instancia de un módulo tang_hiper
  localparam int COEF_WIDTH = 7; 
  typedef enum {DIRIGIDO, ALEATORIO, FICHERO} fase_t; // Fases del test
  // Comunicacion entre el test y las aserciones concurrentes de tanh_tb
  bit dirigidos_activos = 0; // 1: a_dato_valido comprueba los datos enviados
  int checks_sva = 0;        // Datos dirigidos que han cumplido a_dato_valido
  int errores_sva = 0;       // Fallos de las aserciones
  `include "tanh_transaction.svh"
  `include "tanh_driver.svh"
  `include "tanh_monitor.svh"
  `include "tanh_coverage.svh"
  `include "tanh_scoreboard.svh"

endpackage