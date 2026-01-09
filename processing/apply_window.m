function windowed_signal = apply_window(signal, window_type, dim)
% APPLY_WINDOW - Apply window function to reduce sidelobes
%
% Input:
%   signal      - Input signal (1D or 2D)
%   window_type - 'hann', 'hamming', or 'none'
%   dim         - Dimension along which to apply window (1 or 2)
%
% Output:
%   windowed_signal - Windowed signal

    if nargin < 3
        dim = 1;  % Default: apply along first dimension
    end
    
    if strcmpi(window_type, 'none')
        windowed_signal = signal;
        return;
    end
    
    % Get signal size
    signal_size = size(signal);
    
    % Generate window function
    if strcmpi(window_type, 'hann')
        if dim == 1
            win = hann(signal_size(1));
        else
            win = hann(signal_size(2));
        end
    elseif strcmpi(window_type, 'hamming')
        if dim == 1
            win = hamming(signal_size(1));
        else
            win = hamming(signal_size(2));
        end
    else
        error('Unknown window type. Use ''hann'', ''hamming'', or ''none''');
    end
    
    % Apply window along specified dimension
    if dim == 1
        windowed_signal = signal .* win(:);
    else
        windowed_signal = signal .* win(:).';
    end
    
end

