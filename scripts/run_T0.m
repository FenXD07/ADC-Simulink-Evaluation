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
hws = reset_adc(mdl);
[t, x, q, code] = sampling_adc(mdl, hws, 0);

Delta = 3.3 / 256;
assert(max(abs(x - q)) <= Delta/2 + 1e-10, 'Fail: error > Delta/2');
assert(min(code) >= 0 && max(code) <= 255, 'Fail: code out of range');
fprintf('PASS T0: MaxErr = %.6f V <= Delta/2 = %.6f V\n', max(abs(x - q)), Delta/2);

save(fullfile(dataDir, 'data_T0.mat'), 't', 'x', 'q', 'code', 'Delta');