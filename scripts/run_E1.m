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

% E1a
hws = reset_adc(mdl);
hws.assignin('N', 12); hws.assignin('fs', 1000); hws.assignin('f1', 100); hws.assignin('Amp1', 1.0);
[E1a_clean.t, ~, E1a_clean.q] = sampling_adc(mdl, hws, 0);
hws.assignin('f2', 800); hws.assignin('Amp2', 0.4);
[E1a_800.t, ~, E1a_800.q] = sampling_adc(mdl, hws, 0);

% E1b: fs = 2*f1 = 2000 Hz (phi=0 vs phi=pi/2)
hws = reset_adc(mdl);
hws.assignin('N', 12); hws.assignin('fs', 2000); hws.assignin('K_samples', 200);
hws.assignin('phi1', 0);
[E1b_phi0.t, ~, E1b_phi0.q] = sampling_adc(mdl, hws, 0);
hws.assignin('phi1', pi/2);
[E1b_phi90.t, ~, E1b_phi90.q] = sampling_adc(mdl, hws, 0);

% E1c
hws = reset_adc(mdl);
hws.assignin('N', 8); hws.assignin('fs', 10000); hws.assignin('f1', 1000);
[E1c_sync.t, ~, E1c_sync.q] = sampling_adc(mdl, hws, 0);
hws.assignin('f1', 970);
[E1c_non.t, ~, E1c_non.q] = sampling_adc(mdl, hws, 0);

save(fullfile(dataDir, 'data_E1.mat'), 'E1a_clean', 'E1a_800', 'E1b_phi0', 'E1b_phi90', 'E1c_sync', 'E1c_non');
reset_adc(mdl);
disp('Saved data/data_E1.mat');