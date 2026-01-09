function db_value = db_conversion(linear_value, reference)
% DB_CONVERSION - Convert linear power to dB
%
% Input:
%   linear_value - Linear power value
%   reference    - Reference value (optional, default = 1)
%
% Output:
%   db_value     - Value in dB

    if nargin < 2
        reference = 1;
    end
    
    db_value = 10 * log10(linear_value / reference);
    
end

