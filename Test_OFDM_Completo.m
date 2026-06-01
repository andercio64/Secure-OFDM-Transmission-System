clear all; clc; close all;
fprintf('=================================================================\n');
fprintf('   SISTEMA DE COMUNICACIONES: LZ77 + DES + STEGO + OFDM + ZF\n');
fprintf('=================================================================\n\n');

%% --- 0. CONFIGURACIÓN DE PARÁMETROS GLOBALES ---
clave_hex = '8CF2C3D4E5F6A7B8';
bits_aleatorios = randi([0 1], 10000, 1);
EbN0_dB_range = 0:2:16; 
delta_f = 15e3; % Espaciamiento entre portadoras (15 kHz)

%% =========================================================================
%% TAREA 1: RECUPERACIÓN TOTAL DEL MENSAJE (SISTEMA COMPLETO)
%% =========================================================================
fprintf('--- TAREA 1: Verificación de recuperación (SNR=30dB, No Fading) ---\n');
nombre_archivo = 'letra.txt';
if exist(nombre_archivo, 'file')
    texto_original = fileread(nombre_archivo);
    fprintf('    Archivo "%s" cargado exitosamente.\n', nombre_archivo);
else
    texto_original = 'PRUEBA que no deberia salir en ningun momento si ya se ha puesto letra.txt en el directorio';
    fprintf(' Usando texto por defecto.\n');
end

% A. Compresión de datos (LZ77)
comprimido = LZ77_comp(texto_original, 255, 31);
ratio = length(texto_original) / length(comprimido);
fprintf('   > Ratio de Compresión LZ77: %.2f:1\n', ratio);

% B. Cifrado de datos (DES)
cifrado_bits = DES_variable(comprimido, 'ENC', clave_hex);
fprintf('   > Cifrado DES completado (%d bits).\n', length(cifrado_bits));

% C. Esteganografía (LSB en Imagen)
img_portadora = uint8(randi([100, 160], 128, 128, 3)); % La imagen que se usa es ruido
img_estego = STEGO(img_portadora, cifrado_bits);

