function params = radar_params()
% RADAR_PARAMS - Define FMCW radar system parameters
%
% Returns a structure containing all radar system parameters for FMCW simulation
%
% Output:
%   params - Structure with radar parameters

    % Speed of light (m/s)
    params.c = 3e8;
    
    % Carrier frequency (Hz) - 77 GHz typical for automotive radar
    params.fc = 77e9;
    
    % Wavelength (m)
    params.lambda = params.c / params.fc;
    
    % Bandwidth (Hz) - 150 MHz
    params.B = 150e6;
    
    % Chirp duration (s) - 7.33 microseconds
    params.Tchirp = 7.33e-6;
    
    % Frequency slope (Hz/s)
    params.slope = params.B / params.Tchirp;
    
    % Sample rate (Hz) - typically 2-3x bandwidth for proper sampling
    params.fs = 2.5 * params.B;  % 375 MHz
    
    % Number of samples per chirp
    params.N_samples = 512;
    
    % Number of chirps for Doppler processing
    params.N_chirps = 128;
    
    % Time vector for single chirp
    params.t_chirp = (0:params.N_samples-1) / params.fs;
    
    % Range resolution (m)
    params.delta_R = params.c / (2 * params.B);
    
    % Maximum unambiguous range (m)
    params.R_max = (params.fs * params.c * params.Tchirp) / (2 * params.B);
    
    % Velocity resolution (m/s)
    params.delta_v = params.lambda / (2 * params.N_chirps * params.Tchirp);
    
    % Maximum unambiguous velocity (m/s)
    params.v_max = params.lambda / (4 * params.Tchirp);
    
    % Default SNR (dB) - increased for better visibility
    params.SNR_dB = 25;  % Higher SNR for clearer peaks
    
end

