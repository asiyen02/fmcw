% MAIN - FMCW Radar Simulation Main Script
%
% This script runs a complete FMCW radar simulation including:
% - Signal generation
% - Range processing (1D FFT)
% - Doppler processing (2D FFT)
% - CFAR detection
% - Visualization

clear; close all; clc;

% Add all subdirectories to MATLAB path
script_dir = fileparts(mfilename('fullpath'));
if isempty(script_dir)
    script_dir = pwd;  % Fallback to current directory if needed
end

addpath(fullfile(script_dir, 'config'));
addpath(fullfile(script_dir, 'signal_generation'));
addpath(fullfile(script_dir, 'processing'));
addpath(fullfile(script_dir, 'detection'));
addpath(fullfile(script_dir, 'visualization'));
addpath(fullfile(script_dir, 'utils'));

fprintf('=== FMCW Radar Simulation ===\n\n');

%% 1. Set Parameters
fprintf('Loading parameters...\n');
radar_params = radar_params();
targets = target_params();

% CFAR parameters (relaxed for better detection)
cfar_params = struct();
cfar_params.train_range = 8;      % Reduced from 10 for more sensitivity
cfar_params.train_doppler = 8;    % Reduced from 10
cfar_params.guard_range = 2;      % Reduced from 4
cfar_params.guard_doppler = 2;    % Reduced from 4
cfar_params.Pfa = 1e-3;           % Increased from 1e-5 (more relaxed, allows more detections)

fprintf('CFAR Configuration:\n');
fprintf('  Pfa: %.2e\n', cfar_params.Pfa);
fprintf('  Guard cells: %d (range) x %d (doppler)\n', ...
        cfar_params.guard_range, cfar_params.guard_doppler);
fprintf('  Training cells: %d (range) x %d (doppler)\n', ...
        cfar_params.train_range, cfar_params.train_doppler);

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

% CRITICAL: Generate beat signal by mixing TX and RX
% This extracts the beat frequency that contains range information
fprintf('Generating beat signal (mixing TX and RX)...\n');
beat_signal = generate_beat_signal(tx_signal, rx_signal);

% Add noise to beat signal (this is what the ADC would sample)
beat_noisy = add_noise(beat_signal, SNR_dB, radar_params);
fprintf('Signal generation complete.\n\n');

%% Signal Level Diagnostics
fprintf('=== SIGNAL LEVEL CHECK ===\n');

% Check TX signal
tx_power = mean(abs(tx_signal(:)).^2);
tx_max = max(abs(tx_signal(:)));
fprintf('TX signal power: %.2e\n', tx_power);
fprintf('TX signal max amplitude: %.2e\n', tx_max);

% Check RX signal (before noise)
rx_power = mean(abs(rx_signal(:)).^2);
rx_max = max(abs(rx_signal(:)));
fprintf('RX signal power: %.2e\n', rx_power);
fprintf('RX signal max amplitude: %.2e\n', rx_max);

% Check beat signal (after mixing, before noise)
beat_power = mean(abs(beat_signal(:)).^2);
beat_max = max(abs(beat_signal(:)));
beat_mean = mean(abs(beat_signal(:)));
fprintf('Beat signal power (clean): %.2e\n', beat_power);
fprintf('Beat signal max amplitude: %.2e\n', beat_max);
fprintf('Beat signal mean amplitude: %.2e\n', beat_mean);

% Check SNR calculation
SNR_linear = 10^(SNR_dB / 10);
noise_power = beat_power / SNR_linear;
fprintf('Expected noise power: %.2e\n', noise_power);
fprintf('Expected SNR: %.1f dB\n', 10*log10(beat_power/noise_power));

% Check beat signal after noise
beat_noisy_power = mean(abs(beat_noisy(:)).^2);
beat_noisy_max = max(abs(beat_noisy(:)));
fprintf('Beat signal power (with noise): %.2e\n', beat_noisy_power);
fprintf('Beat signal max (with noise): %.2e\n', beat_noisy_max);

% Check if signal levels are reasonable
if beat_max > 10
    fprintf('WARNING: Beat signal amplitude too high (>10). Consider reducing target amplitude.\n');
elseif beat_max < 0.001
    fprintf('WARNING: Beat signal amplitude too low (<0.001). Consider increasing target amplitude.\n');
else
    fprintf('Signal levels are reasonable.\n');
