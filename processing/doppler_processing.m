function rdm = doppler_processing(range_profile, params)
% DOPPLER_PROCESSING - Extract velocity information using 2D FFT
%
% Performs FFT across chirps (slow-time) for each range bin
% to generate Range-Doppler Map (RDM)
%
% Input:
%   range_profile - Range FFT results (N_samples x N_chirps)
%   params        - Radar parameters structure
%
% Output:
%   rdm - Range-Doppler Map (N_samples x N_chirps)

    % Initialize RDM
    rdm = zeros(params.N_samples, params.N_chirps);
    
    % Process each range bin
    for range_idx = 1:params.N_samples
        % Extract slow-time signal for this range bin
        slow_time_signal = range_profile(range_idx, :).';
        
        % Apply window function along Doppler dimension
        windowed = apply_window(slow_time_signal, 'hann', 1);
        
        % Perform FFT across chirps
        doppler_fft = fft(windowed, params.N_chirps);
        
        % Store result
        rdm(range_idx, :) = doppler_fft.';
    end
    
    % Convert to power (magnitude squared)
    rdm = abs(rdm).^2;
    
end

