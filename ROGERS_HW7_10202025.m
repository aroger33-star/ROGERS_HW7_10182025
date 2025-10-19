%% DIGITAL DOWNCONVERSION HW7

% PARAMETERS
Fs = 500e6;                     % Sampling Rate (Hz)
T = 20e-6;                      % Signal Duration (s)
N = round(Fs*T);                % Number of Samples
t = (0:N-1).'/Fs;               % Time Vector

% INCOMING SIGNAL TONES
f = [10e6, 37e6, 85e6];         % (Hz)
A = [ 1.0,  0.7,  0.5];         % Amplitudes
phi = 2*pi*rand(size(f));       % Random Phases

% CONSTRUCTED SIGNAL
x = A(1)*cos(2*pi*f(1)*t+phi(1))+A(2)*cos(2*pi*f(2)*t+phi(2))+A(3)*cos(2*pi*f(3)*t+phi(3));

% GENERATE NOISE
snr_db = 20;                    % 20 dB SNR
Px = mean(x.^2);                % Signal Power
Pn = Px/10^(snr_db/10);         % Noise Power
noise = sqrt(Pn)*randn(size(x));

% COMBINE SIGNAL AND NOISE
y = x + noise;

% Figure 1: Incoming Signal with Noise
figure;
subplot(2,1,1);
plot(t(1:200)/1e-9, x(1:200), 'LineWidth', 1); hold on;
plot(t(1:200)/1e-9, y(1:200), 'LineWidth', 1);
xlabel('Time (ns)');
ylabel('Amplitude');
title('Incoming Signal with Noise');
legend('Clean x(t)', 'Noisy y(t)'); grid on;
title('Time-domain (first 200 samples)');

subplot(2,1,2);
pwelch(x, 4096, 2048, 4096, Fs, 'centered'); hold on;
pwelch(y, 4096, 2048, 4096, Fs, 'centered');
title('Welch PSD (centered)');
legend('x (clean)', 'y (noisy)'); grid on;

% Mixing
fLO = 10e6;                  % LO 10 MHz

y_RF = 2*y.*cos(2*pi*fLO*t); % Mix the signal to shift 10 MHz to 0 MHz

% Figure 2: Mixed Signal Section
figure;
subplot(2,1,1);
pwelch(y, 4096, 2048, 4096, Fs, 'centered');
legend('y (pre mix)'); grid on; title ('Welch PSD');

subplot(2,1,2);
pwelch(y_RF, 4096, 2048, 4096, Fs, 'centered');
legend('y (mixed)'); grid on; title('Welch PSD');

Fc = 2e6;                    % cutoff frequency at 2MHz
z_lp = lowpass(y_RF, Fc, Fs);

M = 50;
Fs_ds = Fs/M;
z_ds = downsample(z_lp, M);
t_ds = (0:numel(z_ds)-1).'/Fs_ds;

% Figure 3: Filtered Section
figure;
subplot(2,1,1);
ns = min(5000, numel(z_ds));
plot(t_ds(1:ns)/1e-6, z_ds(1:ns), 'LineWidth', 1);
xlabel('Time (\mus)');
ylabel('Amplitude');
title('Downsampled Signal z\_ds');
grid on;

subplot(2,1,2);
pwelch(y, [],[],[],Fs, 'centered'); hold on;
pwelch(z_lp, [], [], [], Fs, 'centered');
pwelch(z_ds, [],[],[], Fs_ds, 'centered');
legend('Input y', 'After LPF', 'After LP + DS');
title('PSD Progression');
grid on;