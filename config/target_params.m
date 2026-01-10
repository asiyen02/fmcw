function targets = target_params()
% TARGET_PARAMS - Define target scenario for simulation
%
% Returns a structure array containing target parameters
%
% Output:
%   targets - Structure array with fields:
%       .range    - Target range in meters
%       .velocity - Target velocity in m/s (positive = approaching)
%       .RCS      - Radar Cross Section (optional, for SNR calculation)

    % Target 1: Range = 50m, Velocity = 20 m/s (approaching)
    targets(1).range = 50;
    targets(1).velocity = 20;
    targets(1).RCS = 10;  % Increased RCS for better signal strength
    
    % Target 2: Range = 100m, Velocity = -15 m/s (receding)
    targets(2).range = 100;
    targets(2).velocity = -15;
    targets(2).RCS = 10;  % Increased RCS for better signal strength
    
    % Target 3: Range = 150m, Velocity = 5 m/s (approaching)
    targets(3).range = 150;
    targets(3).velocity = 5;
    targets(3).RCS = 10;  % Increased RCS for better signal strength
    
end

