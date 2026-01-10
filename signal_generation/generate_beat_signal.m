function beat_signal = generate_beat_signal(tx_signal, rx_signal)
% GENERATE_BEAT_SIGNAL - Mix transmitted and received signals to get beat frequency
%
% In FMCW radar, the beat signal is created by mixing (multiplying) the 
% transmitted and received signals. This produces a signal at the beat 
% frequency fb = slope * tau, where tau is the round-trip delay.
%
% The beat frequency is directly proportional to target range:
%   fb = (2 * B * R) / (c * Tchirp)
%
% Input:
%   tx_signal - Transmitted FMCW signal 
%               Size: (N_samples x 1) or (N_samples x N_chirps)
%   rx_signal - Received signal with target delays and Doppler
%               Size: (N_samples x N_chirps)
%
% Output:
%   beat_signal - Mixed signal containing beat frequencies
%                 Size: (N_samples x N_chirps)

    % Get dimensions
    [N_samples_rx, N_chirps] = size(rx_signal);
    [N_samples_tx, N_chirps_tx] = size(tx_signal);
    
    % If tx_signal is a single chirp, replicate for all chirps
    if N_chirps_tx == 1 && N_chirps > 1
        tx_signal = repmat(tx_signal, 1, N_chirps);
    end
    
    % Verify dimensions match
    if ~isequal(size(tx_signal), size(rx_signal))
        error('TX and RX signals must have compatible dimensions. TX: [%d x %d], RX: [%d x %d]', ...
              N_samples_tx, N_chirps_tx, N_samples_rx, N_chirps);
    end
    
    % Mix: Multiply RX signal with conjugate of TX signal
    % Using conjugate for coherent detection (preserves phase info)
    % beat_signal = rx * conj(tx)
    % This extracts the difference frequency (beat frequency)
    beat_signal = rx_signal .* conj(tx_signal);
    
    % Take real part - this is what the ADC would sample in a real system
    % The imaginary part is filtered out by the low-pass filter in hardware
    % For complex baseband processing, we keep it complex initially
    % In many FMCW systems, I/Q downconversion preserves both components
    % So we keep it complex here for full signal processing
    
    % Note: Real systems often use I/Q mixers and sample both I and Q
    % Keeping complex allows for better processing flexibility
    % If needed, we can take real() later during ADC simulation
    
end
