function OFDMSym = OFDM(TxSymbols, N)
% OFDM: Modulador multi-portadora (Frecuencia a Tiempo).
% 1. Divide el flujo de símbolos en bloques de tamaño N (tamaño FFT).
% 2. Aplica la IFFT para crear subportadoras ortogonales en el tiempo.

% Calcular cuántos bloques de tamaño N necesitamos
    num_symbols = length(TxSymbols);
    num_blocks = ceil(num_symbols / N);
    
    % Rellenar con ceros hasta que el total sea múltiplo de N
    total_required = num_blocks * N;
    TxSymbols_padded = [TxSymbols(:); zeros(total_required - num_symbols, 1)];
    
    % Ahora el reshape nunca fallará
    matrix = reshape(TxSymbols_padded, N, []);
    OFDMSym = ifft(matrix, N);
    OFDMSym = OFDMSym(:);
end