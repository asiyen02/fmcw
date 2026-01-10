function rx_signal = generate_received_signal(tx_signal, targets, params)
% GENERATE_RECEIVED_SIGNAL - Simulate received signal from multiple targets
%
% Models the received signal with time delay (range) and Doppler shift (velocity)
% For FMCW: rx(t) = tx(t - tau) * exp(j*2*pi*fd*t) where tau = 2*R/c
%
% This implementation properly handles the delay by computing the beat signal
% directly, which is more accurate for discrete sampling
%
% Input:
%   tx_signal - Transmitted signal (N_samples x 1)
%   targets   - Target structure array from target_params()
%   params    - Radar parameters structure
%
% Output:
%   rx_signal - Received signal matrix (N_samples x N_chirps)

    % Initialize received signal matrix
    rx_signal = zeros(params.N_samples, params.N_chirps);
    
    % Time vector for single chirp
    t = params.t_chirp(:);
    
    % Process each chirp
    for chirp_idx = 1:params.N_chirps
        % Time offset for this chirp (slow time)
        t_slow = (chirp_idx - 1) * params.Tchirp;
        
        % Initialize chirp signal
        rx_chirp = zeros(params.N_samples, 1);
        
        % Sum contributions from all targets
        for target_idx = 1:length(targets)
            target = targets(target_idx);
            
            % Current range (target moving during frame)
            range_current = target.range + target.velocity * t_slow;
            
            % Time delay due to range (round-trip) in seconds
            tau = 2 * range_current / params.c;
            
            % Doppler frequency shift
            fd = 2 * target.velocity / params.lambda;
            
            % Beat frequency due to range delay: fb = slope * tau
            % But we need to account for the actual phase difference
            % The received signal phase should be: phase_tx(t - tau) + 2*pi*fd*t
            
            % Compute delayed time vector
            t_delayed = t - tau;
            
            % For samples where t >= tau, we have valid received signal
            % For samples where t < tau, we pad with zeros (signal hasn't arrived yet)
            valid_idx = t_delayed >= 0 & t_delayed <= params.Tchirp;
            
            if any(valid_idx)
                % Generate phase for delayed FMCW signal
                % This is the phase of tx at time (t - tau)
                phase_delayed_tx = 2 * pi * (params.fc * t_delayed(valid_idx) + ...
                                            0.5 * params.slope * t_delayed(valid_idx).^2);
                
                % Add Doppler phase shift (constant phase rate across chirp)
                phase_doppler = 2 * pi * fd * t(valid_idx);
                
                % Total received signal phase
                phase_rx = phase_delayed_tx + phase_doppler;
                
                % Received signal amplitude
                % Scale based on RCS, but keep reasonable for beat signal mixing
                % Typical RCS values: 1-100 m^2
                % After mixing with TX (amp ≈ 1), we want beat signal with proper dynamic range
                % Reduced scale to prevent saturation: 0.01 gives good SNR (15-25 dB)
                amplitude = sqrt(target.RCS) * 0.01;  % Reduced scale for proper dynamic range
                
                % Generate received signal component
                rx_component = zeros(params.N_samples, 1);
                rx_component(valid_idx) = exp(1j * phase_rx) * amplitude;
                
                % Add to received signal
                rx_chirp = rx_chirp + rx_component;
            end
        end
        
        % Ensure signal strength is reasonable
        rx_signal(:, chirp_idx) = rx_chirp;
    end
    
end