end
fprintf('\n');

%% Optional: Visualize Beat Signal (Time Domain) - for debugging
% Set this flag to true to visualize beat signal before range processing
VISUALIZE_BEAT_SIGNAL = false;  % Set to true to enable beat signal visualization

if VISUALIZE_BEAT_SIGNAL
    fprintf('Generating beat signal visualization...\n');
    figure('Name', 'Beat Signal Time Domain Analysis', 'Position', [100, 100, 1200, 600]);
    
    % Plot first chirp in time domain
    subplot(2,1,1);
    t_chirp_us = params.t_chirp * 1e6;  % Convert to microseconds
    plot(t_chirp_us, real(beat_noisy(:,1)), 'b-', 'LineWidth', 1);
    grid on;
    xlabel('Time (μs)', 'FontSize', 11);
    ylabel('Amplitude', 'FontSize', 11);
    title('Beat Signal - First Chirp (Time Domain)', 'FontSize', 12, 'FontWeight', 'bold');
    xlim([0 max(t_chirp_us)]);
    
    % Plot spectrum (FFT magnitude) of beat signal
    subplot(2,1,2);
    beat_chirp = beat_noisy(:,1);
    windowed_beat = beat_chirp .* hanning(params.N_samples);
    beat_fft = fft(windowed_beat, 2048);
    beat_fft_half = beat_fft(1:1024);
    freq_mhz = (0:1023) * (params.fs/2048) / 1e6;  % Convert to MHz
    plot(freq_mhz, 20*log10(abs(beat_fft_half) + eps), 'r-', 'LineWidth', 1);
    grid on;
    xlabel('Frequency (MHz)', 'FontSize', 11);
    ylabel('Magnitude (dB)', 'FontSize', 11);
    title('Beat Signal Spectrum (Before Range Processing)', 'FontSize', 12, 'FontWeight', 'bold');
    xlim([0 params.fs/(2*1e6)]);  % Show up to Nyquist frequency
end

%% 3. Range Processing
fprintf('Performing range processing (1D FFT on beat signal)...\n');
[range_profile, radar_params] = range_processing(beat_noisy, radar_params);
fprintf('Range processing complete.\n\n');

% Validation: Check expected vs detected peak locations
fprintf('=== BEAT SIGNAL VALIDATION ===\n');
% Calculate expected beat frequencies for targets
R_targets = [targets.range];
c = radar_params.c;
B = radar_params.B;
Tchirp = radar_params.Tchirp;
slope = B / Tchirp;
fs = radar_params.fs;
NFFT = radar_params.NFFT;

% Expected beat frequencies: fb = (2 * B * R) / (c * Tchirp) = (2 * slope * R) / c
fb_expected = (2 * slope * R_targets) / c;

% Expected FFT bin indices (for positive frequencies only)
bin_indices_expected = round((fb_expected / fs) * NFFT) + 1;  % +1 for 1-based indexing

fprintf('Expected target ranges: [%.1f, %.1f, %.1f] m\n', R_targets);
fprintf('Expected beat frequencies: ');
for i = 1:length(fb_expected)
    fprintf('%.2f MHz  ', fb_expected(i)/1e6);
end
fprintf('\n');
fprintf('Expected FFT bins: ');
for i = 1:length(bin_indices_expected)
    fprintf('%d  ', bin_indices_expected(i));
end
fprintf('\n');

% Check actual peaks in first chirp
range_fft = range_profile(:, 1);
range_magnitude = abs(range_fft);

% Normalize to peak (same as in plot_range_profile) for consistent visualization
max_magnitude = max(range_magnitude);
if max_magnitude > 0
    range_magnitude_norm = range_magnitude / max_magnitude;
else
    range_magnitude_norm = range_magnitude;
end

% Convert normalized magnitude to dB (peak will be at 0 dB)
range_dB = 20 * log10(range_magnitude_norm + eps);

% Calculate range axis (same method as in plot_range_profile)
freq_axis = (0:length(range_fft)-1) * (fs / NFFT);
range_axis_detected = (c * freq_axis) / (2 * slope);

% Find peaks (normalized: peak at 0 dB, noise floor typically -40 to -20 dB)
noise_floor = prctile(range_dB, 10);  % Estimate noise floor as 10th percentile
threshold_dB = max(noise_floor + 15, -10);  % At least 15 dB above noise, or -10 dB minimum

