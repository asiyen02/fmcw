function [range_profile, params_out] = range_processing(beat_signal, params)
% RANGE_PROCESSING - Extract range information using 1D FFT on beat signal
%
% Takes the beat signal (already mixed TX and RX) and performs FFT
% to extract range information from beat frequencies
%
% Input:
%   beat_signal - Beat frequency signal (N_samples x N_chirps)
%                 Should already be the mixed signal: rx .* conj(tx)
%   params      - Radar parameters structure
%
% Output:
%   range_profile - Range FFT results (NFFT/2 x N_chirps) - complex values
%                   Contains only positive frequencies (first half of FFT)
%   params_out    - Updated params structure with NFFT field

    % Zero-padding FFT size (power of 2 for efficiency)
    NFFT = 2048;  % Increased for better frequency resolution
    
    % Number of samples per chirp
    N = params.N_samples;
    
    % Get number of chirps
    [~, N_chirps] = size(beat_signal);
    
    % Initialize range profile (only store positive frequencies)
    range_profile = zeros(NFFT/2, N_chirps);
    
    % Process each chirp
    for chirp_idx = 1:N_chirps
        % Extract beat signal for this chirp
        beat_chirp = beat_signal(:, chirp_idx);
        
        % Apply Hanning window to reduce sidelobes
        window = hanning(N);
        windowed = beat_chirp(:) .* window(:);
        
        % Perform zero-padded FFT (FFT automatically zero-pads if NFFT > N)
        range_fft_full = fft(windowed, NFFT);
        
        % Take only first half (positive frequencies)
        % FFT output: [DC, positive freqs, Nyquist, negative freqs]
        range_fft = range_fft_full(1:NFFT/2);
        
        % Store result (complex FFT output, positive frequencies only)
        range_profile(:, chirp_idx) = range_fft;
    end
    
    % Return updated params with NFFT for later use
    params_out = params;
    params_out.NFFT = NFFT;
    
    % Debug output: Range calibration check
    if chirp_idx == 1  % Only print once (for first chirp)
        fprintf('\n--- Range Calibration Check ---\n');
        fprintf('Sample rate (fs): %.2e Hz (%.1f MHz)\n', params.fs, params.fs/1e6);
        fprintf('Bandwidth (B): %.2e Hz (%.1f MHz)\n', params.B, params.B/1e6);
        fprintf('Chirp time (Tchirp): %.2e s (%.2f μs)\n', params.Tchirp, params.Tchirp*1e6);
        slope = params.B / params.Tchirp;
        fprintf('Slope: %.2e Hz/s\n', slope);
        
        % Calculate range axis for display
        freq_axis = (0:NFFT/2-1) * (params.fs / NFFT);
        range_axis = (params.c * freq_axis) / (2 * slope);
        fprintf('Max detectable range: %.1f m\n', max(range_axis));
        fprintf('Range resolution: %.2f m (theoretical: c/(2*B) = %.2f m)\n', ...
                params.c/(2*params.B), params.c/(2*params.B));
        fprintf('Frequency resolution: %.2f kHz\n', params.fs/NFFT/1e3);
        fprintf('Range bin size: %.2f m\n', params.c * (params.fs/NFFT) / (2 * slope));
        fprintf('---\n');
    end
    
end

