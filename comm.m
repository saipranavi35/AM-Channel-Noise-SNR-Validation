%% Channel Noise and SINAD Validation of AM Systems (Corrected)
clear; clc; close all;
rng(42);

% 1. System Parameters (ETT-101 Lab Setup)
fs = 2e6;                   % 2 MHz sampling rate
T = 2e-3;                   % 2 ms window (4 cycles of 2 kHz message)
t = 0 : 1/fs : T - 1/fs;
fm = 2e3;                   % 2 kHz message frequency
fc = 100e3;                 % 100 kHz carrier frequency

% Modulation Indices (Under, Critical, Over)
m_vals = [0.65, 1.00, 1.50];
m_names = {'Under-Modulation (m = 0.65)', ...
           'Critical Modulation (m = 1.00)', ...
           'Over-Modulation (m = 1.50)'};

% Noise Generator Settings (-20 dB, -6 dB, 0 dB relative voltage scaling)
V_noise_0dB = 0.80;
noise_stds = V_noise_0dB * 10.^([-20, -6, 0] / 20);

% Signals
message = cos(2 * pi * fm * t);
carrier = cos(2 * pi * fc * t);

% RC Low-Pass Filter Parameters (fc_lpf = 12 kHz to preserve envelope features)
RC = 1 / (2 * pi * 12e3);
dt = 1 / fs;
alpha = dt / (RC + dt);

sinad_matrix = zeros(length(m_vals), length(noise_stds));

fprintf('%-30s | %-15s | %-12s | %-12s | %-12s\n', ...
    'Condition', 'Power Eff (eta)', '-20 dB SINAD', '-6 dB SINAD', '0 dB SINAD');
fprintf('%s\n', repmat('-', 1, 94));

figure('Name', 'AM Noisy Channel and Envelope Detection', 'Position', [80, 80, 1250, 780]);

for i = 1:length(m_vals)
    m = m_vals(i);
    am_clean = (1 + m * message) .* carrier;
    
    % Power Efficiency (valid only for m <= 1)
    if m <= 1.0
        eta_str = sprintf('%.1f%%', (m^2 / (2 + m^2)) * 100);
    else
        eta_str = 'Distorted (m>1)';
    end
    
    for j = 1:length(noise_stds)
        sigma = noise_stds(j);
        noise_vec = sigma * randn(size(t));
        noisy_am = am_clean + noise_vec;
        
        % Demodulate via Rectifier + RC LPF
        demod = envelope_detect_rc(noisy_am, alpha);
        
        % Ignore initial 0.25 ms filter transient for steady-state measurement
        idx_steady = round(0.25e-3 * fs) : length(t);
        y = demod(idx_steady);
        ref_cos = cos(2 * pi * fm * t(idx_steady));
        ref_sin = sin(2 * pi * fm * t(idx_steady));
        
        % Extract true fundamental 2 kHz message component (Signal Power)
        a_cos = (2 / length(y)) * sum(y .* ref_cos);
        a_sin = (2 / length(y)) * sum(y .* ref_sin);
        fundamental_sig = a_cos * ref_cos + a_sin * ref_sin;
        
        % Everything else is Noise + Over-Modulation Distortion
        noise_and_distortion = y - fundamental_sig;
        
        P_signal = mean(fundamental_sig.^2);
        P_noise_dist = mean(noise_and_distortion.^2);
        
        % Signal-to-Noise-and-Distortion Ratio (SINAD in dB)
        sinad_matrix(i, j) = 10 * log10(P_signal / P_noise_dist);
        
        if j == 3
            noisy_am_0db = noisy_am;
            demod_0db = demod;
            clean_demod_plot = envelope_detect_rc(am_clean, alpha);
        end
    end
    
    fprintf('%-30s | %-15s | %8.2f dB | %8.2f dB | %8.2f dB\n', ...
        m_names{i}, eta_str, sinad_matrix(i,1), sinad_matrix(i,2), sinad_matrix(i,3));
    
    % Left Subplot: Noisy AM Signal (0 dB Noise)
    subplot(3, 2, 2*i - 1);
    plot(t * 1e3, noisy_am_0db, 'Color', [0.80 0.25 0.20], 'LineWidth', 0.4); hold on;
    plot(t * 1e3, 1 + m * message, 'w--', 'LineWidth', 1.1);
    title([m_names{i}, ' - Channel Output (0 dB Noise)']);
    ylabel('Voltage (V)'); ylim([-3.5, 3.5]); grid on;
    if i == 3, xlabel('Time (ms)'); end
    
    % Right Subplot: Recovered Envelope vs Ideal Noiseless Envelope
    subplot(3, 2, 2*i);
    plot(t * 1e3, demod_0db, 'Color', [0.20 0.65 0.90], 'LineWidth', 1.0); hold on;
    plot(t * 1e3, clean_demod_plot, 'y--', 'LineWidth', 1.3);
    title([m_names{i}, ' - Recovered Envelope (Eff: ', eta_str, ')']);
    ylabel('Voltage (V)'); legend('Noisy (0 dB)', 'Noiseless Ref', 'Location', 'northeast');
    grid on;
    if i == 3, xlabel('Time (ms)'); end
end

% Figure 2: SINAD Bar Chart
figure('Name', 'Output SINAD Validation', 'Position', [150, 150, 820, 460]);
bar(sinad_matrix');
set(gca, 'XTickLabel', {'-20 dB Noise (Low)', '-6 dB Noise (Medium)', '0 dB Noise (High)'});
ylabel('Recovered Message SINAD (dB)');
title('Recovered Message Fidelity (SINAD) vs. Noise Level and Modulation Index');
legend(m_names, 'Location', 'northeast');
grid on;

function out = envelope_detect_rc(rx, alpha)
    rectified = max(0, rx);
    lpf = zeros(size(rectified));
    for k = 2:length(rectified)
        lpf(k) = lpf(k-1) + alpha * (rectified(k) - lpf(k-1));
    end
    out = lpf - mean(lpf(round(0.25e-3*2e6):end));
end