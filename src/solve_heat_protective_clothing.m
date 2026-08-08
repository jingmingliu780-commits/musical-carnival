% 一维热传导模型：高温作业专用服温度分布求解
% 将此处参数替换为题目附件 1 中给出的材料参数即可复现实验计算。
clear; clc; close all;

layers = defaultClothingLayers();
options = struct( ...
    'TEnv', 75, ...          % 环境温度，单位：摄氏度
    'TCore', 37, ...         % 人体核心等效温度，单位：摄氏度
    'hEnv', 15, ...          % 外表面对流换热系数，W/(m^2 K)
    'hSkin', 8, ...          % 皮肤侧等效换热系数，W/(m^2 K)
    'tEnd', 90 * 60, ...     % 工作时间，单位：秒
    'dt', 1, ...             % 时间步长，单位：秒
    'TInitial', 37);         % 初始温度，单位：摄氏度

result = simulateClothingHeat1D(layers, options);

fprintf('90 分钟时皮肤外侧温度：%.2f °C\n', result.skinTemperature(end));
fprintf('皮肤外侧最高温度：%.2f °C\n', max(result.skinTemperature));

figure('Name', 'Skin temperature history');
plot(result.time / 60, result.skinTemperature, 'LineWidth', 1.8);
grid on;
xlabel('时间 / min');
ylabel('皮肤外侧温度 / °C');
title('皮肤外侧温度随时间变化');

figure('Name', 'Final temperature distribution');
plot(result.x * 1000, result.temperature(end, :), 'LineWidth', 1.8);
grid on;
xlabel('距服装外表面距离 / mm');
ylabel('温度 / °C');
title('90 分钟时服装内温度分布');

for i = 1:numel(result.interfaces) - 1
    xline(result.interfaces(i) * 1000, '--', layers(i).name);
end

function layers = defaultClothingLayers()
% 示例参数用于保证代码可直接运行；建模竞赛作答时应替换为附件真实参数。
layers = struct( ...
    'name', {'I 层', 'II 层', 'III 层', 'IV 空气层'}, ...
    'thickness', {0.0006, 0.0060, 0.0036, 0.0050}, ...
    'k', {0.082, 0.037, 0.045, 0.026}, ...
    'rho', {300, 862, 74.2, 1.18}, ...
    'c', {1377, 2100, 1726, 1005}, ...
    'nCells', {3, 30, 18, 25});
end
