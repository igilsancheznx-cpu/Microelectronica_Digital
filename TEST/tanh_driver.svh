import tanh_pkg::*;
class tanh_driver;
  virtual interface tanh_bus.test vif;          // apunta a la interfaz física
  
  int unsigned gap = 0;             // ciclos de espera tras cada dato

  function new(virtual tanh_bus tanh_if);
    this.vif = tanh_if;             // vif apunta a la interfaz física
  endfunction

  task run(tanh_transaction tr);
    if (tr == null) begin
      $error("no se apunta a ningun handle");
      return;
    end
    $write("tiempo :", $time);  tr.display_info();

    $display("");
    $display("[Driver] @%0t: we = %d, data_in = %h", $time, tr.we, tr.data_in);
    vif.cb.data_in <= tr.data_in;
    vif.cb.we <= tr.we;
    @(vif.cb);
    vif.cb.we <= 1'b0;          // pulso de exactamente 1 ciclo
    repeat (gap) @(vif.cb);     // hueco hasta el siguiente dato
  endtask
endclass: tanh_driver
