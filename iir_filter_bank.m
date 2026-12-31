function [b, a] = iir_filter_bank(f_low, f_high, Fs, N, iir_type, Rp, Rs)
% Designs a single IIR band filter via Bilinear Transform without built-in functions
% Inputs: f_low, f_high (Hz), Fs (Hz), N (order, default 4), iir_type ('butterworth','cheby1','cheby2')
% Optional: Rp (passband ripple dB, default 1), Rs (stopband attenuation dB, default 40)

if nargin < 4 || isempty(N)
    N = 4;
end
if nargin < 5 || isempty(iir_type)
    iir_type = 'butterworth';
end
if nargin < 6 || isempty(Rp)
    Rp = 1;
end
if nargin < 7 || isempty(Rs)
    Rs = 40;
end

% Determine filter type and pre-warp cutoff frequencies (T = 2)
if f_low <= 0
    btype = 'low';
    N_proto = N;
    Wc = tan(pi * f_high / Fs);
elseif f_high >= Fs / 2
    btype = 'high';
    N_proto = N;
    Wc = tan(pi * f_low / Fs);
else
    btype = 'band';
    N_proto = max(1, floor(N / 2)); % BPF doubles prototype order
    W1 = tan(pi * f_low / Fs);
    W2 = tan(pi * f_high / Fs);
    W0 = sqrt(W1 * W2);
    B = W2 - W1;
end

% Step 1: Normalized analog low-pass prototype poles and zeros
[z_proto, p_proto] = get_analog_prototype(N_proto, iir_type, Rp, Rs);

% Step 2: Analog frequency transformation
if strcmp(btype, 'low')
    pa = Wc * p_proto;
    za = Wc * z_proto;
elseif strcmp(btype, 'high')
    pa = Wc ./ p_proto;
    if isempty(z_proto)
        za = zeros(1, length(p_proto));
    else
        za = [Wc ./ z_proto, zeros(1, length(p_proto) - length(z_proto))];
    end
else
    pa = [];
    for i = 1:length(p_proto)
        half = 0.5 * B * p_proto(i);
        rad = sqrt(half^2 - W0^2);
        pa = [pa, half + rad, half - rad];
    end
    za = [];
    for i = 1:length(z_proto)
        half = 0.5 * B * z_proto(i);
        rad = sqrt(half^2 - W0^2);
        za = [za, half + rad, half - rad];
    end
    if length(p_proto) > length(z_proto)
        za = [za, zeros(1, length(p_proto) - length(z_proto))];
    end
end

% Step 3: Bilinear transformation s = (z - 1) / (z + 1)
zd_p = (1 + pa) ./ (1 - pa);
if isempty(za)
    zd_z = [];
else
    zd_z = (1 + za) ./ (1 - za);
end

% Zeros at s = infinity map to z = -1
n_inf = length(pa) - length(za);
if n_inf > 0
    zd_z = [zd_z, -ones(1, n_inf)];
end

a = real(poly(zd_p));
b = real(poly(zd_z));

% Step 4: Normalize passband gain to 1 (0 dB)
if strcmp(btype, 'low')
    w_ref = 0;
elseif strcmp(btype, 'high')
    w_ref = pi;
else
    f_mid = sqrt(f_low * f_high);
    w_ref = 2 * pi * f_mid / Fs;
end

H_ref = sum(b .* exp(-1j * w_ref * (0:length(b)-1))) / ...
        sum(a .* exp(-1j * w_ref * (0:length(a)-1)));
b = b / abs(H_ref);
end

function [z, p] = get_analog_prototype(N, iir_type, Rp, Rs)
% Computes normalized analog low-pass poles and zeros
k = 1:N;
switch lower(iir_type)
    case 'butterworth'
        theta = pi * (2 * k + N - 1) / (2 * N);
        p = exp(1j * theta);
        z = [];
    case 'cheby1'
        eps_val = sqrt(10^(Rp / 10) - 1);
        mu = asinh(1 / eps_val) / N;
        theta = pi * (2 * k - 1) / (2 * N);
        p = -sinh(mu) * sin(theta) + 1j * cosh(mu) * cos(theta);
        z = [];
    case 'cheby2'
        eps_val = 1 / sqrt(10^(Rs / 10) - 1);
        mu = asinh(1 / eps_val) / N;
        theta = pi * (2 * k - 1) / (2 * N);
        p1 = -sinh(mu) * sin(theta) + 1j * cosh(mu) * cos(theta);
        p = 1 ./ p1;
        z = [];
        for i = 1:N
            if abs(cos(theta(i))) > 1e-10
                z = [z, 1j / cos(theta(i))];
            end
        end
    otherwise
        error('IIR type must be butterworth, cheby1, or cheby2.');
end
end
