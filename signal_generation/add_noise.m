function signal_noisy = add_noise(signal, SNR_dB, params)
% ADD_NOISE - Add Additive White Gaussian Noise (AWGN) to signal
%
% Input:
%   signal    - Clean signal (N_samples x N_chirps) - can be complex or real
%   SNR_dB    - Signal-to-Noise Ratio in dB
%   params    - Radar parameters structure (optional, for signal power calculation)
%
% Output:
%   signal_noisy - Noisy signal with same dimensions and type as input

    % Calculate signal power (works for both real and complex signals)
    signal_power = mean(abs(signal(:)).^2);
    
    % Convert SNR from dB to linear scale
    SNR_linear = 10^(SNR_dB / 10);
    
    % Calculate noise power
    noise_power = signal_power / SNR_linear;
    
    % Generate AWGN (same type as input signal)
    if isreal(signal)
        % For real signals, use real noise only
        noise = sqrt(noise_power) * randn(size(signal));
    else
        % For complex signals, use complex noise
        % Each component (I and Q) has half the power
        noise = sqrt(noise_power / 2) * (randn(size(signal)) + 1j * randn(size(signal)));
    end
    
    % Add noise to signal
    signal_noisy = signal + noise;
    
end

