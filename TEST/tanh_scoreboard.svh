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
    // Tabla de referencia: clave = entrada x (entero Q1.8), valor = tanh esperado (entero)
    int expected_tbl [int];

    // Comunicacion con otras clases
    mailbox #(tanh_transaction) mon2scb; // Recibe transacciones del Monitor
    event  mon2scb_done;            // Avisa de que la transaccion se ha comprobado

    // Control por fases, lo modifica el test
    fase_t fase      = DIRIGIDO; // Fase actual
    bit    comprobar = 0;        // 1: compara con la tabla, 0: solo cobertura (los dirigidos los comprueban las aserciones)
    int    recibidos = 0;        // Datos recibidos, se comprueben o no
    tanh_coverage cov;

    int errors = 0;  // Contador de errores
    int checks = 0;  // Contador de comprobaciones
    int TOL    = 2;  // Tolerancia en LSB (truncado de los multiplicadores y coeficientes redondeados)

    function new(mailbox #(tanh_transaction) mbx_from_monitor, event mon2scb_done, string csv_file = "TEST/tanh_ref.csv");
        this.mon2scb      = mbx_from_monitor;
        this.mon2scb_done = mon2scb_done;
        cov = new();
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
            if      ($sscanf(line, "%d;%d", x, y) == 2) expected_tbl[x] = y;
            else if ($sscanf(line, "%d,%d", x, y) == 2) expected_tbl[x] = y;
        end
        $fclose(fd);

        if (expected_tbl.num() == 0) $fatal(1, "[SCB] El fichero %s no contiene datos validos", fname);
        $display("[SCB] Cargados %0d valores de referencia desde %s", expected_tbl.num(), fname);
    endfunction

    // Comprueba cada transaccion recibida del monitor
    task verify();
        tanh_transaction tr_observed;
        int x, got, exp_v, diff;
        forever begin
            // Espera a que el Monitor envie una transaccion (entrada + salida emparejadas)
            mon2scb.get(tr_observed);
            x   = int'(tr_observed.data_in);   // entrada aplicada (con signo)
            got = int'(tr_observed.tang_out); // salida observada en el DUT

            // Todos los datos cuentan para la cobertura
            recibidos++;
            cov.muestrear(fase, x);

            if (!comprobar) begin
                $display("[SCB] @%0t: %s  x=%0d  tang_out=%0d (sin comparar con la tabla)", $time, fase.name(), x, tr_observed.tang_out);
            end else if (!expected_tbl.exists(x)) begin
                $warning("[SCB] @%0t: Entrada x=%0d (%f) no esta en la tabla de referencia", $time, x, real'(x) / 256.0);
            end else begin
                exp_v = expected_tbl[x];
                diff  = (got > exp_v) ? (got - exp_v) : (exp_v - got);
                checks++;

                if (diff <= TOL) begin
                    $display("[SCB] @%0t: OK.    x=%f  esperado=%f  obtenido=%f  (diff=%0d LSB)", $time, real'(x) / 256.0, real'(exp_v) / 256.0, real'(got) / 256.0, diff);
                end else begin
                    errors++;
                    $error("[SCB] @%0t: *** FALLO ***  x=%f  esperado=%f  obtenido=%f  (diff=%0d LSB)", $time, real'(x) / 256.0, real'(exp_v) / 256.0, real'(got) / 256.0, diff);
                end
            end
            -> mon2scb_done;
        end // forever
    endtask

    // Resumen final, llamar al acabar el test
    function void report();
        $display("[SCB] ==================================================");
        $display("[SCB] Comprobaciones: %0d   Errores: %0d   (tolerancia = %0d LSB)",
                 checks, errors, TOL);
        if (errors == 0) $display("[SCB] TEST SUPERADO");
        else             $display("[SCB] TEST FALLIDO");
        $display("[SCB] ==================================================");
    endfunction

endclass
