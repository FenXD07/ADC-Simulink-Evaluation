clear; clc;
if ~exist('figures', 'dir'), mkdir('figures'); end
T = readtable(fullfile('data', 'data_E2.csv'));
clean = T(T.Noise_W == 0, :);
noisy = T(T.Noise_W > 0,  :);

N_ax = clean.N_bit;
SINAD_theory = 6.02 * N_ax + 1.76 + 20*log10(1.2 / 1.65);

fig2 = figure('Color', 'w', 'Units', 'inches', 'Position', [1 1 5.8 3.8]);
if isprop(fig2, 'Theme'), fig2.Theme = 'light'; end

plot(N_ax, SINAD_theory, ':', 'Color', [0.5 0.5 0.5], 'LineWidth', 1.8); hold on;
plot(clean.N_bit, clean.SINAD_dB, 'k-o',  'LineWidth', 1.2, 'MarkerSize', 6, 'MarkerFaceColor', 'k');
plot(noisy.N_bit, noisy.SINAD_dB, 'k--s', 'LineWidth', 1.3, 'MarkerSize', 6, 'MarkerFaceColor', 'w');

box on; grid on;
set(gca, 'Color', 'w', 'XColor', 'k', 'YColor', 'k', 'GridColor', [0.35 0.35 0.35], ...
         'FontName', 'Times New Roman', 'FontSize', 10, ...
         'LineWidth', 0.8, 'GridLineStyle', ':', 'GridAlpha', 0.4);
xticks([4 6 8 10 12]); xlim([3.5 12.5]); ylim([15 80]);
xlabel('ADC Resolution, N [bits]', 'FontSize', 11);
ylabel('SINAD [dB]', 'FontSize', 11);

lgd = legend('Ideal Theory (6.02N + 1.76 dB)', ...
             'Measured (Clean)', ...
             'Measured (10 mV_{RMS} Noise)', ...
             'Location', 'northwest');
set(lgd, 'Color', 'w', 'TextColor', 'k', 'EdgeColor', 'k');

xline(8, ':', 'Color', [0.35 0.35 0.35], 'LineWidth', 1.0, 'HandleVisibility', 'off');
text(8.2, 31, {'Noise-Floor Saturation'; '~38.4 dB (ENOB \approx 6.1 bits)'}, ...
     'FontName', 'Times New Roman', 'FontSize', 9, 'Color', 'k');

exportgraphics(fig2, fullfile('figures', 'FIG2.tif'), 'Resolution', 600, 'BackgroundColor', 'w');