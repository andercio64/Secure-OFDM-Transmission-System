function decompressed = LZ77_decomp(compressed_data, search_window_size, lookahead_window_size)
% LZ77_DECOMP Descompresión LZ77 para formato mejorado

    fprintf('LZ77 Descompresión mejorada iniciada...\n');
    
    decompressed_str = '';
    i = 1;
    
    while i <= length(compressed_data)
        flag = compressed_data(i);
        
        if flag == 0
            % Carácter literal
            if i + 1 <= length(compressed_data)
                decompressed_str = [decompressed_str, char(compressed_data(i + 1))];
                i = i + 2;
            else
                break;
            end
        else
            % Tripleta comprimida
            if i + 3 <= length(compressed_data)
                offset = compressed_data(i + 1);
                match_len = compressed_data(i + 2);
                next_char = compressed_data(i + 3);
                
                % Copiar desde el buffer de descompresión
                start_pos = length(decompressed_str) - offset + 1;
                
                if start_pos >= 1 && start_pos + match_len - 1 <= length(decompressed_str)
                    for j = 1:match_len
                        decompressed_str = [decompressed_str, decompressed_str(start_pos + j - 1)];
                    end
                end
                
                % Añadir siguiente carácter
                if next_char ~= 0
                    decompressed_str = [decompressed_str, char(next_char)];
                end
                
                i = i + 4;
            else
                break;
            end
        end
    end
    
    % Remover marcador de fin
    if decompressed_str(end) == '$'
        decompressed_str = decompressed_str(1:end-1);
    end
    
    decompressed = decompressed_str;
    fprintf('Descompresión completada. Tamaño: %d caracteres\n', length(decompressed));
end