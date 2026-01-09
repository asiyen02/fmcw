function detections = cfar_2d(rdm, cfar_params, radar_params)
% CFAR_2D - 2D Cell Averaging CFAR (CA-CFAR) detection
%
% Implements 2D CA-CFAR for target detection in Range-Doppler Map
%
% Input:
%   rdm         - Range-Doppler Map (N_samples x N_chirps)
%   cfar_params - Structure with CFAR parameters:
%       .train_range    - Number of training cells in range dimension
%       .train_doppler  - Number of training cells in Doppler dimension
%       .guard_range    - Number of guard cells in range dimension
%       .guard_doppler  - Number of guard cells in Doppler dimension
%       .Pfa            - Probability of false alarm
%   radar_params - Radar parameters structure (for conversions)
%
% Output:
%   detections - Structure with detection results:
%       .mask      - Binary detection mask (N_samples x N_chirps)
%       .range_idx - Range bin indices of detections
%       .dopp_idx  - Doppler bin indices of detections
%       .range     - Range values of detections (m)
%       .velocity  - Velocity values of detections (m/s)
%       .SNR       - Signal-to-noise ratio of detections (dB)

    % Extract CFAR parameters
    train_r = cfar_params.train_range;
    train_d = cfar_params.train_doppler;
    guard_r = cfar_params.guard_range;
    guard_d = cfar_params.guard_doppler;
    Pfa = cfar_params.Pfa;
    
    % Calculate threshold factor
    N_train_total = (2*train_r + 2*guard_r + 1) * (2*train_d + 2*guard_d + 1) - ...
                     (2*guard_r + 1) * (2*guard_d + 1);
    threshold_factor = calculate_threshold(Pfa, N_train_total);
    
    % Initialize detection mask
    [N_range, N_doppler] = size(rdm);
    detection_mask = false(N_range, N_doppler);
    
    % Process each cell (excluding edges)
    for range_idx = (train_r + guard_r + 1):(N_range - train_r - guard_r)
        for dopp_idx = (train_d + guard_d + 1):(N_doppler - train_d - guard_d)
            
            % Define training cell region
            train_range_start = range_idx - train_r - guard_r;
            train_range_end = range_idx + train_r + guard_r;
            train_dopp_start = dopp_idx - train_d - guard_d;
            train_dopp_end = dopp_idx + train_d + guard_d;
            
            % Extract training cells (exclude guard cells and CUT)
            train_cells = [];
            for r = train_range_start:train_range_end
                for d = train_dopp_start:train_dopp_end
                    % Skip guard cells and CUT
                    if abs(r - range_idx) > guard_r || abs(d - dopp_idx) > guard_d
                        train_cells = [train_cells; rdm(r, d)];
                    end
                end
            end
            
            % Calculate noise level (average of training cells)
            noise_level = mean(train_cells);
            
            % Calculate threshold
            threshold = threshold_factor * noise_level;
            
            % Compare CUT to threshold
            if rdm(range_idx, dopp_idx) > threshold
                detection_mask(range_idx, dopp_idx) = true;
            end
        end
    end
    
    % Extract detection indices
    [range_indices, dopp_indices] = find(detection_mask);
    
    % Store results
    detections.mask = detection_mask;
    detections.range_idx = range_indices;
    detections.dopp_idx = dopp_indices;
    
    % Convert indices to physical quantities (if detections exist)
    if ~isempty(range_indices)
        detections.range = arrayfun(@(idx) range_from_fft(idx, radar_params), range_indices);
        detections.velocity = arrayfun(@(idx) velocity_from_fft(idx, radar_params), dopp_indices);
        
        % Calculate SNR for each detection
        detections.SNR = zeros(size(range_indices));
        for i = 1:length(range_indices)
            % Get detection power
            det_power = rdm(range_indices(i), dopp_indices(i));
            
            % Estimate noise from surrounding cells
            r_idx = range_indices(i);
            d_idx = dopp_indices(i);
            r_start = max(1, r_idx - train_r - guard_r);
            r_end = min(N_range, r_idx + train_r + guard_r);
            d_start = max(1, d_idx - train_d - guard_d);
            d_end = min(N_doppler, d_idx + train_d + guard_d);
            
            noise_region = rdm(r_start:r_end, d_start:d_end);
            noise_region(abs((r_start:r_end)' - r_idx) <= guard_r & ...
                        abs((d_start:d_end) - d_idx) <= guard_d) = NaN;
            noise_power = nanmean(noise_region(:));
            
            detections.SNR(i) = 10 * log10(det_power / noise_power);
        end
    else
        detections.range = [];
        detections.velocity = [];
        detections.SNR = [];
    end
    
end

