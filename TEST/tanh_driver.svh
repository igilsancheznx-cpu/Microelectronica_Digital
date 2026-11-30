`timescale 1ns/1ps
import tanh_pkg::*;
class tanh_driver;
  virtual interface tanh_bus.test vif;          // apunta a la interfaz física

  function new(virtual tanh_bus tanh_if);
    this.vif = tanh_if;             // vif apunta a la interfaz física
  endfunction

  task run(tanh_transaction tr);
    if (tr == null) begin
      $error("no se apunta a ningun handle");
      return;
    end
    //$display("");
    //$display("[Driver] @%0t: we = %d, data_in = %f", $time, tr.we, real'(tr.data_in) / 256.0);
    vif.cb.data_in <= tr.data_in;
    vif.cb.we <= tr.we;
    @(vif.cb);
    vif.cb.we <= 1'b0;          // pulso de exactamente 1 ciclo
  endtask
endclass: tanh_driver
