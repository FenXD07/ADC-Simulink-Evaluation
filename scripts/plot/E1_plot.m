clear; clc;
if ~exist('figures', 'dir'), mkdir('figures'); end
load(fullfile('data', 'data_E1.mat'));

% --- FIG1A: Out-of-band aliasing ---
fig1a = figure('Color', 'w', 'Units', 'inches', 'Position', [1 1 5.8 3.6]);
if isprop(fig1a, 'Theme'), fig1a.Theme = 'light'; end

[f_c, dB_c] = calc_dbv(E1a_clean.q, 1000);
[f_a, dB_a] = calc_dbv(E1a_800.q,   1000);

plot(f_a, dB_a, '--', 'Color', [0.45 0.45 0.45], 'LineWidth', 1.2); hold on;
plot(f_c, dB_c, 'k-', 'LineWidth', 1.4);
box on; grid on;
set(gca, 'Color', 'w', 'XColor', 'k', 'YColor', 'k', 'GridColor', [0.35 0.35 0.35], ...
         'FontName', 'Times New Roman', 'FontSize', 10, ...
         'LineWidth', 0.8, 'GridLineStyle', ':', 'GridAlpha', 0.4);
xlim([0 500]); ylim([-95 5]);
xlabel('Frequency, f [Hz]', 'FontSize', 11);
ylabel('Magnitude [dBV]', 'FontSize', 11);
lgd = legend('With Interference (f_2 = 800 Hz)', 'Clean Signal (f_1 = 100 Hz)', 'Location', 'northeast');
set(lgd, 'Color', 'w', 'TextColor', 'k', 'EdgeColor', 'k');
text(208, -28, {'Aliased Peak'; '200 Hz (-8 dBV)'}, ...
     'FontName', 'Times New Roman', 'FontSize', 9, 'Color', 'k');
exportgraphics(fig1a, fullfile('figures', 'FIG1A.tif'), 'Resolution', 600, 'BackgroundColor', 'w');

% --- FIG1B: Nyquist boundary phase trap (fs = 2*f0 = 2000 Hz) ---
fig1b = figure('Color', 'w', 'Units', 'inches', 'Position', [1 1 5.8 3.6]);
if isprop(fig1b, 'Theme'), fig1b.Theme = 'light'; end

t_fine = linspace(0, 0.005, 500);
x_cont = 1.65 + 1.2 * sin(2*pi*1000*t_fine);
idx0   = E1b_phi0.t  <= 0.005;
idx90  = E1b_phi90.t <= 0.005;

plot(t_fine*1e3, x_cont, ':', 'Color', [0.6 0.6 0.6], 'LineWidth', 1.1); hold on;
plot(E1b_phi90.t(idx90)*1e3, E1b_phi90.q(idx90), 'k-s',  'LineWidth', 1.3, 'MarkerSize', 6, 'MarkerFaceColor', 'k');
plot(E1b_phi0.t(idx0)*1e3,   E1b_phi0.q(idx0),   'k--o', 'LineWidth', 1.3, 'MarkerSize', 6, 'MarkerFaceColor', 'w');
box on; grid on;
set(gca, 'Color', 'w', 'XColor', 'k', 'YColor', 'k', 'GridColor', [0.35 0.35 0.35], ...
         'FontName', 'Times New Roman', 'FontSize', 10, 'LineWidth', 0.8, 'GridLineStyle', ':', 'GridAlpha', 0.4);
ylim([0 4.0]);
xlabel('Time, t [ms]', 'FontSize', 11);
ylabel('Quantized Voltage [V]', 'FontSize', 11);
lgd = legend('Continuous 1 kHz Reference', '\phi = \pi/2 rad (1.20 V)', '\phi = 0 rad (0.00 V)', 'Location', 'northeast');
set(lgd, 'Color', 'w', 'TextColor', 'k', 'EdgeColor', 'k');
exportgraphics(fig1b, fullfile('figures', 'FIG1B.tif'), 'Resolution', 600, 'BackgroundColor', 'w');

% --- FIG1C: Coherent (1000 Hz) vs Non-coherent (970 Hz) sampling ---
fig1c = figure('Color', 'w', 'Units', 'inches', 'Position', [1 1 5.8 3.6]);
if isprop(fig1c, 'Theme'), fig1c.Theme = 'light'; end

[f_sy, dB_sy] = calc_dbv(E1c_sync.q, 10000);
[f_ns, dB_ns] = calc_dbv(E1c_non.q,  10000);

plot(f_ns, dB_ns, '-',  'Color', [0.55 0.55 0.55], 'LineWidth', 1.0); hold on;
plot(f_sy, dB_sy, 'k-', 'LineWidth', 1.3);
box on; grid on;
set(gca, 'Color', 'w', 'XColor', 'k', 'YColor', 'k', 'GridColor', [0.35 0.35 0.35], ...
         'FontName', 'Times New Roman', 'FontSize', 10, ...
         'LineWidth', 0.8, 'GridLineStyle', ':', 'GridAlpha', 0.4);
xlim([0 5000]); ylim([-110 10]);
xlabel('Frequency, f [Hz]', 'FontSize', 11);
ylabel('Magnitude [dBV]', 'FontSize', 11);
lgd = legend('f_1 = 970 Hz (Non-coherent)', 'f_1 = 1000 Hz (Coherent Spurs)', 'Location', 'northeast');
set(lgd, 'Color', 'w', 'TextColor', 'k', 'EdgeColor', 'k');
exportgraphics(fig1c, fullfile('figures', 'FIG1C.tif'), 'Resolution', 600, 'BackgroundColor', 'w');

function [f, mag_dBV] = calc_dbv(q, fs)
    y = q(:) - mean(q(:));
    L = length(y);
    P = abs(fft(y)) / L;
    P1 = P(1:floor(L/2)+1);
    P1(2:end-1) = 2 * P1(2:end-1);
    f = fs * (0:floor(L/2)) / L;
    mag_dBV = 20 * log10(max(P1, 1e-6));
end