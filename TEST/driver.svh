class driver;
  virtual tangente_bus.test vif;          // apunta a la interfaz física
  mailbox #(tg_transaction) drv2mon;   // aviso al monitor de lo que se envía
  int unsigned gap = 0;             // ciclos de espera tras cada dato

  function new(virtual tangente_bus.test vif, mailbox #(tg_transaction) drv2mon);
    this.vif     = vif;
    this.drv2mon = drv2mon;
  endfunction

  task run(tg_transaction tr);
    if (tr == null) begin
      $error("no se apunta a ningun handle");
      return;
    end
    $write("tiempo :", $time);  tr.display_info();

    vif.cb.data_in       <= tr.rand_x;
    vif.cb.we <= 1'b1;
    drv2mon.put(tr);                // el test crea un 'new' por dato, no hace falta copiar
    @(vif.cb);
    vif.cb.we <= 1'b0;     // pulso de exactamente 1 ciclo
    repeat (gap) @(vif.cb);     // hueco hasta el siguiente dato
  endtask
endclass: driver
