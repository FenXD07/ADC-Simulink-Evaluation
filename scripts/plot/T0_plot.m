clear; clc;
if ~exist('figures', 'dir'), mkdir('figures'); end
load(fullfile('data', 'data_T0.mat'));

idx = t <= 0.002;
fig0 = figure('Color', 'w', 'Units', 'inches', 'Position', [1 1 5.8 4.4]);
if isprop(fig0, 'Theme'), fig0.Theme = 'light'; end
tiledlayout(2, 1, 'TileSpacing', 'compact', 'Padding', 'compact');

nexttile;
plot(t(idx)*1e3, x(idx), '--o', 'Color', [0.45 0.45 0.45], ...
     'LineWidth', 1.0, 'MarkerSize', 4, 'MarkerFaceColor', 'w'); hold on;
stairs(t(idx)*1e3, q(idx), 'k-', 'LineWidth', 1.3);
box on; grid on;
set(gca, 'Color', 'w', 'XColor', 'k', 'YColor', 'k', 'GridColor', [0.35 0.35 0.35], ...
         'FontName', 'Times New Roman', 'FontSize', 10, 'LineWidth', 0.8, 'GridLineStyle', ':', 'GridAlpha', 0.4);
ylim([0 4.1]);
ylabel('Voltage [V]', 'FontSize', 11);
lgd = legend('Sampled Input x[n]', 'Quantized Output x_q[n]', 'Location', 'northeast');
set(lgd, 'Color', 'w', 'TextColor', 'k', 'EdgeColor', 'k');

nexttile;
err_mV = (x(idx) - q(idx)) * 1e3;
plot(t(idx)*1e3, err_mV, 'k-o', 'LineWidth', 1.1, 'MarkerSize', 4, 'MarkerFaceColor', 'k'); hold on;
yline( Delta/2*1e3, 'k--', 'LineWidth', 1.0);
yline(-Delta/2*1e3, 'k--', 'LineWidth', 1.0);
box on; grid on;
set(gca, 'Color', 'w', 'XColor', 'k', 'YColor', 'k', 'GridColor', [0.35 0.35 0.35], ...
         'FontName', 'Times New Roman', 'FontSize', 10, 'LineWidth', 0.8, 'GridLineStyle', ':', 'GridAlpha', 0.4);
ylim([-Delta*1e3, Delta*1e3]);
xlabel('Time, t [ms]', 'FontSize', 11);
ylabel('Quant. Error [mV]', 'FontSize', 11);
text(0.05,  Delta/2*1e3 + 1.5, '+\Delta/2 (+6.45 mV)', 'FontName', 'Times New Roman', 'FontSize', 9, 'Color', 'k');
text(0.05, -Delta/2*1e3 - 2.2, '-\Delta/2 (-6.45 mV)', 'FontName', 'Times New Roman', 'FontSize', 9, 'Color', 'k');

exportgraphics(fig0, fullfile('figures', 'FIG0.tif'), 'Resolution', 600, 'BackgroundColor', 'w');