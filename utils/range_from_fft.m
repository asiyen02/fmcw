function range = range_from_fft(bin_idx, params)
% RANGE_FROM_FFT - Convert FFT bin index to range
%
% Input:
%   bin_idx - FFT bin index (1-based)
%   params  - Radar parameters structure
%
% Output:
%   range   - Range in meters

    % Convert to 0-based index
    bin = bin_idx - 1;
    
    % Beat frequency: fb = bin * fs / N_samples
    fb = bin * params.fs / params.N_samples;
    
    % Range: R = (c * fb) / (2 * slope)
    range = (params.c * fb) / (2 * params.slope);
    
    % Handle negative frequencies (wrap around)
    if range > params.R_max / 2
        range = range - params.R_max;
    end
    
end

