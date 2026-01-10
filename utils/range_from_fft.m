function range = range_from_fft(bin_idx, params)
% RANGE_FROM_FFT - Convert FFT bin index to range
%
% Input:
%   bin_idx - FFT bin index (1-based, for positive frequencies only)
%   params  - Radar parameters structure
%
% Output:
%   range   - Range in meters

    % Use NFFT if available, otherwise fall back to N_samples
    if isfield(params, 'NFFT')
        N_fft = params.NFFT;
    else
        N_fft = params.N_samples;
    end
    
    % Convert to 0-based index
    bin = bin_idx - 1;
    
    % Beat frequency: fb = bin * fs / NFFT (for zero-padded FFT)
    fb = bin * params.fs / N_fft;
    
    % Range: R = (c * fb) / (2 * slope)
    % where slope = B / Tchirp
    range = (params.c * fb) / (2 * params.slope);
    
end

