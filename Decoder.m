function DECout = Decoder(DECin, CL, punct, expected_len)
% DECODER: Decodificador de canal mediante algoritmo de Viterbi.
% 1. Define el 'trellis' (reglas de codificación) con polinomios [23 35].
% 2. Si punct=3, aplica 'depuncturing' para tasa 3/4 usando el patrón [1 1 0].
% 3. Ejecuta vitdec para corregir errores de bit producidos en el canal.
% 4. Recorta el resultado para recuperar la longitud exacta del mensaje original.
    trellis = poly2trellis(CL, [23 35]);
    if punct == 3
        p_pattern = repmat([1;1;0], ceil(expected_len*2/2), 1); % Simplificado
        % MATLAB vitdec maneja puncturing si se le pasa el patrón
        DECout = vitdec(double(DECin), trellis, 30, 'trunc', 'hard', [1 1 0]);
    else
        DECout = vitdec(double(DECin), trellis, 30, 'trunc', 'hard');
    end
    DECout = DECout(1:expected_len);
end