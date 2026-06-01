function OFDMSymRx = CyclicPrefix2(OFDMCPRx, N, L)
% CYCLICPREFIX2: Elimina el intervalo de guarda en el receptor.
% Objetivo: Descartar redundancia y preparar la señal para la FFT de N muestras.
    mat = reshape(OFDMCPRx, N + L, []);
    OFDMSymRx = mat(L+1:end, :);
    OFDMSymRx = OFDMSymRx(:);
end