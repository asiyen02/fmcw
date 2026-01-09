function velocity = velocity_from_fft(bin_idx, params)
% VELOCITY_FROM_FFT - Convert FFT bin index to velocity
%
% Input:
%   bin_idx - FFT bin index (1-based)
%   params  - Radar parameters structure
%
% Output:
%   velocity - Velocity in m/s

    % Convert to 0-based index
    bin = bin_idx - 1;
    
    % Handle negative frequencies (wrap around)
    if bin > params.N_chirps / 2
        bin = bin - params.N_chirps;
    end
    
    % Doppler frequency: fd = bin / (N_chirps * Tchirp)
    fd = bin / (params.N_chirps * params.Tchirp);
    
    % Velocity: v = (lambda * fd) / 2
    velocity = (params.lambda * fd) / 2;
    
end

