function rdm = doppler_processing(range_profile, params)
% DOPPLER_PROCESSING - Extract velocity information using 2D FFT
%
% Performs FFT across chirps (slow-time) for each range bin
% to generate Range-Doppler Map (RDM)
%
% Input:
%   range_profile - Range FFT results (N_range_bins x N_chirps) - positive frequencies only
%   params        - Radar parameters structure
%
% Output:
%   rdm - Range-Doppler Map (N_range_bins x N_chirps)

    % Get actual size of range_profile (now NFFT/2 x N_chirps)
    [N_range_bins, N_chirps] = size(range_profile);
    
    % Initialize RDM
    rdm = zeros(N_range_bins, N_chirps);
    
    % Process each range bin
    for range_idx = 1:N_range_bins
        % Extract slow-time signal for this range bin
        slow_time_signal = range_profile(range_idx, :).';
        
        % Apply window function along Doppler dimension
        windowed = apply_window(slow_time_signal, 'hann', 1);
        
        % Perform FFT across chirps
        doppler_fft = fft(windowed, N_chirps);
        
        % Store result
        rdm(range_idx, :) = doppler_fft.';
    end
    
    % Convert to power (magnitude squared)
    rdm = abs(rdm).^2;
    
end

