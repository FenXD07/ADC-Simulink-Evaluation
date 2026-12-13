clear; clc;
thisFile = mfilename('fullpath');
if isempty(thisFile)
    if isfile('adc.slx'), rootDir = pwd; else, rootDir = fileparts(pwd); end
else
    rootDir = fileparts(fileparts(thisFile));
end
addpath(rootDir, fullfile(rootDir, 'scripts'));
dataDir = fullfile(rootDir, 'data');
if ~exist(dataDir, 'dir'), mkdir(dataDir); end

mdl = 'adc';
T_E2 = table();

for nhieu = [0, 1e-9]
    for bits = [4 6 8 10 12]
        hws = reset_adc(mdl);
        hws.assignin('f1', 970);
        hws.assignin('noisePower', nhieu);
        hws.assignin('N', bits);

        [t, x, q, ~] = sampling_adc(mdl, hws, 0);
        x_sach = 1.65 + 1.2 * sin(2*pi*970*t);

        Delta  = 3.3 / (2^bits);
        RMSE_q = sqrt(mean((x - q).^2));
        SINAD  = 10*log10(var(x_sach) / mean((x_sach - q).^2));
        ENOB   = (SINAD - 1.76) / 6.02;

        T_E2 = [T_E2; table(nhieu, bits, Delta, RMSE_q, SINAD, ENOB, ...
            'VariableNames', {'Noise_W', 'N_bit', 'Delta_V', 'RMSE_q_V', 'SINAD_dB', 'ENOB_bit'})];
    end
end

disp(T_E2);
writetable(T_E2, fullfile(dataDir, 'data_E2.csv'));
reset_adc(mdl);