% 扫描 II 层与 IV 层厚度，辅助寻找满足皮肤温度约束的较薄方案。
clear; clc;

baseLayers = defaultClothingLayersForScan();
options = struct('TEnv', 75, 'TCore', 37, 'hEnv', 15, 'hSkin', 8, ...
    'tEnd', 90 * 60, 'dt', 2, 'TInitial', 37);

layerIIThickness = (2:1:25) * 1e-3;
layerIVThickness = (1:1:10) * 1e-3;
maxSkinTemperature = zeros(numel(layerIIThickness), numel(layerIVThickness));

for i = 1:numel(layerIIThickness)
    for j = 1:numel(layerIVThickness)
        layers = baseLayers;
        layers(2).thickness = layerIIThickness(i);
        layers(2).nCells = max(4, round(layerIIThickness(i) / 2e-4));
        layers(4).thickness = layerIVThickness(j);
        layers(4).nCells = max(4, round(layerIVThickness(j) / 2e-4));
        result = simulateClothingHeat1D(layers, options);
        maxSkinTemperature(i, j) = max(result.skinTemperature);
    end
end

[bestTemperature, linearIndex] = min(maxSkinTemperature, [], 'all');
[bestI, bestJ] = ind2sub(size(maxSkinTemperature), linearIndex);
fprintf('扫描范围内最低峰值皮肤温度：%.2f °C\n', bestTemperature);
fprintf('对应 II 层厚度：%.1f mm，IV 层厚度：%.1f mm\n', ...
    layerIIThickness(bestI) * 1000, layerIVThickness(bestJ) * 1000);

figure('Name', 'Thickness scan');
imagesc(layerIVThickness * 1000, layerIIThickness * 1000, maxSkinTemperature);
set(gca, 'YDir', 'normal');
colorbar;
xlabel('IV 空气层厚度 / mm');
ylabel('II 层厚度 / mm');
title('90 分钟内皮肤外侧最高温度 / °C');

function layers = defaultClothingLayersForScan()
layers = struct( ...
    'name', {'I 层', 'II 层', 'III 层', 'IV 空气层'}, ...
    'thickness', {0.0006, 0.0060, 0.0036, 0.0050}, ...
    'k', {0.082, 0.037, 0.045, 0.026}, ...
    'rho', {300, 862, 74.2, 1.18}, ...
    'c', {1377, 2100, 1726, 1005}, ...
    'nCells', {3, 30, 18, 25});
end
