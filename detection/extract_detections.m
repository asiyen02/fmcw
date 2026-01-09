function target_list = extract_detections(detections, params)
% EXTRACT_DETECTIONS - Extract and format target detection list
%
% Input:
%   detections - Detection structure from cfar_2d()
%   params     - Radar parameters structure
%
% Output:
%   target_list - Formatted table or structure with target information

    if isempty(detections.range)
        fprintf('No targets detected.\n');
        target_list = [];
        return;
    end
    
    % Create target list
    N_targets = length(detections.range);
    
    fprintf('\n=== DETECTION RESULTS ===\n');
    fprintf('Number of targets detected: %d\n\n', N_targets);
    fprintf('Target # | Range (m) | Velocity (m/s) | SNR (dB)\n');
    fprintf('---------|-----------|----------------|----------\n');
    
    for i = 1:N_targets
        fprintf('   %2d    |  %6.2f   |     %6.2f      |  %5.2f\n', ...
                i, detections.range(i), detections.velocity(i), detections.SNR(i));
    end
    fprintf('\n');
    
    % Store as structure
    target_list = struct('range', detections.range, ...
                        'velocity', detections.velocity, ...
                        'SNR', detections.SNR);
    
end

