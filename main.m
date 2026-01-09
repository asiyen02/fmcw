
clear; close all; clc;

fprintf('=== FMCW Radar Simulation ===\n\n');

%% 1. Set Parameters
fprintf('Loading parameters...\n');
radar_params = radar_params();
targets = target_params();

% CFAR parameters
cfar_params = struct();
cfar_params.train_range = 10;
cfar_params.train_doppler = 10;
cfar_params.guard_range = 4;
cfar_params.guard_doppler = 4;
cfar_params.Pfa = 1e-5;

% SNR setting
SNR_dB = radar_params.SNR_dB;

fprintf('Radar Parameters:\n');
fprintf('  Carrier Frequency: %.1f GHz\n', radar_params.fc/1e9);
fprintf('  Bandwidth: %.1f MHz\n', radar_params.B/1e6);
fprintf('  Chirp Duration: %.2f μs\n', radar_params.Tchirp*1e6);
fprintf('  Range Resolution: %.2f m\n', radar_params.delta_R);
fprintf('  Velocity Resolution: %.3f m/s\n', radar_params.delta_v);
fprintf('  SNR: %.1f dB\n\n', SNR_dB);

fprintf('Target Scenario:\n');
for i = 1:length(targets)
    fprintf('  Target %d: Range = %.1f m, Velocity = %.1f m/s\n', ...
            i, targets(i).range, targets(i).velocity);
end
fprintf('\n');

%% 2. Generate Signals
fprintf('Generating FMCW signals...\n');
tx_signal = generate_fmcw_signal(radar_params);
rx_signal = generate_received_signal(tx_signal, targets, radar_params);
rx_noisy = add_noise(rx_signal, SNR_dB, radar_params);
fprintf('Signal generation complete.\n\n');

%% 3. Range Processing
fprintf('Performing range processing (1D FFT)...\n');
range_profile = range_processing(rx_noisy, tx_signal, radar_params);
fprintf('Range processing complete.\n\n');

%% 4. Doppler Processing
fprintf('Performing Doppler processing (2D FFT)...\n');
rdm = doppler_processing(range_profile, radar_params);
fprintf('Doppler processing complete.\n\n');

%% 5. CFAR Detection
fprintf('Running CFAR detection...\n');
detections = cfar_2d(rdm, cfar_params, radar_params);
fprintf('CFAR detection complete.\n\n');

%% 6. Extract and Display Detections
target_list = extract_detections(detections, radar_params);

%% 7. Visualizations
fprintf('Generating visualizations...\n');

% Plot range profile for first chirp
plot_range_profile(range_profile, radar_params, 1);

% Plot Range-Doppler Map
plot_range_doppler_map(rdm, radar_params);

% Plot detections overlay
plot_detections(rdm, detections, radar_params);

fprintf('Visualization complete.\n\n');

%% 8. Validation
fprintf('=== VALIDATION ===\n');
if ~isempty(detections.range)
    fprintf('Comparing detected vs. true targets:\n\n');
    fprintf('True Targets:\n');
    for i = 1:length(targets)
        fprintf('  Target %d: Range = %.1f m, Velocity = %.1f m/s\n', ...
                i, targets(i).range, targets(i).velocity);
    end
    
    fprintf('\nDetected Targets:\n');
    for i = 1:length(detections.range)
        fprintf('  Detection %d: Range = %.1f m, Velocity = %.1f m/s\n', ...
                i, detections.range(i), detections.velocity(i));
    end
    
    % Calculate errors
    fprintf('\nDetection Accuracy:\n');
    if length(detections.range) >= length(targets)
        for i = 1:length(targets)
            % Find closest detection to true target
            range_errors = abs(detections.range - targets(i).range);
            vel_errors = abs(detections.velocity - targets(i).velocity);
            combined_errors = range_errors + 10*vel_errors;  % Weight velocity more
            
            [~, best_match] = min(combined_errors);
            range_err = detections.range(best_match) - targets(i).range;
            vel_err = detections.velocity(best_match) - targets(i).velocity;
            
            fprintf('  Target %d: Range error = %.2f m (%.1f%%), Velocity error = %.2f m/s\n', ...
                    i, range_err, 100*abs(range_err)/targets(i).range, vel_err);
        end
    end
else
    fprintf('No targets detected!\n');
end

fprintf('\n=== Simulation Complete ===\n');

