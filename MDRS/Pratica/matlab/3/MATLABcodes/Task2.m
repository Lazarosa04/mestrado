%% 2.a
clear;
clc;
load('InputData.mat');

nNodes = size(Nodes, 1);
nFlows = size(T, 1);

% Generate all routing paths for every flow.
sP = cell(1, nFlows);
nSP = zeros(1, nFlows);
for f = 1:nFlows
    [sP{f}, pathCosts] = kShortestPath(L, T(f,1), T(f,2), inf);
    nSP(f) = length(pathCosts);
end

% Calculate the all-shortest-path solution from section 1.b for comparison.
shortestSolution = ones(1, nFlows);
shortestLoads = calcLinkLoads(nNodes, Links, T, sP, shortestSolution);
shortestWorstLoad = max(max(shortestLoads(:,3:4)));

% Run Algorithm A with all candidate paths and a 10-second limit.
timeLimit = 10;
[bestSol, noCycles, averageWorstLoad, bestTime] = ...
    RandomAlg(nNodes, Links, T, sP, nSP, timeLimit);

bestLoads = calcLinkLoads(nNodes, Links, T, sP, bestSol);
bestWorstLoad = max(max(bestLoads(:,3:4)));
bestAverageLoad = mean(mean(bestLoads(:,3:4)));

fprintf('Algorithm A best solution:\n');
fprintf('Worst link load = %.2f Gbps\n', bestWorstLoad);
fprintf('Average link load = %.2f Gbps\n', bestAverageLoad);
fprintf('Number of iterations = %d\n', noCycles);
fprintf('Average worst link load over all iterations = %.2f Gbps\n', ...
    averageWorstLoad);
fprintf('Time when the best solution was found = %.2f seconds\n', bestTime);

fprintf('\nComparison with section 1.b:\n');
fprintf('Shortest-path solution worst link load = %.2f Gbps\n', ...
    shortestWorstLoad);
fprintf('Algorithm A worst link load = %.2f Gbps\n', bestWorstLoad);
fprintf('Change (Algorithm A - section 1.b) = %.2f Gbps\n', ...
    bestWorstLoad - shortestWorstLoad);