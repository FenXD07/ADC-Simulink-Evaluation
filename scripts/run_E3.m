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
T_E3 = table();

for A = [0.05 0.15 0.40 0.80 1.20 1.50 1.65 1.80 2.00 2.30]
    hws = reset_adc(mdl);
    hws.assignin('f1', 970);
    hws.assignin('noisePower', 1e-9);
    hws.assignin('Amp1', A);

    [t, x, q, code] = sampling_adc(mdl, hws, 0);
    x_sach = 1.65 + A * sin(2*pi*970*t);

    FS_pct   = 100 * (A / 1.65);
    SINAD    = 10*log10(var(x_sach) / mean((x_sach - q).^2));
    ENOB     = (SINAD - 1.76) / 6.02;
    Clip_pct = 100 * mean(x < 0 | x > 3.3);

    T_E3 = [T_E3; table(A, FS_pct, SINAD, ENOB, Clip_pct, ...
        'VariableNames', {'Amp1_V', 'FS_pct', 'SINAD_dB', 'ENOB_bit', 'Clip_pct'})];

    if abs(A - 0.05) < 1e-6, d_under = struct('t', t, 'q', q, 'code', code); end
    if abs(A - 1.50) < 1e-6, d_opt   = struct('t', t, 'q', q, 'code', code); end
    if abs(A - 2.00) < 1e-6, d_clip  = struct('t', t, 'q', q, 'code', code); end
end

disp(T_E3);
writetable(T_E3, fullfile(dataDir, 'data_E3.csv'));
save(fullfile(dataDir, 'data_E3_wave.mat'), 'd_under', 'd_opt', 'd_clip');
reset_adc(mdl);