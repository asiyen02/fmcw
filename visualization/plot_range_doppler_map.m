function plot_range_doppler_map(rdm, params)
% PLOT_RANGE_DOPPLER_MAP - Plot Range-Doppler Map as 2D heatmap
%
% Input:
%   rdm    - Range-Doppler Map (N_samples x N_chirps)
%   params - Radar parameters structure

    % Convert to dB
    rdm_db = 10 * log10(rdm + eps);
    
    % Calculate axes
    range_axis = arrayfun(@(idx) range_from_fft(idx, params), 1:params.N_samples);
    velocity_axis = arrayfun(@(idx) velocity_from_fft(idx, params), 1:params.N_chirps);
    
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

