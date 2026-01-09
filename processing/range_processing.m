function range_profile = range_processing(rx_signal, tx_signal, params)
% RANGE_PROCESSING - Extract range information using 1D FFT
%
% Mixes transmitted and received signals to get beat frequency,
% then performs FFT to extract range information
%
% Input:
%   rx_signal - Received signal (N_samples x N_chirps)
%   tx_signal - Transmitted signal (N_samples x 1)
%   params    - Radar parameters structure
%
% Output:
%   range_profile - Range FFT results (N_samples x N_chirps)

    % Initialize range profile
    range_profile = zeros(params.N_samples, params.N_chirps);
    
    % Process each chirp
    for chirp_idx = 1:params.N_chirps
        % Mix transmitted and received signals (beat frequency)
        mixed_signal = rx_signal(:, chirp_idx) .* conj(tx_signal);
        
        % Apply window function to reduce sidelobes
        windowed = apply_window(mixed_signal, 'hann', 1);
        
        % Perform FFT
        range_fft = fft(windowed, params.N_samples);
        
        % Store result
        range_profile(:, chirp_idx) = range_fft;
    end
    
end

