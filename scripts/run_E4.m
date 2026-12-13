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
T_E4 = table();

cauhinh = { ...
    'Bypass',            0, 200, 1000, 1100; ...
    'Strict (fc=120)',   1, 120, 1000, 1100; ...
    'Moderate (fc=200)', 1, 200, 1000, 1100; ...
    'Oversamp (2.5k)',   1, 250, 2500, 2750};

waves = struct();
for i = 1:size(cauhinh, 1)
    hws = reset_adc(mdl);
    hws.assignin('N', 12);
    hws.assignin('Amp1', 0.8); hws.assignin('f1', 100);
    hws.assignin('Amp2', 0.4); hws.assignin('f2', 800);
    hws.assignin('filterOn',  cauhinh{i,2});
    hws.assignin('fc',        cauhinh{i,3});
    hws.assignin('fs',        cauhinh{i,4});
    hws.assignin('K_samples', cauhinh{i,5});

    [t, ~, q, ~] = sampling_adc(mdl, hws, 0.1);
    M = length(t);
    q_ac   = q - mean(q);
    ref_ac = 0.8 * sin(2*pi*100*t);

    C_q   = (2/M) * sum(q_ac   .* exp(-1j*2*pi*100*t));
    C_ref = (2/M) * sum(ref_ac .* exp(-1j*2*pi*100*t));
    Amp_100Hz = abs(C_q);
    dphi = angle(C_ref) - angle(C_q);
    Lag_deg = rad2deg(atan2(sin(dphi), cos(dphi)));

    fs_now = cauhinh{i,4};
    f_alias = abs(mod(800 + fs_now/2, fs_now) - fs_now/2);
    Amp_Alias = abs((2/M) * sum(q_ac .* exp(-1j*2*pi*f_alias*t)));

    T_E4 = [T_E4; table(string(cauhinh{i,1}), fs_now, cauhinh{i,3}, Amp_100Hz, Lag_deg, f_alias, Amp_Alias, ...
        'VariableNames', {'Mode', 'fs_Hz', 'fc_Hz', 'Amp_100Hz_V', 'PhaseLag_deg', 'Alias_Hz', 'Alias_V'})];
    waves.(sprintf('m%d', i)) = struct('t', t, 'q', q);
end

disp(T_E4);
writetable(T_E4, fullfile(dataDir, 'data_E4.csv'));
save(fullfile(dataDir, 'data_E4_wave.mat'), 'waves');
reset_adc(mdl);