function [TxSymbols, zp] = IQmod(bits, M, NF)
% IQMOD: Modulador digital de símbolos complejos.
% 1. Agrupa bits según el orden M y añade padding si es necesario.
% 2. Mapea bits a coordenadas I/Q (amplitud/fase) con potencia normalizada.
% 3. Asegura que el número de símbolos sea múltiplo de portadoras activas (NF).
    bps = log2(M);
    pad_bits = mod(bps - mod(length(bits), bps), bps);
    data = [bits(:); zeros(pad_bits, 1)];
    qam_syms = qammod(data, M, 'InputType', 'bit', 'UnitAveragePower', true);
    sym_pad = mod(NF - mod(length(qam_syms), NF), NF);
    TxSymbols = [qam_syms; zeros(sym_pad, 1)];
    zp = pad_bits + sym_pad * bps;
end