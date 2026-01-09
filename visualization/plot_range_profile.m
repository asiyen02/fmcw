function plot_range_profile(range_profile, params, chirp_idx)
% PLOT_RANGE_PROFILE - Plot range FFT result for a single chirp
%
% Input:
%   range_profile - Range FFT results (N_samples x N_chirps)
%   params        - Radar parameters structure
%   chirp_idx     - Chirp index to plot (default: 1)

    if nargin < 3
        chirp_idx = 1;
    end
    
    % Extract range profile for specified chirp
    range_fft = range_profile(:, chirp_idx);
    
    % Convert to power (dB)
    range_power_db = 10 * log10(abs(range_fft).^2 + eps);
    
    % Calculate range axis
    range_axis = arrayfun(@(idx) range_from_fft(idx, params), 1:params.N_samples);
    
    % Plot
    figure('Name', 'Range Profile', 'Position', [100, 100, 800, 400]);
    plot(range_axis, range_power_db, 'b-', 'LineWidth', 1.5);
    grid on;
    xlabel('Range (m)', 'FontSize', 12);
    ylabel('Power (dB)', 'FontSize', 12);
    title(sprintf('Range Profile - Chirp %d', chirp_idx), 'FontSize', 14);
    xlim([0, params.R_max]);
    
end

