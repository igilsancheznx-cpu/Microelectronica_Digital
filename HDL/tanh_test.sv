import tanh_pkg::*;
program automatic tanh_test(
    tanh_bus.test tanh_if
);

// Objetos de cada clase
tanh_transaction tr;
tanh_driver      drv;
Monitor          mon;
scoreboard       scb;

// Comunicacion entre el monitor y el scoreboard
mailbox #(tanh_transaction) mon2scb;
event mon2scb_done;

localparam int NUM_DATOS = 50; // Numeros aleatorios a enviar
localparam int HUECO     = 0;  // Ciclos libres entre datos, los necesita el monitor

initial begin
    mon2scb = new(); // Mailbox para comunicar monitor y scoreboard

    tr  = new();
    drv = new(tanh_if);
    mon = new(tanh_if, mon2scb, mon2scb_done);
    scb = new(mon2scb, mon2scb_done);

    fork
        mon.run();
        scb.verify();
    join_none

    // Inicializar las se√±ales y aplicar el reset (TEST 3 parte 1)
    
    tanh_if.cb.rst_n   <= 1'b0;
    tanh_if.cb.we      <= 1'b0;
    tanh_if.cb.data_in <= '0;
    repeat (3) @(tanh_if.cb);
    tanh_if.cb.rst_n   <= 1'b1;
    @(tanh_if.cb);

    // we fijo a 1: solo se aleatoriza data_in
    tr.we.rand_mode(0);
    tr.we = 1'b1;
    
    
    // TEST casos extremos(0∫, -45∫, +45∫ y cercanos a 0∫)
    $display("[TEST 06] Probando casos extremos y entorno de 0..."); 
    tr.data_in = 9'sd0;    drv.run(tr); repeat (HUECO) @(tanh_if.cb); // (0∫)
    tr.data_in = -9'sd201; drv.run(tr); repeat (HUECO) @(tanh_if.cb); // (-45∫)
    tr.data_in = 9'sd201;  drv.run(tr); repeat (HUECO) @(tanh_if.cb); // (+45∫)
    tr.data_in = -9'sd3;   drv.run(tr); repeat (HUECO) @(tanh_if.cb); // (Cercano a 0 -)
    tr.data_in = 9'sd3;    drv.run(tr); repeat (HUECO) @(tanh_if.cb); // (Cercano a 0 +)
    
    
    // TEST Valores fuera de rango (< -45∫ y > +45∫)
    $display("[TEST 05] Probando valores fuera de rango...");        
    tr.data_in = -9'sd240; drv.run(tr); repeat (HUECO) @(tanh_if.cb); // (Inferior a -45∫)
    tr.data_in = 9'sd240;  drv.run(tr); repeat (HUECO) @(tanh_if.cb); // (Superior a +45∫)

    // Enviar los datos aleatorios
    for (int i = 0; i < NUM_DATOS; i++) begin
        if (!tr.randomize()) $fatal(1, "[TEST] Fallo al aleatorizar el dato %0d", i);
        drv.run(tr);
        repeat (HUECO) @(tanh_if.cb);
    end

    // Esperar a que salgan los ultimos resultados
    repeat (5) @(tanh_if.cb);


    // TEST Reset en medio de un calculo
    $display("[TEST 03] Probando reset en mitad de un calculo..."); 
    tr.data_in = 9'sd150;                                         
    drv.run(tr);                                                  // (Inicia el calculo)
    tanh_if.cb.rst_n <= 1'b0;                                     // (Activa reset a mitad)
    repeat (2) @(tanh_if.cb);                                     
    tanh_if.cb.rst_n <= 1'b1;                                     
    @(tanh_if.cb);                                                

    // Finalizar simulacion
    scb.report();
    if (scb.checks != NUM_DATOS +7) begin //Se han aÒadido 7 test
        $error("[TEST] Enviados %0d datos, pero solo se han comprobado %0d", NUM_DATOS +7, scb.checks);
    end
    $stop;
end
endprogram
