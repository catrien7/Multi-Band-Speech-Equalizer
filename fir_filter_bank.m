function [b, a] = fir_filter_bank(f_low, f_high, Fs, N, win_type)
% Designs a single FIR band filter using window method without built-in functions
% Inputs: f_low, f_high (Hz), Fs (Hz), N (order, default 200), win_type ('hamming','hanning','blackman')
% Outputs: b (numerator coefficients), a (denominator = 1)

if nargin < 4 || isempty(N)
    N = 200;
end
if nargin < 5 || isempty(win_type)
    win_type = 'hamming';
end

% Make sure order is even (Type I linear phase)
if mod(N, 2) ~= 0
    N = N + 1;
end

M = N / 2;
n = 0:N;

% Ideal impulse response based on band edges
if f_low <= 0
    hd = calc_ideal_lpf(N, f_high, Fs);
elseif f_high >= Fs / 2
    hd = -calc_ideal_lpf(N, f_low, Fs);
    hd(M + 1) = hd(M + 1) + 1;
else
    hd = calc_ideal_lpf(N, f_high, Fs) - calc_ideal_lpf(N, f_low, Fs);
end

% Window function
switch lower(win_type)
    case 'hamming'
        w = 0.54 - 0.46 * cos(2 * pi * n / N);
    case 'hanning'
        w = 0.50 - 0.50 * cos(2 * pi * n / N);
    case 'blackman'
        w = 0.42 - 0.50 * cos(2 * pi * n / N) + 0.08 * cos(4 * pi * n / N);
    otherwise
        error('Window type must be hamming, hanning, or blackman.');
end

b = hd .* w;
a = 1;
end

function hd = calc_ideal_lpf(N, fc, Fs)
% Ideal low-pass sinc impulse response centered at M = N/2
M = N / 2;
n = 0:N;
wc = 2 * pi * fc / Fs;
hd = zeros(1, N + 1);

for i = 1:(N + 1)
    k = n(i) - M;
    if k == 0
        hd(i) = wc / pi;
    else
        hd(i) = sin(wc * k) / (pi * k);
    end
end
end
