function rx_noisy = add_noise(rx_signal, SNR_dB, params)
% ADD_NOISE - Add Additive White Gaussian Noise (AWGN) to received signal
%
% Input:
%   rx_signal - Clean received signal (N_samples x N_chirps)
%   SNR_dB    - Signal-to-Noise Ratio in dB
%   params    - Radar parameters structure (optional, for signal power calculation)
%
% Output:
%   rx_noisy  - Noisy received signal

    % Calculate signal power
    signal_power = mean(abs(rx_signal(:)).^2);
    
    % Convert SNR from dB to linear scale
    SNR_linear = 10^(SNR_dB / 10);
    
    % Calculate noise power
    noise_power = signal_power / SNR_linear;
    
    % Generate complex AWGN
    noise = sqrt(noise_power / 2) * (randn(size(rx_signal)) + 1j * randn(size(rx_signal)));
    
    % Add noise to signal
    rx_noisy = rx_signal + noise;
    
end

