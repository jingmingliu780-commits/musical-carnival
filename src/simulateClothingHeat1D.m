function result = simulateClothingHeat1D(layers, options)
%SIMULATECLOTHINGHEAT1D Solve transient 1-D heat conduction in multilayer clothing.
%   RESULT = SIMULATECLOTHINGHEAT1D(LAYERS, OPTIONS) computes the
%   temperature distribution from the hot environment side to the skin side
%   using a finite-volume spatial discretisation and backward Euler time
%   integration.
%
%   Required LAYERS fields: name, thickness, k, rho, c, nCells.
%   Required OPTIONS fields: TEnv, TCore, hEnv, hSkin, tEnd, dt, TInitial.

arguments
    layers (1,:) struct
    options.TEnv (1,1) double = 75
    options.TCore (1,1) double = 37
    options.hEnv (1,1) double = 15
    options.hSkin (1,1) double = 8
    options.tEnd (1,1) double = 90 * 60
    options.dt (1,1) double = 1
    options.TInitial (1,1) double = 37
end

[x, dx, k, rho, c, layerId, interfaces] = buildGrid(layers);
n = numel(x);
steps = round(options.tEnd / options.dt);
time = (0:steps)' * options.dt;

capacity = rho .* c .* dx;
conductance = zeros(n - 1, 1);
for j = 1:n-1
    resistance = dx(j) / (2 * k(j)) + dx(j + 1) / (2 * k(j + 1));
    conductance(j) = 1 / resistance;
end

temperature = zeros(steps + 1, n);
temperature(1, :) = options.TInitial;

leftBoundaryConductance = options.hEnv;
rightBoundaryConductance = options.hSkin;

mainDiagonal = capacity / options.dt;
lowerDiagonal = zeros(n, 1);
upperDiagonal = zeros(n, 1);

for j = 1:n
    if j > 1
        lowerDiagonal(j) = -conductance(j - 1);
        mainDiagonal(j) = mainDiagonal(j) + conductance(j - 1);
    end
    if j < n
        upperDiagonal(j) = -conductance(j);
        mainDiagonal(j) = mainDiagonal(j) + conductance(j);
    end
end

mainDiagonal(1) = mainDiagonal(1) + leftBoundaryConductance;
mainDiagonal(end) = mainDiagonal(end) + rightBoundaryConductance;
A = spdiags([lowerDiagonal mainDiagonal upperDiagonal], -1:1, n, n);

for step = 1:steps
    rhs = capacity / options.dt .* temperature(step, :)';
    rhs(1) = rhs(1) + leftBoundaryConductance * options.TEnv;
    rhs(end) = rhs(end) + rightBoundaryConductance * options.TCore;
    temperature(step + 1, :) = (A \ rhs)';
end

result.time = time;
result.x = x;
result.dx = dx;
result.temperature = temperature;
result.skinTemperature = temperature(:, end);
result.layerId = layerId;
result.interfaces = interfaces;
result.layers = layers;
result.options = options;
end

function [x, dx, k, rho, c, layerId, interfaces] = buildGrid(layers)
totalCells = sum([layers.nCells]);
x = zeros(totalCells, 1);
dx = zeros(totalCells, 1);
k = zeros(totalCells, 1);
rho = zeros(totalCells, 1);
c = zeros(totalCells, 1);
layerId = zeros(totalCells, 1);
interfaces = zeros(numel(layers), 1);

cursor = 0;
cellStart = 1;
for i = 1:numel(layers)
    localDx = layers(i).thickness / layers(i).nCells;
    ids = cellStart:(cellStart + layers(i).nCells - 1);
    dx(ids) = localDx;
    x(ids) = cursor + ((1:layers(i).nCells)' - 0.5) * localDx;
    k(ids) = layers(i).k;
    rho(ids) = layers(i).rho;
    c(ids) = layers(i).c;
    layerId(ids) = i;
    cursor = cursor + layers(i).thickness;
    interfaces(i) = cursor;
    cellStart = ids(end) + 1;
end
end
