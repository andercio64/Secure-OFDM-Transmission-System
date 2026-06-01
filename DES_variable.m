function [varargout] = DES_variable(input, mode, key)

    % 1. Convertir mensaje a bits
    if ischar(input)
        input_bits = [];
        for i = 1:length(input)
            input_bits = [input_bits, de2bi(double(input(i)), 8, 'left-msb')];
        end
        input_type = 'string';
    elseif isa(input, 'uint8')  
        input_bits = [];
        for i = 1:length(input)
            input_bits = [input_bits, de2bi(input(i), 8, 'left-msb')];
        end
        input_type = 'uint8';
    else
        input_bits = input;
        input_type = 'binary';
    end
    
    fprintf('   Input: %d bits\n', length(input_bits));
    
    % 2. Manejar clave
    if nargin < 3 || isempty(key)
        key_bin = round(rand(1,64));
        varargout{2} = key_bin;
    else
        if ischar(key)
            key_bin = hex_str_to_bin(key);
        else
            key_bin = key;
        end
    end
    
    % 3. PADDING REVERSIBLE para cifrado
    if strcmp(mode, 'ENC')
        original_length = length(input_bits);
        pad_bits = mod(-original_length, 64);
        
        if pad_bits > 0
            % Añadir 1 seguido de ceros, y al final la longitud original
            padding = [1, zeros(1, pad_bits-1)]; % 1 seguido de ceros
            input_bits = [input_bits, padding];
        end
        
        fprintf('   Con padding: %d bits\n', length(input_bits));
    end
    
    % 4. DIVIDIR EN BLOQUES DE 64 BITS Y APLICAR DES
    num_blocks = length(input_bits) / 64;
    output_bits = [];
    
    fprintf('   Procesando %d bloques...\n', num_blocks);
    
    for i = 1:num_blocks
        block_start = (i-1)*64 + 1;
        block_end = i*64;
        block = input_bits(block_start:block_end);
        
        processed_block = DES(block, mode, key_bin);
        output_bits = [output_bits, processed_block];
    end
    
    % 5. QUITAR PADDING en descifrado
    if strcmp(mode, 'DEC')
        fprintf('   Output con padding: %d bits\n', length(output_bits));
        
        % Buscar el primer 1 desde el final - eso marca el inicio del padding
        last_one_pos = find(output_bits == 1, 1, 'last');
        
        if ~isempty(last_one_pos)
            % Quitar todo desde el último 1 en adelante
            output_bits = output_bits(1:last_one_pos-1);
        end
        
        fprintf('   Output sin padding: %d bits\n', length(output_bits));
        
        % Convertir bits a bytes
        output_bytes = [];
        num_bytes = length(output_bits) / 8;
        for i = 1:num_bytes
            idx = (i-1)*8 + 1;
            byte_val = bi2de(output_bits(idx:idx+7), 'left-msb');
            output_bytes(i) = byte_val;
        end
        
        % Convertir al tipo original
        if strcmp(input_type, 'string')
            varargout{1} = char(output_bytes);
        else
            varargout{1} = output_bytes;
        end
    else
        varargout{1} = output_bits;
    end
end

function bin_array = hex_str_to_bin(hex_str)
    bin_str = '';
    for i = 1:length(hex_str)
        hex_char = hex_str(i);
        dec_val = hex2dec(hex_char);
        bin_str = [bin_str, dec2bin(dec_val, 4)];
    end
    bin_array = bin_str - '0';
end