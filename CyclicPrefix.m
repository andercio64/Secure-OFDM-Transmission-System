function OFDMCP = CyclicPrefix(OFDMSym, N, L)
% CYCLICPREFIX: Añade intervalo de guarda (copia final al inicio).
% Objetivo: Absorber ecos del canal y eliminar la interferencia intersimbólica (ISI).
    mat = reshape(OFDMSym, N, []);
    OFDMCP = [mat(end-L+1:end, :); mat];
    OFDMCP = OFDMCP(:);
end