`timescale 1ns/1ps
// Scoreboard class definition
// Compara la salida del DUT (tang_out) con el valor esperado de tanh(x) leido de
// una tabla de referencia exportada desde Excel a CSV.
//
// Formato del CSV (una fila por entrada, valores enteros escalados por 2^DATA_WIDTH):
//      x;tanh_esperado        p.ej.  -253;-194
// Se admite ';' o ',' como separador. Las lineas que no se puedan leer
// (cabecera, lineas vacias) se ignoran.
// La ruta del fichero es relativa al directorio de trabajo de QuestaSim (carpeta del .mpf).
import tanh_pkg::*;
class scoreboard;
    // Mismo tipo que tang_out en tanh_bus (Q1.8 con signo)
    typedef logic signed [0:-DATA_WIDTH] tang_t;

    // Tabla de referencia: clave = entrada x (entero Q1.8), valor = tanh esperado (Q1.8)
    tang_t expected_tbl [int];

    // Comunicacion con otras clases
    mailbox #(tanh_transaction) mon2scb; // Recibe transacciones del Monitor
    event  mon2scb_done;            // Avisa de que la transaccion se ha comprobado

    int errors = 0;  // Contador de errores
    int checks = 0;  // Contador de comprobaciones
    real TOL   = 5.0; // Tolerancia: el error relativo (en %) debe ser menor que este valor

    function new(mailbox #(tanh_transaction) mbx_from_monitor, event mon2scb_done, string csv_file = "TEST/tanh_ref.csv");
        this.mon2scb      = mbx_from_monitor;
        this.mon2scb_done = mon2scb_done;
        load_csv(csv_file);
    endfunction

    // Carga la tabla de referencia desde el CSV
    function void load_csv(string fname);
        int    fd, x, y;
        string line;

        fd = $fopen(fname, "r");
        if (fd == 0) $fatal(1, "[SCB] No se puede abrir el fichero de referencia %s", fname);

        // "x" es el valor de entrada e "y" el valor de salida
        while (!$feof(fd)) begin
            void'($fgets(line, fd));
            if ($sscanf(line, "%d;%d", x, y) == 2 || $sscanf(line, "%d,%d", x, y) == 2) begin
                // y se lee como int para detectar valores que no caben en tang_t
                if (int'(tang_t'(y)) != y) $error("[SCB] %s: el valor %0d (x=%0d) no cabe en el formato de tang_out, se descarta", fname, y, x);
                else                       expected_tbl[x] = tang_t'(y);
            end
        end
        $fclose(fd);

        if (expected_tbl.num() == 0) $fatal(1, "[SCB] El fichero %s no contiene datos validos", fname);
        $display("[SCB] Cargados %0d valores de referencia desde %s", expected_tbl.num(), fname);
    endfunction

    // Comprueba cada transaccion recibida del monitor
    task verify();
        tanh_transaction tr_observed;
        int x, got, diff;
        real err;     // error relativo en %
        tang_t exp_v; // valor esperado, en el formato de tang_out
        forever begin
            // Espera a que el Monitor envie una transaccion (entrada + salida emparejadas)
            mon2scb.get(tr_observed);
            x   = int'(tr_observed.data_in);   // entrada aplicada (con signo)
            got = int'(tr_observed.tang_out); // salida observada en el DUT

            if (!expected_tbl.exists(x)) begin
                $display("[SCB] @%0t: Entrada x=%0d (%f) no esta en la tabla, la comprueba solo la asercion", $time, x, real'(x) / 256.0);
            end else begin
                exp_v = expected_tbl[x];
                diff  = (got > exp_v) ? (got - exp_v) : (exp_v - got);
                // Error relativo al valor esperado. Si se espera 0 la salida debe ser exactamente 0
                if (exp_v == 0) err = (diff == 0) ? 0.0 : 100.0;
                else            err = 100.0 * real'(diff) / ((exp_v < 0) ? -real'(exp_v) : real'(exp_v));
                checks++;

                if (err < TOL) begin
                    $display("[SCB] @%0t: OK.    x=%f  esperado=%f  obtenido=%f  (error=%0.2f%%)", $time, real'(x) / 256.0, real'(exp_v) / 256.0, real'(got) / 256.0, err);
                end else begin
                    errors++;
                    $error("[SCB] @%0t: *** FALLO ***  x=%f  esperado=%f  obtenido=%f  (error=%0.2f%%)", $time, real'(x) / 256.0, real'(exp_v) / 256.0, real'(got) / 256.0, err);
                end
            end
            -> mon2scb_done;
        end // forever
    endtask

    // Resumen final, llamar al acabar el test
    function void report();
        $display("[SCB] ==================================================");
        $display("[SVA] Comprobaciones: %0d   Errores: %0d", checks_sva + errores_sva, errores_sva);
        $display("[SVA] Errores de reset: %0d", errores_reset);
        $display("[SCB] Comprobaciones con la tabla: %0d   Errores: %0d   (error < %0.1f%%)",
                 checks, errors, TOL);
        if (errors == 0 && errores_sva == 0 && errores_reset == 0) $display("[SCB] TEST SUPERADO");
        else             $display("[SCB] TEST FALLIDO");
        $display("[SCB] ==================================================");
    endfunction

endclass
