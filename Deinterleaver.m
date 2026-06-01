function DEINTout = Deinterleaver(data, C, R)
    mat = reshape(data, R, C, []);
    DEINTout = reshape(permute(mat, [2 1 3]), [], 1);
end