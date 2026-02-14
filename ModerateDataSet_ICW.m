S2 = load('/Users/polinabobrova/Downloads/dataset2-moderate.mat');  % or dataset2/3
whos S2
fieldnames(S2)



%% 1) Extract raw fields
x_raw   = S2.f0;           % earthquake signal (vector)
sr_raw  = S2.samplerate;   % sample rate (stored as text)
info    = S2.info;         % description text
dataset = S2.dataset;      % dataset label text


%% 2) Force column vectors + basic derived quantities
x_raw = x_raw(:);
N  = numel(x_raw);

dt = 1/fs;
t  = (0:N-1)' * dt;     % time vector (s)
T  = N/fs;              % duration (s)
df = 1/T;               % FFT bin spacing (Hz)
fNyq = fs/2;            % Nyquist (Hz)

%% 3) Demean (recommended before FFT)
x = x_raw - mean(x_raw);

%% 4) Print what you extracted (so you can screenshot for report)
fprintf('Dataset: %s\n', string(dataset));
fprintf('Info: %s\n', string(info));
fprintf('fs = %.6g Hz, N = %d, dt = %.6g s, T = %.6g s, df = %.6g Hz, Nyquist = %.6g Hz\n', ...
        fs, N, dt, T, df, fNyq);


%% 5) Quick plots (time-domain)
figure; plot(t, x); grid on
xlabel('t (s)'); ylabel('f0 (demeaned)'); title('Small dataset: ground motion (time)')

%% 6) FFT spectrum (single-sided amplitude)
w = hann(N);
X = fft(x .* w);

f = (0:N-1)' * (fs/N);
A = abs(X) * 2 / sum(w);

halfN = floor(N/2) + 1;
f_ss = f(1:halfN);
A_ss = A(1:halfN);

figure; 
plot(f_ss, A_ss); 
grid on
xlabel('f (Hz)'); 
ylabel('|X(f)|'); 
title('Small dataset: amplitude spectrum')
xlim([0, min(20, fNyq)]);  % earthquakes usually low-frequency

%% 7) Dominant frequencies WITHOUT findpeaks (top bins, robust)
% Print out 10 frequencies at which top 10 amplitudes occur 
K = 10;

% 1) remove DC bin (first element) only
f = f_ss(2:end);
A = A_ss(2:end);

% 2) sort amplitudes descending, keep indices
[As, idx] = sort(A, 'descend');

% 3) take top K
K = min(K, numel(idx));
dominant_freqs = f(idx(1:K));
dominant_amps  = As(1:K);

disp(table(dominant_freqs, dominant_amps, ...
    'VariableNames', {'freq_Hz','amplitude'}));

