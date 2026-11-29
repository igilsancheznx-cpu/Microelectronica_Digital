// Cobertura funcional de los tres tests (dirigido, aleatorio y fichero)
class tanh_coverage;

    // Test 5 del plan: entradas fuera de rango, una por debajo y otra por encima
    covergroup cg_fuera_rango with function sample(int x);
        cp_x: coverpoint x {
            bins inferior = {[-256:-202]};
            bins superior = {[202:255]};
        }
    endgroup

    // Test 6 del plan: extremos (-45, 0 y 45 grados) y valores cercanos a 0
    covergroup cg_extremos with function sample(int x);
        cp_x: coverpoint x {
            bins minimo    = {-201};
            bins maximo    = {201};
            bins cero      = {0};
            bins cerca_neg = {[-16:-1]};
            bins cerca_pos = {[1:16]};
        }
    endgroup

    // Cada fase del test debe recorrer todas las zonas del rango valido
    covergroup cg_fases with function sample(fase_t f, int x);
        cp_fase: coverpoint f;
        cp_zona: coverpoint x {
            bins neg_grande = {[-201:-101]};
            bins neg_peq    = {[-100:-1]};
            bins pos_peq    = {[1:100]};
            bins pos_grande = {[101:201]};
        }
        fase_x_zona: cross cp_fase, cp_zona;
    endgroup

    function new();
        cg_fuera_rango = new();
        cg_extremos    = new();
        cg_fases       = new();
    endfunction

    function void muestrear(fase_t f, int x);
        cg_fuera_rango.sample(x);
        cg_extremos.sample(x);
        cg_fases.sample(f, x);
    endfunction

    function void report();
        $display("[COV] fuera_rango=%0.1f%%  extremos=%0.1f%%  fases=%0.1f%%",
                 cg_fuera_rango.get_inst_coverage(), cg_extremos.get_inst_coverage(), cg_fases.get_inst_coverage());
    endfunction

endclass
