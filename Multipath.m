function MPOut = Multipath(sig, Delays, Attns)
% MULTIPATH: Simulador de canal con desvanecimiento por multitrayectoria (fading)
% 1. Inicializa la salida con la señal original y recorre los vectores de parámetros
% 2. Genera réplicas o "ecos" aplicando retardos y atenuaciones específicas a la señal
% 3. Suma estas réplicas a la señal original para emular las interferencias de un canal real
    MPOut = sig;
    for i = 1:length(Delays)
        if Delays(i) > 0
            path = [zeros(Delays(i), 1); sig(1:end-Delays(i))] * Attns(i);
            MPOut = MPOut + path;
        end
    end
end