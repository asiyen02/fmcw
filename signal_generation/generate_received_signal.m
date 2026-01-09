function rx_signal = generate_received_signal(tx_signal, targets, params)
% GENERATE_RECEIVED_SIGNAL - Simulate received signal from multiple targets
%
% Models the received signal with time delay (range) and Doppler shift (velocity)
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
            
            % Current range (target moving)
            range_current = target.range + target.velocity * t_slow;
            
            % Time delay due to range (round-trip)
            tau = 2 * range_current / params.c;
            
            % Doppler frequency shift
            fd = 2 * target.velocity / params.lambda;
            
            % Generate received signal with delay and Doppler shift
            % The received signal is the transmitted signal delayed by tau
            % and shifted by Doppler frequency fd
            
            % For each sample, calculate the delayed time
            t_delayed = t - tau;
            
            % Only process samples where delayed signal is valid
            valid_idx = t_delayed >= 0 & t_delayed <= params.Tchirp;
            
            if any(valid_idx)
                % Generate phase for delayed and Doppler-shifted signal
                % Phase = 2*pi * (fc*(t-tau) + 0.5*slope*(t-tau)^2 + fd*(t-tau))
                t_valid = t_delayed(valid_idx);
                phase = 2 * pi * (params.fc * t_valid + ...
                                  0.5 * params.slope * t_valid.^2 + ...
                                  fd * t_valid);
                
                % Received signal component from this target
                rx_component = exp(1j * phase) * sqrt(target.RCS);
                
                % Add to received signal
                rx_chirp(valid_idx) = rx_chirp(valid_idx) + rx_component;
            end
        end
        
        rx_signal(:, chirp_idx) = rx_chirp;
    end
    
end

