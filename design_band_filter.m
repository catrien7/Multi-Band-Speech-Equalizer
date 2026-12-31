function [b, a, order, info] = design_band_filter(f_low, f_high, Fs, filter_type, design_method, N)
% Unified integration wrapper for Person 2 (Filter Design & Analysis)
% Accepts numbers OR strings for filter_type and design_method:
%   filter_type   : 1 or 'FIR' | 2 or 'IIR'
%   design_method : FIR -> 1/'hamming', 2/'hanning', 3/'blackman'
%                   IIR -> 1/'butterworth', 2/'cheby1', 3/'cheby2'

if nargin < 6
    N = [];
end

% Map numeric filter_type to string if needed
if isnumeric(filter_type)
    if filter_type == 1
        filter_type = 'FIR';
    elseif filter_type == 2
        filter_type = 'IIR';
    else
        error('Numeric filter_type must be 1 (FIR) or 2 (IIR).');
    end
end

if strcmpi(filter_type, 'FIR')
    if isnumeric(design_method)
        fir_methods = {'hamming', 'hanning', 'blackman'};
        if design_method < 1 || design_method > 3
            error('FIR design_method must be 1 (hamming), 2 (hanning), or 3 (blackman).');
        end
        design_method = fir_methods{design_method};
    end

    [b, a] = fir_filter_bank(f_low, f_high, Fs, N, design_method);
    order = length(b) - 1;
    max_pole = 0;
    is_stable = true;
    gd_samples = order / 2;

elseif strcmpi(filter_type, 'IIR')
    if isnumeric(design_method)
        iir_methods = {'butterworth', 'cheby1', 'cheby2'};
        if design_method < 1 || design_method > 3
            error('IIR design_method must be 1 (butterworth), 2 (cheby1), or 3 (cheby2).');
        end
        design_method = iir_methods{design_method};
    end

    [b, a] = iir_filter_bank(f_low, f_high, Fs, N, design_method);
    order = max(length(b), length(a)) - 1;
    p = roots(a);
    max_pole = max(abs(p));
    is_stable = (max_pole < 1.0);
    gd_samples = NaN;
    if ~is_stable
        warning('Designed IIR filter is unstable (max |pole| = %.4f). Try a lower order.', max_pole);
    end
else
    error('filter_type must be 1/''FIR'' or 2/''IIR''.');
end

info.filter_type = upper(filter_type);
info.design_method = lower(design_method);
info.f_low = f_low;
info.f_high = f_high;
info.Fs = Fs;
info.order = order;
info.max_pole_radius = max_pole;
info.is_stable = is_stable;
info.group_delay_samples = gd_samples;
end
