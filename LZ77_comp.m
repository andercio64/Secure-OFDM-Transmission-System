function compressed = LZ77_comp(input_string, search_window_size, lookahead_window_size)
% LZ77_COMP Compresión LZ77 
% Inputs:
%   input_string - String a comprimir
%   search_window_size - Tamaño de la ventana de búsqueda (recomendado: 255-1024)
%   lookahead_window_size - Tamaño de la ventana look-ahead (recomendado: 15-63)
%
% Output:
%   compressed - Datos comprimidos como array uint8

    % Añadir marcador de fin
    sourcestr = [input_string '$'];
    
    fprintf('LZ77 Compresión iniciada...\n');
    
    encoded_triplets = [];
    i = 1;
    input_length = length(sourcestr);
    
    while i <= input_length
        % Definir ventanas de búsqueda y look-ahead
        search_start = max(1, i - search_window_size);
        search_buffer = sourcestr(search_start:i-1);
        
        lookahead_end = min(input_length, i + lookahead_window_size - 1);
        lookahead_buffer = sourcestr(i:lookahead_end);
        
        % Encontrar la coincidencia más larga
        [offset, match_length] = find_longest_match_improved(search_buffer, lookahead_buffer);
        
        % Solo codificar como tripleta si hay ganancia real
        if match_length >= 2 % Solo comprimir si la coincidencia es de al menos 2 caracteres
            % Obtener siguiente carácter después de la coincidencia
            next_char_pos = i + match_length;
            if next_char_pos <= input_length
                next_char = sourcestr(next_char_pos);
                encoded_triplets = [encoded_triplets; offset, match_length, double(next_char)];
                i = i + match_length + 1;
            else
                encoded_triplets = [encoded_triplets; offset, match_length, 0];
                break;
            end
        else
            % No hay coincidencia útil, codificar como carácter literal
            encoded_triplets = [encoded_triplets; 0, 0, double(sourcestr(i))];
            i = i + 1;
        end
    end
    
    % Codificación más eficiente usando bits en lugar de bytes completos
    compressed = encode_triplets_efficient(encoded_triplets, search_window_size, lookahead_window_size);
    
    original_size = length(input_string);
    compressed_size = numel(compressed);
    ratio = original_size / compressed_size;
    
    fprintf('Compresión completada.\n');
    fprintf('Tamaño original: %d bytes\n', original_size);
    fprintf('Tamaño comprimido: %d bytes\n', compressed_size);
    fprintf('Ratio de compresión: %.2f:1\n', ratio);
end

function [offset, max_length] = find_longest_match_improved(search_buffer, lookahead_buffer)
% Versión mejorada para encontrar coincidencias más largas
    offset = 0;
    max_length = 0;
    
    search_len = length(search_buffer);
    lookahead_len = length(lookahead_buffer);
    
    if search_len == 0 || lookahead_len == 0
        return;
    end
    
    % Buscar desde el final hacia atrás para encontrar la coincidencia más cercana
    for start_pos = search_len:-1:1
        current_length = 0;
        
        % Verificar cuántos caracteres coinciden
        while (current_length < lookahead_len) && ...
              (start_pos + current_length <= search_len) && ...
              (search_buffer(start_pos + current_length) == lookahead_buffer(current_length + 1))
            current_length = current_length + 1;
        end
        
        if current_length > max_length
            max_length = current_length;
            offset = search_len - start_pos + 1;
        end
    end
end

function compressed_data = encode_triplets_efficient(triplets, search_len, lookahead_len)
% Codificación eficiente usando el mínimo de bits necesarios
    % Calcular bits necesarios
    offset_bits = ceil(log2(search_len + 1));
    length_bits = ceil(log2(lookahead_len + 1));
    
    % Para simplificar, usamos una codificación semi-eficiente
    % En implementación real se usaría empaquetado de bits
    compressed_data = uint8([]);
    
    for i = 1:size(triplets, 1)
        offset = triplets(i, 1);
        match_len = triplets(i, 2);
        next_char = triplets(i, 3);
        
        if offset == 0 && match_len == 0
            % Carácter literal - codificar como [0, char]
            compressed_data = [compressed_data, uint8([0, next_char])];
        else
            % Tripleta normal - codificar como [1, offset, match_len, next_char]
            compressed_data = [compressed_data, uint8([1, offset, match_len, next_char])];
        end
    end
end