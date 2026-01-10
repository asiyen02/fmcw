function plot_range_profile(range_profile, params, chirp_idx)
% PLOT_RANGE_PROFILE - Plot range FFT result for a single chirp
%
% Input:
%   range_profile - Range FFT results (NFFT/2 x N_chirps) - complex values (positive frequencies only)
%   params        - Radar parameters structure
%   chirp_idx     - Chirp index to plot (default: 1)

    if nargin < 3
        chirp_idx = 1;
    end
    
    % Extract range profile for specified chirp
    range_fft = range_profile(:, chirp_idx);
    
    % Get number of FFT points (should be NFFT/2 for positive frequencies)
    N_fft_half = length(range_fft);
    
    % Use NFFT if available, otherwise estimate from size
    if isfield(params, 'NFFT')
        N_fft = params.NFFT;
    else
        N_fft = N_fft_half * 2;
    end
    
    % Convert to magnitude (absolute value)
    range_magnitude = abs(range_fft);
    
    % Normalize to peak for better visualization (peak at 0 dB)
    % This makes targets clearly visible relative to noise floor
    max_magnitude = max(range_magnitude);
    if max_magnitude > 0
        range_magnitude_norm = range_magnitude / max_magnitude;
    else
        range_magnitude_norm = range_magnitude;
    end
    
    % Convert normalized magnitude to dB
    % Use 20*log10 for magnitude as specified in requirements
    range_dB = 20 * log10(range_magnitude_norm + eps);
    
    % Calculate range axis using correct formula
    % Frequency axis (positive frequencies only)
    freq_axis = (0:N_fft_half-1) * (params.fs / N_fft);
    
    % Convert frequency to range: R = (c * fb) / (2 * slope)
    slope = params.B / params.Tchirp;
    range_axis = (params.c * freq_axis) / (2 * slope);
    
    % Limit range axis to reasonable values (0 to max unambiguous range)
    max_range_display = min(params.R_max, max(range_axis));
    valid_idx = range_axis >= 0 & range_axis <= max_range_display;
    
    % Plot
    figure('Name', 'Range Profile', 'Position', [100, 100, 1000, 600]);
    plot(range_axis(valid_idx), range_dB(valid_idx), 'b-', 'LineWidth', 1.5);
    grid on;
    xlabel('Range (m)', 'FontSize', 12, 'FontWeight', 'bold');
    ylabel('Magnitude (dB)', 'FontSize', 12, 'FontWeight', 'bold');
    title(sprintf('Range Profile - Chirp %d', chirp_idx), 'FontSize', 14, 'FontWeight', 'bold');
    xlim([0, max_range_display]);
    
    % Set reasonable y-axis limits based on data
    valid_dB = range_dB(valid_idx);
    if ~isempty(valid_dB)
        y_min = min(valid_dB) - 5;
        y_max = max(valid_dB) + 5;
        ylim([max(y_min, -80), y_max]);
    end
    
end

