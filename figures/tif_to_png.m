clear; clc;

srcDir = fullfile(pwd, 'figures');
outDir = fullfile(srcDir, 'png');
if ~exist(outDir, 'dir'), mkdir(outDir); end

files = dir(fullfile(srcDir, '*.tif'));
if isempty(files)
    error('Khong tim thay file .tif nao trong thu muc figures/');
end

for k = 1:numel(files)
    inPath = fullfile(srcDir, files(k).name);
    [~, baseName, ~] = fileparts(files(k).name);
    outPath = fullfile(outDir, [baseName '.png']);

    [img, map] = imread(inPath);
    if ~isempty(map)
        img = ind2rgb(img, map);
    elseif size(img, 3) == 4
        img = img(:, :, 1:3);
    end

    imwrite(img, outPath);
    fprintf('Da tao: figures/png/%s.png\n', baseName);
end