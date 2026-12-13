clear; clc;
if ~exist('figures', 'dir'), mkdir('figures'); end
T = readtable(fullfile('data', 'data_E3.csv'));
load(fullfile('data', 'data_E3_wave.mat'));

% --- FIG3A: Dynamic Range curve ---
fig3a = figure('Color', 'w', 'Units', 'inches', 'Position', [1 1 5.8 3.8]);
if isprop(fig3a, 'Theme'), fig3a.Theme = 'light'; end
ax = gca;

yyaxis left
plot(T.Amp1_V, T.SINAD_dB, 'k-o', 'LineWidth', 1.4, 'MarkerSize', 6, 'MarkerFaceColor', 'k');
ylabel('SINAD [dB]', 'FontSize', 11); ylim([5 46]);

yyaxis right
plot(T.Amp1_V, T.Clip_pct, '--^', 'Color', [0.35 0.35 0.35], ...
     'LineWidth', 1.4, 'MarkerSize', 6, 'MarkerEdgeColor', 'k', 'MarkerFaceColor', 'w');
ylabel('Clipping Ratio [%]', 'FontSize', 11); ylim([0 55]);

ax.YAxis(1).Color = 'k'; ax.YAxis(2).Color = 'k';
box on; grid on;
set(gca, 'Color', 'w', 'XColor', 'k', 'GridColor', [0.35 0.35 0.35], ...
         'FontName', 'Times New Roman', 'FontSize', 10, 'LineWidth', 0.8, 'GridLineStyle', ':', 'GridAlpha', 0.4);
xline(1.65, ':', 'Color', [0.3 0.3 0.3], 'LineWidth', 1.1, 'HandleVisibility', 'off');
text(1.69, 49, 'Full-Scale (1.65 V)', 'FontName', 'Times New Roman', 'FontSize', 9, 'Color', 'k');
xlabel('Input Signal Amplitude, A_1 [V]', 'FontSize', 11);
lgd = legend('SINAD [dB]', 'Clipping [%]');
set(lgd, 'Color', 'w', 'TextColor', 'k', 'EdgeColor', 'k');
lgd.Position(1:2) = [0.30 0.32];
exportgraphics(fig3a, fullfile('figures', 'FIG3A.tif'), 'Resolution', 600, 'BackgroundColor', 'w');

% --- FIG3B: Clipping Waveform & ADC Code Histogram ---
fig3b = figure('Color', 'w', 'Units', 'inches', 'Position', [1 1 6.8 3.2]);
if isprop(fig3b, 'Theme'), fig3b.Theme = 'light'; end
tiledlayout(1, 2, 'TileSpacing', 'compact', 'Padding', 'compact');

nexttile;
idx = d_clip.t <= 0.003;
plot(d_opt.t(idx)*1e3,  d_opt.q(idx),  '--', 'Color', [0.5 0.5 0.5], 'LineWidth', 1.1); hold on;
plot(d_clip.t(idx)*1e3, d_clip.q(idx), 'k-', 'LineWidth', 1.4);
yline(3.3, 'k:', 'LineWidth', 1.0, 'HandleVisibility', 'off');
yline(0.0, 'k:', 'LineWidth', 1.0, 'HandleVisibility', 'off');
box on; grid on;
set(gca, 'Color', 'w', 'XColor', 'k', 'YColor', 'k', 'GridColor', [0.35 0.35 0.35], ...
         'FontName', 'Times New Roman', 'FontSize', 9, 'LineWidth', 0.8, 'GridLineStyle', ':', 'GridAlpha', 0.4);
ylim([-0.3 4.3]);
xlabel('Time, t [ms]', 'FontSize', 10);
ylabel('Quantized Voltage [V]', 'FontSize', 10);
lgd = legend('Optimal (1.50 V)', 'Clipped (2.00 V)', 'Location', 'northeast');
set(lgd, 'Color', 'w', 'TextColor', 'k', 'EdgeColor', 'k');

nexttile;
edges = -0.5:8:255.5;
histogram(d_under.code, edges, 'FaceColor', [0.8 0.8 0.8], 'EdgeColor', 'k'); hold on;
histogram(d_clip.code,  edges, 'FaceColor', [0.2 0.2 0.2], 'EdgeColor', 'k', 'FaceAlpha', 0.7);
box on; grid on;
set(gca, 'Color', 'w', 'XColor', 'k', 'YColor', 'k', 'GridColor', [0.35 0.35 0.35], ...
         'FontName', 'Times New Roman', 'FontSize', 9, 'LineWidth', 0.8, 'GridLineStyle', ':', 'GridAlpha', 0.4);
xlim([-5 260]); ylim([0 650]);
xlabel('ADC Code (0..255)', 'FontSize', 10);
ylabel('Sample Count', 'FontSize', 10);
lgd = legend('Under-range (0.05 V)', 'Clipped (2.00 V)', 'Location', 'northeast');
set(lgd, 'Color', 'w', 'TextColor', 'k', 'EdgeColor', 'k');

exportgraphics(fig3b, fullfile('figures', 'FIG3B.tif'), 'Resolution', 600, 'BackgroundColor', 'w');