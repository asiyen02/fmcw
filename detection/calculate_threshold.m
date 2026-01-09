function threshold_factor = calculate_threshold(Pfa, N_train)
% CALCULATE_THRESHOLD - Calculate CFAR threshold factor from Pfa
%
% For Cell Averaging CFAR (CA-CFAR), the threshold factor alpha
% is calculated based on probability of false alarm and number of training cells
%
% Input:
%   Pfa      - Probability of false alarm (e.g., 1e-6)
%   N_train  - Number of training cells
%
% Output:
%   threshold_factor - Multiplicative threshold factor (alpha)

    % For CA-CFAR with exponential distribution:
    % Pfa = (1 + alpha/N_train)^(-N_train)
    % Solving for alpha:
    % alpha = N_train * ((1/Pfa)^(1/N_train) - 1)
    
    threshold_factor = N_train * ((1/Pfa)^(1/N_train) - 1);
    
end

