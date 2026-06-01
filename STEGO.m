function STEout = STEGO(image, STEin)
% STEGO: Oculta datos binarios en una imagen BMP usando LSB
% -------------------------------------------------------------------------
% Inputs:
%   image  - Imagen portadora (BMP) como matriz o nombre de archivo
%   STEin  - Datos binarios a ocultar (vector de 0s y 1s)
% Output:
%   STEout - Imagen estego con datos ocultos
% -------------------------------------------------------------------------
% Ejemplos:
%   STEout = STEGO('portadora.bmp', datos_binarios);
%   STEout = STEGO(imagen_matrix, datos_binarios);
% -------------------------------------------------------------------------

    fprintf('=== INICIANDO ESTEGANOGRAFÍA LSB ===\n\n');
    
    % 1. CARGAR Y VERIFICAR IMAGEN
    fprintf('1. PROCESANDO IMAGEN PORTADORA:\n');
    if ischar(image)
        % Si es string, cargar desde archivo
        fprintf('   Cargando imagen: %s\n', image);
        img_data = imread(image);
        
        % Verificar que sea BMP
        [~, ~, ext] = fileparts(image);
        if ~strcmpi(ext, '.bmp')
            warning('Recomendado usar formato BMP para mejor compatibilidad');
        end
    else
        % Si ya es matriz de imagen
        img_data = image;
        fprintf('   Imagen proporcionada como matriz\n');
    end
    
    % Información de la imagen
    [alto, ancho, canales] = size(img_data);
    fprintf('   Dimensiones: %d x %d pixels\n', alto, ancho);
    fprintf('   Canales: %d\n', canales);
    fprintf('   Capacidad máxima: %d bits\n\n', alto * ancho * canales);
    
    % 2. VERIFICAR DATOS DE ENTRADA
    fprintf('2. VERIFICANDO DATOS A OCULTAR:\n');
    
    % Convertir a vector binario si es necesario
    if ischar(STEin)
        fprintf('   Convirtiendo string a binario...\n');
        STEin_bin = string_to_binary(STEin);
    elseif isa(STEin, 'uint8')
        fprintf('   Convirtiendo bytes a binario...\n');
        STEin_bin = uint8_to_binary(STEin);
    else
        % Asumir que ya es binario
        STEin_bin = STEin;
    end
    
    % Verificar que sean 0s y 1s
    if ~all(ismember(STEin_bin, [0, 1]))
        error('STEin debe contener solo 0s y 1s');
    end
    
    datos_length = length(STEin_bin);
    fprintf('   Datos a ocultar: %d bits\n', datos_length);
    
    % 3. VERIFICAR CAPACIDAD
    fprintf('3. VERIFICANDO CAPACIDAD:\n');
    capacidad_maxima = alto * ancho * canales;
    
    if datos_length > capacidad_maxima
        error('No hay suficiente capacidad en la imagen. Necesitas %d bits, capacidad: %d bits', ...
              datos_length, capacidad_maxima);
    end
    
    fprintf('   Capacidad utilizada: %.2f%%\n', (datos_length / capacidad_maxima) * 100);
    fprintf('   Bits libres: %d\n\n', capacidad_maxima - datos_length);
    
    % 4. AÑADIR MARCADORES DE INICIO Y FIN
    fprintf('4. PREPARANDO DATOS:\n');
    
    % Marcador de inicio y fin (32 bits cada uno)
    marcador_inicio = [1 0 1 0 1 0 1 0, 1 0 1 0 1 0 1 0, ...  % Patrón único
                       1 0 1 0 1 0 1 0, 1 0 1 0 1 0 1 0];
    
    marcador_fin =    [0 1 0 1 0 1 0 1, 0 1 0 1 0 1 0 1, ...   % Patrón único
                       0 1 0 1 0 1 0 1, 0 1 0 1 0 1 0 1];
    
    % Longitud de datos (32 bits)
    longitud_bits = de2bi(datos_length, 32, 'left-msb');
    
    % Datos completos: [inicio, longitud, datos, fin]
    datos_completos = [marcador_inicio, longitud_bits, STEin_bin, marcador_fin];
    total_bits = length(datos_completos);
    
    fprintf('   Marcador inicio: 32 bits\n');
    fprintf('   Longitud datos: 32 bits\n');
    fprintf('   Marcador fin: 32 bits\n');
    fprintf('   Total bits a ocultar: %d\n\n', total_bits);
    
    % Verificar capacidad nuevamente con marcadores
    if total_bits > capacidad_maxima
        error('No hay capacidad suficiente incluyendo marcadores. Necesitas %d bits', total_bits);
    end
    
    % 5. OCULTAR DATOS USANDO LSB
    fprintf('5. OCULTANDO DATOS (LSB):\n');
    
    % Crear copia de la imagen para modificar
    STEout = img_data;
    bit_index = 1;
    pixels_modificados = 0;
    
    for canal = 1:canales
        for fila = 1:alto
            for columna = 1:ancho
                if bit_index <= total_bits
                    % Obtener pixel actual
                    pixel_actual = STEout(fila, columna, canal);
                    
                    % Modificar LSB
                    if datos_completos(bit_index) == 1
                        % Forzar LSB a 1 (bit OR con 1)
                        pixel_nuevo = bitor(pixel_actual, 1);
                    else
                        % Forzar LSB a 0 (bit AND con 254)
                        pixel_nuevo = bitand(pixel_actual, 254);
                    end
                    
                    % Actualizar pixel
                    STEout(fila, columna, canal) = pixel_nuevo;
                    bit_index = bit_index + 1;
                    pixels_modificados = pixels_modificados + 1;
                else
                    break;
                end
            end
            if bit_index > total_bits
                break;
            end
        end
        if bit_index > total_bits
            break;
        end
    end
    
    fprintf('   Píxeles modificados: %d\n', pixels_modificados);
    fprintf('   Bits ocultados: %d\n', total_bits);
  
    
    % 6. CALCULAR MÉTRICAS DE CALIDAD
    fprintf('6. MÉTRICAS DE CALIDAD:\n');
    
    % PSNR (Peak Signal-to-Noise Ratio)
    mse_val = mean((double(img_data(:)) - double(STEout(:))).^2);
    if mse_val == 0
        psnr_val = inf;
    else
        psnr_val = 10 * log10(255^2 / mse_val);
    end
    
    fprintf('   PSNR: %.2f dB\n', psnr_val);
    fprintf('   MSE: %.6f\n', mse_val);
    
    % Cambio promedio por pixel
    cambio_promedio = mse_val / capacidad_maxima;
    fprintf('   Cambio promedio por pixel: %.4f\n', cambio_promedio);
    
    if psnr_val > 40
        fprintf('    Calidad excelente (imperceptible)\n');
    elseif psnr_val > 30
        fprintf('    Calidad buena (casi imperceptible)\n');
    else
        fprintf('    Calidad regular (ligeramente perceptible)\n');
    end
    
    fprintf('\n=== ESTEGANOGRAFÍA COMPLETADA ===\n');
end

% FUNCIONES AUXILIARES
function bin_array = string_to_binary(str)
    % Convierte string a array binario
    bin_array = [];
    for i = 1:length(str)
        char_bits = de2bi(double(str(i)), 8, 'left-msb');
        bin_array = [bin_array, char_bits];
    end
end

function bin_array = uint8_to_binary(data)
    % Convierte array uint8 a binario
    bin_array = [];
    for i = 1:length(data)
        byte_bits = de2bi(data(i), 8, 'left-msb');
        bin_array = [bin_array, byte_bits];
    end
end