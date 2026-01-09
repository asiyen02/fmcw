function tx_signal = generate_fmcw_signal(params)
% GENERATE_FMCW_SIGNAL - Generate transmitted FMCW chirp signal
%
% Generates a linear frequency modulated continuous wave (FMCW) signal
%
% Input:
%   params - Radar parameters structure from radar_params()
%
% Output:
%   tx_signal - Complex transmitted signal (N_samples x 1)

    % Time vector for the chirp
    t = params.t_chirp(:);
    
    % Instantaneous frequency: f(t) = fc + slope * t
    % Phase: phi(t) = 2*pi * integral of f(t) dt
    % phi(t) = 2*pi * (fc*t + 0.5*slope*t^2)
    
    phase = 2 * pi * (params.fc * t + 0.5 * params.slope * t.^2);
    
    % Transmitted signal (complex exponential)
    tx_signal = exp(1j * phase);
    
end

