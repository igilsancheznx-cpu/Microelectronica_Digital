`timescale 1ns/1ps
import tanh_pkg::*;
program automatic tanh_test(
    tanh_bus.test tanh_if
);

// Objetos de cada clase
tanh_transaction tr;
tanh_transaction_manual tr_man; // Datos del fichero
tanh_driver      drv;
Monitor          mon;
scoreboard       scb;

// Comunicacion entre el monitor y el scoreboard
mailbox #(tanh_transaction) mon2scb;
event mon2scb_done;

localparam int NUM_DATOS = 50; // Numeros aleatorios a enviar
localparam int HUECO     = 2;  // Ciclos libres entre datos, los necesita el monitor

int checks_antes;   // Comprobaciones con la tabla antes de enviar el fichero
int checks_fichero; // Comprobaciones con la tabla de los datos del fichero
int total;          // Datos enviados en todo el test
int num_dato = 0;    // Numero del dato enviado (1, 2, 3...), para la cobertura

// Tests 5 y 6 del plan: fuera de rango, +-45 grados, 0 y cercanos a 0
int dirigidos[] = '{-256, 255, -201, 0, 201, -1, 1};

// COBERTURA (tests 5 y 6 del plan de pruebas)
// Test 5: dato de entrada fuera del rango [-201, 201] (+-45 grados)
covergroup cg_fuera_rango;
    cp_fuera: coverpoint int'(tr.data_in) {
        bins inferior = {[-256:-202]};
        bins superior = {[202:255]};
    }
endgroup

// Test 6: casos extremos (-45, 0 y 45 grados) y valores muy cercanos a 0
covergroup cg_extremos;
    cp_extremos: coverpoint int'(tr.data_in) {
        bins menos_45  = {-201};
        bins cero      = {0};
        bins mas_45    = {201};
        bins cerca_neg = {[-16:-1]};
        bins cerca_pos = {[1:16]};
    }
endgroup

// Minimo 50 datos enviados: un bin por decena, que se cubre al completar sus 10 datos
covergroup cg_num_datos;
    option.at_least = 10;
    cp_datos: coverpoint num_dato {
        bins decena_1 = {[1:25]};
        bins decena_2 = {[26:50]};
        bins decena_3 = {[51:60]};
        bins decena_4 = {[61:70]};
        bins decena_5 = {[71:75]};
    }
endgroup

cg_fuera_rango cov_fuera;
cg_extremos    cov_extremos;
cg_num_datos   cov_datos;

initial begin
    mon2scb = new(); // Mailbox para comunicar monitor y scoreboard

    tr   = new();
    tr_man = new();
    cov_fuera    = new();
    cov_extremos = new();
    cov_datos    = new();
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
    $display("[COV] Fuera de rango: %0.1f%%   Casos extremos: %0.1f%%   Minimo 50 datos: %0.1f%%",
             cov_fuera.get_coverage(), cov_extremos.get_coverage(), cov_datos.get_coverage());
    tanh_if.cb.rst_n   <= 1'b1;
    @(tanh_if.cb);

    // we fijo a 1: solo se aleatoriza data_in
    tr.we = 1'b1;

    // Enviar los datos aleatorios
    for (int i = 0; i < NUM_DATOS; i++) begin
        if (!tr.randomize()) $fatal(1, "[TEST] Fallo al aleatorizar el dato %0d", i);
        drv.run(tr);
        cov_fuera.sample();
        cov_extremos.sample();
        num_dato++;
        cov_datos.sample();
        repeat (HUECO) @(tanh_if.cb);
    end

    // Esperar a que salgan los ultimos resultados
    repeat (5) @(tanh_if.cb);

    // Segundo reset, lo comprueba la asercion a_reset (tanh_tb)
    tanh_if.cb.rst_n   <= 1'b0;
    repeat (2) @(tanh_if.cb); // Para que a_reset lo vea

    $display("[COV] Fuera de rango: %0.1f%%   Casos extremos: %0.1f%%   Minimo 50 datos: %0.1f%%",
             cov_fuera.get_coverage(), cov_extremos.get_coverage(), cov_datos.get_coverage());

    $display("DATOS ENVIADOS DESDE EL FICHERO: UPCASTING de la clase tanh_transaction (finaliza RANDOM)");
    tanh_if.cb.rst_n   <= 1'b1;
    @(tanh_if.cb);
    tr = tr_man;   // UPCASTING: utilizar una variable de entrada sin generación aleatoria

    // Enviar las entradas del fichero
    checks_antes = scb.checks;
    foreach (scb.expected_tbl[x]) begin
        tr.data_in = x;
        tr.we = 1'b1;
        drv.run(tr);
        cov_fuera.sample();
        cov_extremos.sample();
        num_dato++;
        cov_datos.sample();
        repeat (HUECO) @(tanh_if.cb);
    end

    // Esperar a que salgan los ultimos resultados
    repeat (5) @(tanh_if.cb);

    $display("[COV] Fuera de rango: %0.1f%%   Casos extremos: %0.1f%%   Minimo 50 datos: %0.1f%%",
             cov_fuera.get_coverage(), cov_extremos.get_coverage(), cov_datos.get_coverage());

    checks_fichero = scb.checks - checks_antes;

    // Enviar los valores dirigidos (completan la cobertura)
    foreach (dirigidos[i]) begin
        tr.data_in = dirigidos[i];
        drv.run(tr);
        cov_fuera.sample();
        cov_extremos.sample();
        num_dato++;
        cov_datos.sample();
        repeat (HUECO) @(tanh_if.cb);
    end

    // Esperar a que salgan los ultimos resultados
    repeat (5) @(tanh_if.cb);

    // Finalizar simulacion
    total = NUM_DATOS + scb.expected_tbl.num() + $size(dirigidos);
    scb.report();
    $display("[COV] Fuera de rango: %0.1f%%   Casos extremos: %0.1f%%   Minimo 50 datos: %0.1f%%",
             cov_fuera.get_coverage(), cov_extremos.get_coverage(), cov_datos.get_coverage());
    if (checks_sva + errores_sva != total) begin
        $error("[TEST] Enviados %0d datos, pero solo se han comprobado %0d", total, checks_sva + errores_sva);
    end
    if (checks_fichero != scb.expected_tbl.num()) begin
        $error("[TEST] El fichero tiene %0d datos, pero se han comprobado %0d", scb.expected_tbl.num(), checks_fichero);
    end
    $stop;
end
endprogram
