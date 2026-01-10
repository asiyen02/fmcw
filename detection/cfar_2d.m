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
    
    % Check for manual threshold override (for testing)
    use_manual_threshold = false;
    if isfield(cfar_params, 'manual_threshold_dB')
        use_manual_threshold = true;
        manual_threshold_linear = 10^(cfar_params.manual_threshold_dB / 10);  % Convert dB to linear power
        fprintf('Using manual CFAR threshold: %.1f dB (linear: %.2e)\n', ...
                cfar_params.manual_threshold_dB, manual_threshold_linear);
    end
    
    % Calculate threshold factor (if not using manual threshold)
    if ~use_manual_threshold
        N_train_total = (2*train_r + 2*guard_r + 1) * (2*train_d + 2*guard_d + 1) - ...
                         (2*guard_r + 1) * (2*guard_d + 1);
        threshold_factor = calculate_threshold(Pfa, N_train_total);
    end
    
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
            if ~isempty(train_cells)
                noise_level = mean(train_cells);
            else
                noise_level = 0;  % Edge case: no training cells
            end
            
            % Calculate threshold
            if use_manual_threshold
                threshold = manual_threshold_linear;
            else
                threshold = threshold_factor * noise_level;
            end
            
            % Compare CUT to threshold (RDM is in linear power scale)
            if rdm(range_idx, dopp_idx) > threshold
                detection_mask(range_idx, dopp_idx) = true;
            end
        end
    end
    
    % Extract detection indices
    [range_indices, dopp_indices] = find(detection_mask);
    num_detections = length(range_indices);
    
    % Calculate average threshold for diagnostics (sample a few cells)
    if ~use_manual_threshold
        % Sample a few cells to estimate typical threshold level
        sample_cells = [];
        sample_count = 0;
        for r_sample = (train_r + guard_r + 1):10:(N_range - train_r - guard_r)
            for d_sample = (train_d + guard_d + 1):10:(N_doppler - train_d - guard_d)
                if sample_count < 10  % Sample 10 cells
                    r_start = r_sample - train_r - guard_r;
                    r_end = r_sample + train_r + guard_r;
                    d_start = d_sample - train_d - guard_d;
                    d_end = d_sample + train_d + guard_d;
                    
                    sample_train = [];
                    for r = r_start:r_end
                        for d = d_start:d_end
                            if abs(r - r_sample) > guard_r || abs(d - d_sample) > guard_d
                                sample_train = [sample_train; rdm(r, d)];
                            end
                        end
                    end
                    if ~isempty(sample_train)
                        sample_noise = mean(sample_train);
                        sample_threshold = threshold_factor * sample_noise;
                        sample_cells = [sample_cells; sample_threshold];
                        sample_count = sample_count + 1;
                    end
                end
            end
        end
        avg_threshold = mean(sample_cells);
    else
        avg_threshold = manual_threshold_linear;
    end
    
    % Print CFAR detection results
    fprintf('\n=== CFAR Detection Results ===\n');
    fprintf('Number of detections: %d\n', num_detections);
    if ~use_manual_threshold
        fprintf('CFAR threshold (average): %.2e (linear), %.1f dB\n', ...
                avg_threshold, 10*log10(avg_threshold + eps));
        fprintf('Pfa: %.2e, Threshold factor: %.2f\n', Pfa, threshold_factor);
    else
        fprintf('Using manual threshold: %.1f dB\n', cfar_params.manual_threshold_dB);
    end
    fprintf('RDM power range: min=%.2e, max=%.2e (linear)\n', ...
            min(rdm(:)), max(rdm(:)));
    fprintf('RDM power range: min=%.1f, max=%.1f (dB)\n', ...
            10*log10(min(rdm(:)) + eps), 10*log10(max(rdm(:)) + eps));
    
    % Store results
    detections.mask = detection_mask;
    detections.range_idx = range_indices;
    detections.dopp_idx = dopp_indices;
    detections.num_detections = num_detections;
    
    % Convert indices to physical quantities (if detections exist)
    if ~isempty(range_indices)
        detections.range = arrayfun(@(idx) range_from_fft(idx, radar_params), range_indices);
        detections.velocity = arrayfun(@(idx) velocity_from_fft(idx, radar_params), dopp_indices);
        
        % Get detection powers (in linear and dB)
        det_power_linear = rdm(sub2ind(size(rdm), range_indices, dopp_indices));
        det_power_dB = 10 * log10(det_power_linear + eps);
        
        % Calculate SNR for each detection
        detections.SNR = zeros(size(range_indices));
        detections.power_dB = det_power_dB;
        
        for i = 1:length(range_indices)
            % Get detection power
            det_power = det_power_linear(i);
            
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
            
            if noise_power > 0
                detections.SNR(i) = 10 * log10(det_power / noise_power);
            else
                detections.SNR(i) = Inf;  % Edge case: no noise detected
            end
        end
        
        % Display top detections
        fprintf('\nTop detections:\n');
        fprintf('Rank | Range (m) | Velocity (m/s) | Power (dB) | SNR (dB)\n');
        fprintf('-----|-----------|----------------|------------|----------\n');
        
        % Sort by power (strongest first)
        [~, sort_idx] = sort(det_power_dB, 'descend');
        num_to_display = min(5, num_detections);
        
        for i = 1:num_to_display
            idx = sort_idx(i);
            fprintf('  %d  |   %6.1f   |      %6.1f      |   %6.1f    |  %6.1f\n', ...
                    i, detections.range(idx), detections.velocity(idx), ...
                    detections.power_dB(idx), detections.SNR(idx));
        end
        fprintf('\n');
    else
        detections.range = [];
        detections.velocity = [];
        detections.SNR = [];
        detections.power_dB = [];
        fprintf('\n✗ No targets detected with current CFAR parameters.\n');
        fprintf('  Suggestion: Reduce Pfa (increase to 1e-2 or 1e-1) or decrease guard/training cells.\n');
        fprintf('  Or try manual threshold: cfar_params.manual_threshold_dB = -15;\n');
    end
    
end

