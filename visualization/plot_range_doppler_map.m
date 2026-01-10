function plot_range_doppler_map(rdm, params)
% PLOT_RANGE_DOPPLER_MAP - Plot Range-Doppler Map as 2D heatmap
%
% Input:
%   rdm    - Range-Doppler Map (N_range_bins x N_chirps) - now NFFT/2 x N_chirps
%   params - Radar parameters structure

    % Convert to dB
    rdm_db = 10 * log10(rdm + eps);
    
    % Get actual size of RDM
    [N_range_bins, N_chirps] = size(rdm);
    
    % Calculate range axis using correct method (same as in plot_range_profile)
    if isfield(params, 'NFFT')
        N_fft = params.NFFT;
    else
        N_fft = N_range_bins * 2;  % Estimate if not available
    end
    
    freq_axis = (0:N_range_bins-1) * (params.fs / N_fft);
    slope = params.B / params.Tchirp;
    range_axis = (params.c * freq_axis) / (2 * slope);
    
    % Calculate velocity axis
    velocity_axis = arrayfun(@(idx) velocity_from_fft(idx, params), 1:N_chirps);
    
    % Plot heatmap
    figure('Name', 'Range-Doppler Map', 'Position', [100, 100, 900, 600]);
    imagesc(velocity_axis, range_axis, rdm_db);
    colorbar;
    colormap('jet');
    xlabel('Velocity (m/s)', 'FontSize', 12);
    ylabel('Range (m)', 'FontSize', 12);
    title('Range-Doppler Map', 'FontSize', 14);
    axis xy;  % Flip y-axis so range increases upward
    set(gca, 'FontSize', 11);
    
end

