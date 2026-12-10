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
fprintf('Running time of the best solution = %.2f seconds\n', bestTime);

fprintf('\nComparison with section 1.b:\n');
fprintf('Shortest-path solution worst link load = %.2f Gbps\n', ...
    shortestWorstLoad);
fprintf('Algorithm A worst link load = %.2f Gbps\n', bestWorstLoad);
fprintf('Change (Algorithm A - section 1.b) = %.2f Gbps\n', ...
    bestWorstLoad - shortestWorstLoad);

%% 2.b
% Generate the 6 shortest routing paths for every flow.
sP6 = cell(1, nFlows);
nSP6 = zeros(1, nFlows);
for f = 1:nFlows
    [paths, pathCosts] = kShortestPath(L, T(f,1), T(f,2), 6);
    sP6{f} = paths;
    nSP6(f) = length(pathCosts);
end

% Run Algorithm A with only the 6 candidate paths and a 10-second limit.
timeLimit = 10;
[bestSol6, noCycles6, averageWorstLoad6, bestTime6] = ...
    RandomAlg(nNodes, Links, T, sP6, nSP6, timeLimit);

bestLoads6 = calcLinkLoads(nNodes, Links, T, sP6, bestSol6);
bestWorstLoad6 = max(max(bestLoads6(:,3:4)));
bestAverageLoad6 = mean(mean(bestLoads6(:,3:4)));

fprintf('\n2.b - Random algorithm (6 candidate paths):\n');
fprintf('Worst link load of the best solution = %.2f Gbps\n', bestWorstLoad6);
fprintf('Average link load of the best solution = %.2f Gbps\n', bestAverageLoad6);
fprintf('Number of algorithm iterations = %d\n', noCycles6);
fprintf('Avg. worst link load among all solutions = %.2f Gbps\n', averageWorstLoad6);
fprintf('Running time of the best solution = %.2f sec\n', bestTime6);

fprintf('\nComparison with Algorithm A using all candidate paths:\n');
fprintf('All paths: worst = %.2f Gbps, average = %.2f Gbps\n', ...
    bestWorstLoad, bestAverageLoad);
fprintf('Six paths: worst = %.2f Gbps, average = %.2f Gbps\n', ...
    bestWorstLoad6, bestAverageLoad6);


%% 2.c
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

% Run Algorithm B with all candidate paths and a 10-second limit.
timeLimit = 10;
[bestSol, noCycles, averageWorstLoad, bestTime] = ...
    GreedyRandomAlg(nNodes, Links, T, sP, nSP, timeLimit);

bestLoads = calcLinkLoads(nNodes, Links, T, sP, bestSol);
bestWorstLoad = max(max(bestLoads(:,3:4)));
bestAverageLoad = mean(mean(bestLoads(:,3:4)));

fprintf('Greedy Randomized algorithm (all candidate paths):\n');
fprintf('Worst link load = %.2f Gbps\n', bestWorstLoad);
fprintf('Average link load = %.2f Gbps\n', bestAverageLoad);
fprintf('Number of iterations = %d\n', noCycles);
fprintf('Average worst link load over all iterations = %.2f Gbps\n', ...
    averageWorstLoad);
fprintf('Running time of the best solution = %.2f seconds\n', bestTime);

fprintf('\nComparison with section 1.b:\n');
fprintf('Shortest-path solution worst link load = %.2f Gbps\n', ...
    shortestWorstLoad);
fprintf('Algorithm A worst link load = %.2f Gbps\n', bestWorstLoad);
fprintf('Change (Algorithm A - section 1.b) = %.2f Gbps\n', ...
    bestWorstLoad - shortestWorstLoad);




%% 2.b
% Generate the 6 shortest routing paths for every flow.
sP6 = cell(1, nFlows);
nSP6 = zeros(1, nFlows);
for f = 1:nFlows
    [paths, pathCosts] = kShortestPath(L, T(f,1), T(f,2), 6);
    sP6{f} = paths;
    nSP6(f) = length(pathCosts);
end

% Run Algorithm A with only the 6 candidate paths and a 10-second limit.
timeLimit = 10;
[bestSol6, noCycles6, averageWorstLoad6, bestTime6] = ...
    GreedyRandomAlg(nNodes, Links, T, sP6, nSP6, timeLimit);

