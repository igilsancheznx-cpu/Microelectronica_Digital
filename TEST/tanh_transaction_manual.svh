`timescale 1ns/1ps
// Clase derivada de tanh_transaction: hereda todas las señales sin cambios.
// Lo unico que cambia es que data_in deja de ser random y vale lo que se le asigne.
import tanh_pkg::*;
class tanh_transaction_manual extends tanh_transaction;

    // randomize() llama a esta funcion antes de generar valores
    function void pre_randomize();
        data_in.rand_mode(0);
    endfunction

endclass