fprintf('Noise floor estimate: %.1f dB (normalized)\n', noise_floor);
fprintf('Peak detection threshold: %.1f dB (normalized)\n', threshold_dB);
fprintf('  (Note: Peak is normalized to 0 dB, noise floor should be -40 to -20 dB)\n');

% Use findpeaks if available (Signal Processing Toolbox), otherwise use simple peak finding
if exist('findpeaks', 'file') == 2
    [peak_values, peak_locs] = findpeaks(range_dB, 'MinPeakHeight', threshold_dB, 'NPeaks', 5, 'SortStr', 'descend');
else
    % Simple peak finding without findpeaks
    peak_locs = [];
    peak_values = [];
    for i = 2:length(range_dB)-1
        if range_dB(i) > range_dB(i-1) && range_dB(i) > range_dB(i+1) && range_dB(i) > threshold_dB
            peak_locs = [peak_locs; i];
            peak_values = [peak_values; range_dB(i)];
        end
    end
    % Sort by peak value (descending)
    if ~isempty(peak_values)
        [peak_values, sort_idx] = sort(peak_values, 'descend');
        peak_locs = peak_locs(sort_idx);
        % Keep top 5
        if length(peak_locs) > 5
            peak_locs = peak_locs(1:5);
            peak_values = peak_values(1:5);
        end
    end
end

if ~isempty(peak_locs)
    fprintf('Detected peak locations (FFT bins): %s\n', mat2str(peak_locs));
    fprintf('Detected peak ranges (m): ');
    detected_ranges = range_axis_detected(peak_locs);
    fprintf('%s\n', mat2str(round(detected_ranges, 1)));
    fprintf('Peak magnitude values (dB): ');
    fprintf('%s\n', mat2str(round(peak_values, 1)));
    
    % Compare with expected ranges
    fprintf('\nPeak Matching (Expected vs Detected):\n');
    fprintf('Target Range | Detected Range | Error | Status\n');
    fprintf('-------------|----------------|-------|--------\n');
    for i = 1:length(R_targets)
        [min_err, closest_idx] = min(abs(detected_ranges - R_targets(i)));
        if min_err < 5  % Within 5 meters (success criteria)
            fprintf('  %6.1f m   |   %6.1f m     | %5.1fm | ✓ MATCH\n', ...
                    R_targets(i), detected_ranges(closest_idx), min_err);
        elseif min_err < 10  % Within 10 meters (acceptable)
            fprintf('  %6.1f m   |   %6.1f m     | %5.1fm | ~ CLOSE\n', ...
                    R_targets(i), detected_ranges(closest_idx), min_err);
        else
            fprintf('  %6.1f m   |   %6.1f m     | %5.1fm | ✗ MISS\n', ...
                    R_targets(i), detected_ranges(closest_idx), min_err);
        end
    end
else
    fprintf('✗ No peaks detected above threshold (%.1f dB)\n', threshold_dB);
    fprintf('  This indicates beat signal may not be generated correctly.\n');
    fprintf('  Possible issues:\n');
    fprintf('    - Signal amplitude too low\n');
    fprintf('    - Noise level too high (try increasing SNR)\n');
    fprintf('    - Beat signal not properly generated\n');
    fprintf('\nPeak Matching (Expected vs Detected):\n');
    fprintf('Target Range | Detected Range | Error | Status\n');
    fprintf('-------------|----------------|-------|--------\n');
    for i = 1:length(R_targets)
        fprintf('  %6.1f m   |      N/A       |  N/A  | ✗ NOT DETECTED\n', R_targets(i));
    end
end
fprintf('\n');

%% 4. Doppler Processing
fprintf('Performing Doppler processing (2D FFT)...\n');
fprintf('  (Using range profile from beat signal processing)\n');
rdm = doppler_processing(range_profile, radar_params);
fprintf('Doppler processing complete.\n\n');

%% 5. CFAR Detection
fprintf('Running CFAR detection...\n');

% Optional: Use manual threshold for testing if CFAR is too aggressive
% Uncomment the line below to override CFAR threshold calculation
% cfar_params.manual_threshold_dB = -15;  % Set threshold in dB (converted to linear power)
% Note: RDM is in linear power scale. Manual threshold is converted: linear = 10^(dB/10)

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

