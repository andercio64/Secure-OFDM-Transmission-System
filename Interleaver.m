function INTout = Interleaver(data, C, R)
% INTERLEAVER: Entrelazador matricial de bits.
% 1. Añade padding de ceros para ajustar los datos al tamaño de la matriz (C x R).
% 2. Reordena los bits (reshape + permute) para dispersar errores en ráfaga.
    sz = C * R;
    pad = mod(sz - mod(length(data), sz), sz);
    temp = [data(:); zeros(pad, 1)];
    mat = reshape(temp, C, R, []);
    INTout = reshape(permute(mat, [2 1 3]), [], 1);
end
