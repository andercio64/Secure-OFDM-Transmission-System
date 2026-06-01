function datos_extraidos = STEGO_extract(STEout)
% STEGO_EXTRACT: Extrae datos ocultos de una imagen estego
% -------------------------------------------------------------------------
% Input:
%   STEout - Imagen estego con datos ocultos
% Output:
%   datos_extraidos - Datos binarios extraídos
% -------------------------------------------------------------------------

    fprintf('=== EXTRACCIÓN DE DATOS OCULTOS ===\n\n');
    
    % 1. INFORMACIÓN DE LA IMAGEN
    fprintf('1. ANALIZANDO IMAGEN ESTEGO:\n');
    [alto, ancho, canales] = size(STEout);
    fprintf('   Dimensiones: %d x %d pixels\n', alto, ancho);
    fprintf('   Canales: %d\n', canales);
    fprintf('   Capacidad máxima: %d bits\n\n', alto * ancho * canales);
    
    % 2. BUSCAR MARCADOR DE INICIO
    fprintf('2. BUSCANDO MARCADOR DE INICIO:\n');
    
    marcador_inicio_esperado = [1 0 1 0 1 0 1 0, 1 0 1 0 1 0 1 0, ...
                                1 0 1 0 1 0 1 0, 1 0 1 0 1 0 1 0];
    
    bits_extraidos = [];
    bit_index = 1;
    inicio_encontrado = false;
    posicion_inicio = 0;
    
    % Extraer todos los LSBs de la imagen
    for canal = 1:canales
        for fila = 1:alto
            for columna = 1:ancho
                % Extraer LSB
                pixel_actual = STEout(fila, columna, canal);
                lsb = bitand(pixel_actual, 1);
                bits_extraidos(bit_index) = lsb;
                bit_index = bit_index + 1;
            end
        end
    end
    
    % Buscar marcador de inicio
    for i = 1:length(bits_extraidos) - 31
        if isequal(bits_extraidos(i:i+31), marcador_inicio_esperado)
            inicio_encontrado = true;
            posicion_inicio = i + 32;  % Saltar marcador
            fprintf('    Marcador encontrado en posición: %d\n', i);
            break;
        end
    end
    
    if ~inicio_encontrado
        error('No se encontró el marcador de inicio. La imagen puede no contener datos ocultos.');
    end
    
    % 3. EXTRAER LONGITUD DE DATOS
    fprintf('3. EXTRAYENDO LONGITUD DE DATOS:\n');
    
    if posicion_inicio + 31 > length(bits_extraidos)
        error('Imagen corrupta o datos incompletos');
    end
    
    longitud_bits = bits_extraidos(posicion_inicio:posicion_inicio+31);
    longitud_datos = bi2de(longitud_bits, 'left-msb');
    posicion_datos = posicion_inicio + 32;
    
    fprintf('   Longitud de datos: %d bits\n', longitud_datos);
    
    % 4. EXTRAER DATOS
    fprintf('4. EXTRAYENDO DATOS:\n');
    
    if posicion_datos + longitud_datos - 1 > length(bits_extraidos)
        error('Datos incompletos en la imagen');
    end
    
    datos_binarios = bits_extraidos(posicion_datos:posicion_datos + longitud_datos - 1);
    fprintf('   Datos extraídos: %d bits\n', length(datos_binarios));
    
    % 5. VERIFICAR MARCADOR DE FIN
    fprintf('5. VERIFICANDO INTEGRIDAD:\n');
    
    posicion_fin_esperada = posicion_datos + longitud_datos;
    marcador_fin_esperado = [0 1 0 1 0 1 0 1, 0 1 0 1 0 1 0 1, ...
                             0 1 0 1 0 1 0 1, 0 1 0 1 0 1 0 1];
    
    if posicion_fin_esperada + 31 <= length(bits_extraidos)
        marcador_fin_extraido = bits_extraidos(posicion_fin_esperada:posicion_fin_esperada+31);
        
        if isequal(marcador_fin_extraido, marcador_fin_esperado)
            fprintf('    Marcador de fin verificado\n');
            fprintf('    Integridad de datos confirmada\n');
        else
            fprintf('     Marcador de fin no coincide (posible corrupción)\n');
        end
    else
        fprintf('     No se pudo verificar marcador de fin\n');
    end
    
    fprintf('\n=== EXTRACCIÓN COMPLETADA ===\n');
    
    datos_extraidos = datos_binarios;
end