clear; clc;
if ~exist('figures', 'dir'), mkdir('figures'); end
T = readtable(fullfile('data', 'data_E4.csv'));
load(fullfile('data', 'data_E4_wave.mat'));

% --- FIG4A: Bar comparison ---
fig4a = figure('Color', 'w', 'Units', 'inches', 'Position', [1 1 6.8 3.3]);
if isprop(fig4a, 'Theme'), fig4a.Theme = 'light'; end
tiledlayout(1, 2, 'TileSpacing', 'compact', 'Padding', 'compact');

nexttile;
b1 = bar([T.Amp_100Hz_V, T.Alias_V]);
b1(1).FaceColor = [0.20 0.20 0.20]; b1(1).EdgeColor = 'k'; b1(1).LineWidth = 0.8;
b1(2).FaceColor = [0.85 0.85 0.85]; b1(2).EdgeColor = 'k'; b1(2).LineWidth = 0.8;
set(gca, 'Color', 'w', 'XColor', 'k', 'YColor', 'k', 'GridColor', [0.35 0.35 0.35], ...
         'XTickLabel', T.Mode, 'FontName', 'Times New Roman', 'FontSize', 9, 'LineWidth', 0.8);
xtickangle(20); grid on; box on;
ylabel('Measured Amplitude [V]', 'FontSize', 10);
ylim([0 1.12]);
lgd = legend('Signal 100 Hz (0.8 V)', 'Aliased / 800 Hz', 'Location', 'northeast');
set(lgd, 'Color', 'w', 'TextColor', 'k', 'EdgeColor', 'k');

nexttile;
bar(T.PhaseLag_deg, 0.55, 'FaceColor', [0.55 0.55 0.55], 'EdgeColor', 'k', 'LineWidth', 0.8);
set(gca, 'Color', 'w', 'XColor', 'k', 'YColor', 'k', 'GridColor', [0.35 0.35 0.35], ...
         'XTickLabel', T.Mode, 'FontName', 'Times New Roman', 'FontSize', 9, 'LineWidth', 0.8);
xtickangle(20); grid on; box on;
ylabel('Phase Lag at 100 Hz [deg]', 'FontSize', 10);
ylim([0 85]);
exportgraphics(fig4a, fullfile('figures', 'FIG4A.tif'), 'Resolution', 600, 'BackgroundColor', 'w');

% --- FIG4B: Time-domain attenuation & phase lag ---
fig4b = figure('Color', 'w', 'Units', 'inches', 'Position', [1 1 5.8 3.6]);
if isprop(fig4b, 'Theme'), fig4b.Theme = 'light'; end

t_ref = linspace(0.20, 0.22, 400);
y_ref = 1.65 + 0.8 * sin(2*pi*100*t_ref);
i2 = waves.m2.t >= 0.20 & waves.m2.t <= 0.22;
i4 = waves.m4.t >= 0.20 & waves.m4.t <= 0.22;

plot(t_ref*1e3, y_ref, ':', 'Color', [0.55 0.55 0.55], 'LineWidth', 1.4); hold on;
plot(waves.m4.t(i4)*1e3, waves.m4.q(i4), 'k-',  'LineWidth', 1.4);
plot(waves.m2.t(i2)*1e3, waves.m2.q(i2), 'k--', 'LineWidth', 1.3);
box on; grid on;
set(gca, 'Color', 'w', 'XColor', 'k', 'YColor', 'k', 'GridColor', [0.35 0.35 0.35], ...
         'FontName', 'Times New Roman', 'FontSize', 10, 'LineWidth', 0.8, 'GridLineStyle', ':', 'GridAlpha', 0.4);
ylim([0.7 3.45]);
xlabel('Time, t [ms]', 'FontSize', 11);
ylabel('Output Voltage [V]', 'FontSize', 11);
lgd = legend('Ideal 100 Hz Reference', 'Oversampling (f_s=2.5 kHz, f_c=250 Hz)', 'Strict Filter (f_s=1 kHz, f_c=120 Hz)', 'Location', 'northeast');
set(lgd, 'Color', 'w', 'TextColor', 'k', 'EdgeColor', 'k');
exportgraphics(fig4b, fullfile('figures', 'FIG4B.tif'), 'Resolution', 600, 'BackgroundColor', 'w');