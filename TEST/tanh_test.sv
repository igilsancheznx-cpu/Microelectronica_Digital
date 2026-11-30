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
localparam int HUECO     = 2;  // Ciclos libres entre datos, los necesita el monitor

// Fase 1: fuera de rango, limites, cercanos a 0, conflictivos y cambio brusco
int dirigidos[] = '{-256, 255, -201, 201, 0, -1, 1, -15, 15, -16, 16, -201, 201};

// Envia un valor concreto (sin randomize no se aplica la restriccion de rango)
task enviar(int x);
    tr.data_in = x;
    drv.run(tr);
    repeat (HUECO) @(tanh_if.cb);
endtask

// Cambia de fase cuando ya han salido los datos de la anterior
task cambiar_fase(fase_t f, bit comprobar);
    repeat (5) @(tanh_if.cb);
    scb.fase      = f;
    scb.comprobar = comprobar;
endtask

// Envia un dato y aplica el reset antes de que salga el resultado (no llega al scoreboard)
task reset_en_calculo();
    tr.data_in = 9'sd100;
    drv.run(tr);
    tanh_if.cb.rst_n <= 1'b0;
    repeat (3) @(tanh_if.cb);
    tanh_if.cb.rst_n <= 1'b1;
    @(tanh_if.cb);
endtask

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

    // Inicializar las señales y aplicar el reset
    tanh_if.cb.rst_n   <= 1'b0;
    tanh_if.cb.we      <= 1'b0;
    tanh_if.cb.data_in <= '0;
    repeat (3) @(tanh_if.cb);
    tanh_if.cb.rst_n   <= 1'b1;
    @(tanh_if.cb);

    // we fijo a 1: solo se aleatoriza data_in
    tr.we.rand_mode(0);
    tr.we = 1'b1;

    // FASE 1: valores dirigidos, los comprueba la asercion a_dato_valido (tanh_tb)
    cambiar_fase(DIRIGIDO, 0);
    dirigidos_activos = 1;
    foreach (dirigidos[i]) enviar(dirigidos[i]);
    repeat (5) @(tanh_if.cb);
    dirigidos_activos = 0;

    // Reset en medio de un calculo, lo comprueba la asercion a_reset (tanh_tb)
    reset_en_calculo();

    // FASE 2: datos aleatorios (sin comprobar)
    cambiar_fase(ALEATORIO, 0);
    for (int i = 0; i < NUM_DATOS; i++) begin
        if (!tr.randomize()) $fatal(1, "[TEST] Fallo al aleatorizar el dato %0d", i);
        drv.run(tr);
        repeat (HUECO) @(tanh_if.cb);
    end

    // FASE 3: datos del fichero, los comprueba el scoreboard
    cambiar_fase(FICHERO, 1);
    foreach (scb.expected_tbl[x]) enviar(x);

    // Esperar a que salgan los ultimos resultados
    repeat (5) @(tanh_if.cb);

    // Finalizar simulacion
    scb.errors += errores_sva; // Los fallos de las aserciones tambien cuentan
    scb.report();
    scb.cov.report();
    if (checks_sva != $size(dirigidos)) begin
        $error("[TEST] Hay %0d dirigidos, pero solo %0d han cumplido a_dato_valido", $size(dirigidos), checks_sva);
    end
    if (scb.checks != scb.expected_tbl.num()) begin
        $error("[TEST] El fichero tiene %0d datos, pero se han comprobado %0d", scb.expected_tbl.num(), scb.checks);
    end
    if (scb.recibidos != $size(dirigidos) + NUM_DATOS + scb.expected_tbl.num()) begin
        $error("[TEST] Enviados %0d datos, pero se han recibido %0d", $size(dirigidos) + NUM_DATOS + scb.expected_tbl.num(), scb.recibidos);
    end
    $stop;
end
endprogram