bestLoads6 = calcLinkLoads(nNodes, Links, T, sP6, bestSol6);
bestWorstLoad6 = max(max(bestLoads6(:,3:4)));
bestAverageLoad6 = mean(mean(bestLoads6(:,3:4)));

fprintf('\n2.b - Random algorithm (6 candidate paths):\n');
fprintf('Worst link load of the best solution = %.2f Gbps\n', bestWorstLoad6);
fprintf('Average link load of the best solution = %.2f Gbps\n', bestAverageLoad6);
fprintf('Number of algorithm iterations = %d\n', noCycles6);
fprintf('Avg. worst link load among all solutions = %.2f Gbps\n', averageWorstLoad6);
fprintf('Running time of the best solution = %.2f sec\n', bestTime6);

fprintf('\nComparison with Algorithm A using all candidate paths:\n');
fprintf('All paths: worst = %.2f Gbps, average = %.2f Gbps\n', ...
    bestWorstLoad, bestAverageLoad);
fprintf('Six paths: worst = %.2f Gbps, average = %.2f Gbps\n', ...
    bestWorstLoad6, bestAverageLoad6);


%% 2.e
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
    HillClimbAlg(nNodes, Links, T, sP, nSP, timeLimit);

bestLoads = calcLinkLoads(nNodes, Links, T, sP, bestSol);
bestWorstLoad = max(max(bestLoads(:,3:4)));
bestAverageLoad = mean(mean(bestLoads(:,3:4)));

fprintf('Algorithm A best solution:\n');
fprintf('Worst link load = %.2f Gbps\n', bestWorstLoad);
fprintf('Average link load = %.2f Gbps\n', bestAverageLoad);
fprintf('Number of iterations = %d\n', noCycles);
fprintf('Average worst link load over all iterations = %.2f Gbps\n', ...
    averageWorstLoad);
fprintf('Running time of the best solution = %.2f seconds\n', bestTime);

fprintf('\nComparison with section 1.b:\n');
fprintf('Shortest-path solution worst link load = %.2f Gbps\n', ...
    shortestWorstLoad);
fprintf('Algorithm A worst link load = %.2f Gbps\n', bestWorstLoad);
fprintf('Change (Algorithm A - section 1.b) = %.2f Gbps\n', ...
    bestWorstLoad - shortestWorstLoad);

%% 2.f
% Generate the 6 shortest routing paths for every flow.
sP6 = cell(1, nFlows);
nSP6 = zeros(1, nFlows);
for f = 1:nFlows
    [paths, pathCosts] = kShortestPath(L, T(f,1), T(f,2), 6);
    sP6{f} = paths;
    nSP6(f) = length(pathCosts);
end

% Run Algorithm A with only the 6 candidate paths and a 10-second limit.
timeLimit = 10;
[bestSol6, noCycles6, averageWorstLoad6, bestTime6] = ...
    HillClimbAlg(nNodes, Links, T, sP6, nSP6, timeLimit);

bestLoads6 = calcLinkLoads(nNodes, Links, T, sP6, bestSol6);
bestWorstLoad6 = max(max(bestLoads6(:,3:4)));
bestAverageLoad6 = mean(mean(bestLoads6(:,3:4)));

fprintf('\n2.b - Random algorithm (6 candidate paths):\n');
fprintf('Worst link load of the best solution = %.2f Gbps\n', bestWorstLoad6);
fprintf('Average link load of the best solution = %.2f Gbps\n', bestAverageLoad6);
fprintf('Number of algorithm iterations = %d\n', noCycles6);
fprintf('Avg. worst link load among all solutions = %.2f Gbps\n', averageWorstLoad6);
fprintf('Running time of the best solution = %.2f sec\n', bestTime6);

fprintf('\nComparison with Algorithm A using all candidate paths:\n');
fprintf('All paths: worst = %.2f Gbps, average = %.2f Gbps\n', ...
    bestWorstLoad, bestAverageLoad);
fprintf('Six paths: worst = %.2f Gbps, average = %.2f Gbps\n', ...
    bestWorstLoad6, bestAverageLoad6);