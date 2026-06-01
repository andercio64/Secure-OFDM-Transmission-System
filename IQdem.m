function RxData = IQdem(RxSymbols, M, zp)
    bits_all = qamdemod(RxSymbols, M, 'OutputType', 'bit', 'UnitAveragePower', true);
    RxData = bits_all(1:end-zp);
end
