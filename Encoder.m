function Enc_Data = Encoder(CEdata, CL, punct)
    trellis = poly2trellis(CL, [23 35]);
    Enc_Data = convenc(double(CEdata), trellis);
    if punct == 3 % Tasa 3/4
        p_pattern = repmat([1;1;0], ceil(length(Enc_Data)/3), 1);
        Enc_Data = Enc_Data(logical(p_pattern(1:length(Enc_Data))));
    end
end