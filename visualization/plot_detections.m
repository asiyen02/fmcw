function plot_detections(rdm, detections, params)
% PLOT_DETECTIONS - Overlay detections on Range-Doppler Map
%
% Input:
%   rdm        - Range-Doppler Map (N_samples x N_chirps)
%   detections - Detection structure from cfar_2d()
%   params     - Radar parameters structure

    % Plot RDM first
    plot_range_doppler_map(rdm, params);
    hold on;
    
    % Overlay detections
    if ~isempty(detections.range)
        % Convert detection indices to physical coordinates
        detection_ranges = detections.range;
        detection_velocities = detections.velocity;
        
        % Plot detection markers
        scatter(detection_velocities, detection_ranges, 200, 'w', 'x', ...
                'LineWidth', 3, 'MarkerEdgeColor', 'white');
        scatter(detection_velocities, detection_ranges, 200, 'k', '+', ...
                'LineWidth', 2, 'MarkerEdgeColor', 'black');
        
        % Add text labels
        for i = 1:length(detection_ranges)
            text(detection_velocities(i) + 2, detection_ranges(i) + 5, ...
                 sprintf('T%d', i), 'Color', 'white', 'FontSize', 12, ...
                 'FontWeight', 'bold', 'BackgroundColor', 'black');
        end
        
        title('Range-Doppler Map with CFAR Detections', 'FontSize', 14);
    else
        title('Range-Doppler Map (No Detections)', 'FontSize', 14);
    end
    
    hold off;
    
end