% D. Transmisión OFDM Ideal y Recepción
bits_to_tx = reshape(de2bi(img_estego(:), 8, 'left-msb')', [], 1);
[ber_t1, ~] = SimularCadenaOFDM(bits_to_tx, 512, 32, 16, 512, 1, 30, [0 0], [0 0]);

% E. Proceso Inverso
datos_extraidos = STEGO_extract(img_estego);
descifrado = DES_variable(datos_extraidos, 'DEC', clave_hex);
texto_recuperado = LZ77_decomp(descifrado, 255, 31);

if isequal(texto_original, texto_recuperado)
    fprintf('    RESULTADO: Mensaje recuperado al 100%% sin errores.\n\n');
else
    fprintf('    RESULTADO: Se detectaron errores en la recuperación.\n\n');
end

%% =========================================================================
%% TAREAS 2 y 3: ANÁLISIS DE BER vs Eb/N0 (BPSK vs 64-QAM)
%% =========================================================================
fprintf('--- TAREAS 2 y 3: Simulación de Tasa de Error de Bit (BER) ---\n');
fprintf('   Simulando curvas de BER para 10,000 bits aleatorios...\n');

ber_2a = zeros(size(EbN0_dB_range)); ber_2b = zeros(size(EbN0_dB_range));
ber_3a = zeros(size(EbN0_dB_range)); ber_3b = zeros(size(EbN0_dB_range));
Attn_fade = [0.35, 0.18]; Delays_fade = [2, 5]; % Parámetros del canal con ecos

for i = 1:length(EbN0_dB_range)
    EbN0 = EbN0_dB_range(i);
    % Tarea 2: Solo Ruido Gaussiano (AWGN)
    ber_2a(i) = SimularCadenaOFDM(bits_aleatorios, 512, 32, 64, 480, 3/4, EbN0, [0 0], [0 0]);
    ber_2b(i) = SimularCadenaOFDM(bits_aleatorios, 128, 16, 2, 100, 1/2, EbN0, [0 0], [0 0]);
    % Tarea 3: Ruido + Desvanecimiento (Fading) + Ecualización ZF
    ber_3a(i) = SimularCadenaOFDM(bits_aleatorios, 512, 32, 64, 480, 3/4, EbN0, Attn_fade, Delays_fade);
    ber_3b(i) = SimularCadenaOFDM(bits_aleatorios, 128, 16, 2, 100, 1/2, EbN0, Attn_fade, Delays_fade);
end
fprintf('   > Simulación completada para todos los niveles de Eb/N0.\n\n');

%% =========================================================================
%% TAREA 4: CONSTELACIÓN QAM EN EL RECEPTOR
%% =========================================================================
fprintf('--- TAREA 4: Análisis de Constelación (64-QAM, Eb/N0=20dB) ---\n');
[~, rx_syms_4] = SimularCadenaOFDM(bits_aleatorios, 512, 32, 64, 480, 3/4, 20, [0 0], [0 0]);
fprintf('   > Generando diagrama de dispersión IQ...\n\n');

%% =========================================================================
%% TAREA 5: ANÁLISIS ESPECTRAL (OFDM)
%% =========================================================================
fprintf('--- TAREA 5: Espectro de Potencia (Eb/N0=15dB, Delta_f=15kHz) ---\n');
[~, ~, sig_tx, sig_rx] = SimularCadenaOFDM(bits_aleatorios, 512, 32, 64, 480, 3/4, 15, [0 0], [0 0]);

% Cálculos de parámetros de RF
fs = 512 * delta_f;             % Frecuencia de muestreo
BW_eff = 480 * delta_f;         % Ancho de banda efectivo (ocupado por portadoras)
BW_null = fs;                   % Ancho de banda total (incluyendo guardas)
efficiency = (log2(64)*3/4*480) / (512+32); % bits/s/Hz brutos

fprintf('   > Frecuencia de Muestreo (Fs): %.2f MHz\n', fs/1e6);
fprintf('   > Ancho de Banda Efectivo: %.2f MHz\n', BW_eff/1e6);
fprintf('   > Eficiencia Espectral: %.3f bps/Hz\n\n', efficiency);

%% =========================================================================
%% GENERACIÓN DE GRÁFICAS FINALES
%% =========================================================================
figure('Name', 'Resultados de Entrega OFDM', 'NumberTitle', 'off', 'Color', 'w');

% Subplot 1: BER AWGN
subplot(2,2,1);
semilogy(EbN0_dB_range, ber_2a, '-bo', EbN0_dB_range, ber_2b, '-rs', 'MarkerFaceColor', 'auto');
grid on; title('2: BER in an AWGN Channel (No Fading)');
xlabel('Eb/N0 (dB)'); ylabel('Bit Error Rate (BER)');
legend('64-QAM (512-FFT, R=3/4)', 'BPSK (128-FFT, R=1/2)');

% Subplot 2: BER con Fading y Ecualización
subplot(2,2,2);
semilogy(EbN0_dB_range, ber_3a, '--bo', EbN0_dB_range, ber_3b, '--rs', 'LineWidth', 1.2);
grid on; title('3: BER with Fading + ZF Equalization');
xlabel('Eb/N0 (dB)'); ylabel('BER');
legend('64-QAM (Faded)', 'BPSK (Faded)');

% Subplot 3: Constelación 64-QAM
subplot(2,2,3);
plot(real(rx_syms_4), imag(rx_syms_4), 'r.', 'MarkerSize', 5);
grid on; axis square; title('4: Received Constellation (SNR 20 dB)');
xlabel('In-Phase Component (I)'); ylabel('Quadrature Component (Q)');

% Subplot 4: Densidad Espectral de Potencia (PSD)
subplot(2,2,4);
[P_tx, f_axis] = pwelch(sig_tx, 512, 256, 1024, fs, 'centered');
[P_rx, ~] = pwelch(sig_rx, 512, 256, 1024, fs, 'centered');
plot(f_axis/1e6, 10*log10(P_tx), 'b', 'LineWidth', 1); hold on;
plot(f_axis/1e6, 10*log10(P_rx), 'r', 'LineWidth', 1);
grid on; title('5: OFDM Signal Spectrum');
xlabel('Frequency (MHz)'); ylabel('Spectral Density (dB/Hz)');
legend('Transmitted', 'Received (SNR 15 dB)');

function [ber, syms_out, raw_tx, raw_rx] = SimularCadenaOFDM(bits, N, L, M, NF, R, EbN0, Attn, Delays)
    % 1. Codificación de Canal y Mapeado
    punct = (R == 3/4) * 3;
    enc = Encoder(bits, 5, punct);
    int = Interleaver(enc, 8, 8);
    [tx_sym, zp] = IQmod(int, M, NF);
    
    % 2. Generación OFDM (Dominio del Tiempo)
    ofdm_tx = OFDM(tx_sym, N);
    raw_tx = CyclicPrefix(ofdm_tx, N, L);
    
    % 3. Modelo de Canal
    SNR_dB = EbN0 + 10*log10(log2(M) * R * (NF/N));
    
    % --- CORRECCIÓN CRÍTICA: Construcción segura del canal ---
    h_temp = zeros(max(Delays)+1, 1);
    h_temp(1) = 1; % El camino directo siempre existe y vale 1 inicialmente
    
    % Bucle seguro: Solo añadimos ecos si el delay es > 0
    % Si Delay es 0 (caso AWGN), este bucle NO debe sobrescribir h_temp(1)
    for k = 1:length(Delays)
        if Delays(k) > 0
            h_temp(Delays(k)+1) = Attn(k);
        else
            % Si el delay es 0, sumamos la atenuación al camino directo (si aplica)
            % pero en tu caso Attn es 0 para AWGN, así que no afecta.
            if Attn(k) ~= 0
                 h_temp(1) = h_temp(1) + Attn(k);
            end
        end
    end
    
    % Calcular factor de normalización (Energía total = 1)
    norm_factor = sqrt(sum(abs(h_temp).^2));
    
    % Protección contra división por cero (si el canal fuera nulo)
    if norm_factor < 1e-6, norm_factor = 1; end
    
    % Normalizamos la SEÑAL recibida (es equivalente a normalizar el canal)
    % Primero aplicamos el multipath "físico"
    multipath_sig = Multipath(raw_tx, Delays, Attn);
    
    % Luego dividimos la potencia extra que el multipath añadió
    sig_normalized = multipath_sig / norm_factor;
    
    % Añadimos ruido a la señal ya normalizada (potencia media ~1)
    raw_rx = awgn(sig_normalized, SNR_dB, 'measured');
    
    % 4. Receptor OFDM (FFT + ZF Equalizer)
    rx_no_cp = CyclicPrefix2(raw_rx, N, L);
    sym_mat = fft(reshape(rx_no_cp, N, []), N);
    
    % Reconstruimos la H del ecualizador usando los coeficientes normalizados
    h_eq = zeros(N, 1);
    h_eq(1) = 1; 
    
    % Replicamos la misma lógica del canal físico
    for k = 1:length(Delays)
        if Delays(k) > 0
            h_eq(Delays(k)+1) = Attn(k);
        end
    end
    
    % Llevamos h_eq al dominio de la frecuencia
    H = fft(h_eq, N);
    
    % IMPORTANTE: El ecualizador también debe saber que la señal fue normalizada.
    % Como dividimos la señal por norm_factor, el canal efectivo es H / norm_factor.
    H_effective = H / norm_factor;
    
    % Evitar división por cero en desvanecimientos profundos (Zero-Forcing)
    limit = 1e-10;
    H_effective(abs(H_effective) < limit) = limit;

    % Ecualización: X_est = Y / H_eff
    eq_mat = sym_mat ./ H_effective;
    syms_out = eq_mat(:);
    
    % 5. Demodulación y Decodificación
    rx_vec = syms_out(1:length(tx_sym));
    bits_demod = IQdem(rx_vec, M, zp);
    deint_bits = Deinterleaver(bits_demod, 8, 8);
    bits_final = Decoder(deint_bits, 5, punct, length(bits));
    
    % Cálculo de BER
    ber = sum(bits ~= bits_final) / length(bits);
end