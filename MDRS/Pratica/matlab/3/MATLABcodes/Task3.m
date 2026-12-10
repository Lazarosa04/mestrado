%% 3.a
clear;
clc;
load('InputData.mat');

nNodes = size(Nodes, 1);
nFlows = size(T, 1);
sP = cell(1, nFlows);

% Route every flow through its shortest-length path.
for f = 1:nFlows
    [shortestPath, ~] = kShortestPath(L, T(f,1), T(f,2), 1);
    sP{f} = shortestPath;
end

sol = ones(1, nFlows);
Loads = calcLinkLoads(nNodes, Links, T, sP, sol);
worstLinkLoad = max(max(Loads(:,3:4)));
averageLinkLoad = mean(mean(Loads(:,3:4)));

totalEnergy = 0;
sleepingLinks = zeros(size(Links, 1), 2);
nSleepingLinks = 0;
for i = 1:size(Links, 1)
    if any(Loads(i,3:4) > 0)
        linkLength = L(Links(i,1), Links(i,2));
        totalEnergy = totalEnergy + 20 + 0.2 * linkLength;
    else
        totalEnergy = totalEnergy + 2;
        nSleepingLinks = nSleepingLinks + 1;
        sleepingLinks(nSleepingLinks,:) = Links(i,1:2);
    end
end
sleepingLinks = sleepingLinks(1:nSleepingLinks,:);

fprintf('Energy consumption = %.2f\n', totalEnergy);
fprintf('Worst link load = %.2f\n', worstLinkLoad);
fprintf('Average link load = %.2f\n', averageLinkLoad);
fprintf('Links in sleeping mode:');
for i = 1:size(sleepingLinks, 1)
    fprintf(' {%d-%d}', sleepingLinks(i,1), sleepingLinks(i,2));
end
fprintf('\n');

%% 3.c
alpha = 1;
timeLimit = 30;
sP = cell(1, nFlows);
nSP = zeros(1, nFlows);
for f = 1:nFlows
    [sP{f}, pathCosts] = kShortestPath(L, T(f,1), T(f,2), inf);
    nSP(f) = length(pathCosts);
end

[bestSol,noCycles,~,bestTime,bestEnergy] = ...
    MultiStartHillClimbAlg(nNodes,Links,T,sP,nSP,timeLimit,L,C,alpha);
bestLoads = calcLinkLoads(nNodes,Links,T,sP,bestSol);
bestWorstLoad = max(max(bestLoads(:,3:4)));
bestAverageLoad = mean(mean(bestLoads(:,3:4)));

sleepingLinks = zeros(size(Links, 1), 2);
nSleepingLinks = 0;
for i = 1:size(Links, 1)
    if all(bestLoads(i,3:4) == 0)
        nSleepingLinks = nSleepingLinks + 1;
        sleepingLinks(nSleepingLinks,:) = Links(i,1:2);
    end
end
sleepingLinks = sleepingLinks(1:nSleepingLinks,:);

fprintf('\n3.c - Multi Start Hill Climbing (alpha = %.1f, all paths):\n', alpha);
fprintf('Energy consumption of the best solution = %.2f\n', bestEnergy);
fprintf('Worst link load of the best solution = %.2f Gbps\n', bestWorstLoad);
fprintf('Average link load of the best solution = %.2f Gbps\n', bestAverageLoad);
fprintf('Number of algorithm iterations = %d\n', noCycles);
fprintf('Running time of the best solution = %.2f sec\n', bestTime);
fprintf('Links in sleeping mode:');
for i = 1:size(sleepingLinks, 1)
    fprintf(' {%d-%d}', sleepingLinks(i,1), sleepingLinks(i,2));
end
fprintf('\n');

%% 3.d
alpha = 1;
timeLimit = 30;
sP6 = cell(1, nFlows);
nSP6 = zeros(1, nFlows);
for f = 1:nFlows
    [sP6{f}, pathCosts] = kShortestPath(L, T(f,1), T(f,2), 6);
    nSP6(f) = length(pathCosts);
end

[bestSol6,noCycles6,~,bestTime6,bestEnergy6] = ...
    MultiStartHillClimbAlg(nNodes,Links,T,sP6,nSP6,timeLimit,L,C,alpha);
bestLoads6 = calcLinkLoads(nNodes,Links,T,sP6,bestSol6);
bestWorstLoad6 = max(max(bestLoads6(:,3:4)));
bestAverageLoad6 = mean(mean(bestLoads6(:,3:4)));

sleepingLinks6 = zeros(size(Links, 1), 2);
nSleepingLinks6 = 0;
for i = 1:size(Links, 1)
    if all(bestLoads6(i,3:4) == 0)
        nSleepingLinks6 = nSleepingLinks6 + 1;
        sleepingLinks6(nSleepingLinks6,:) = Links(i,1:2);
    end
end
sleepingLinks6 = sleepingLinks6(1:nSleepingLinks6,:);

fprintf('\n3.d - Multi Start Hill Climbing (alpha = %.1f, 6 paths):\n', alpha);
fprintf('Energy consumption of the best solution = %.2f\n', bestEnergy6);
fprintf('Worst link load of the best solution = %.2f Gbps\n', bestWorstLoad6);
fprintf('Average link load of the best solution = %.2f Gbps\n', bestAverageLoad6);
fprintf('Number of algorithm iterations = %d\n', noCycles6);
fprintf('Running time of the best solution = %.2f sec\n', bestTime6);
fprintf('Links in sleeping mode:');
for i = 1:size(sleepingLinks6, 1)
    fprintf(' {%d-%d}', sleepingLinks6(i,1), sleepingLinks6(i,2));
end
fprintf('\n');


%% 3.e
alpha = 0.7;
timeLimit = 30;
sP = cell(1, nFlows);
nSP = zeros(1, nFlows);
for f = 1:nFlows
    [sP{f}, pathCosts] = kShortestPath(L, T(f,1), T(f,2), inf);
    nSP(f) = length(pathCosts);
end

[bestSol,noCycles,~,bestTime,bestEnergy] = ...
    MultiStartHillClimbAlg(nNodes,Links,T,sP,nSP,timeLimit,L,C,alpha);
bestLoads = calcLinkLoads(nNodes,Links,T,sP,bestSol);
bestWorstLoad = max(max(bestLoads(:,3:4)));
bestAverageLoad = mean(mean(bestLoads(:,3:4)));

sleepingLinks = zeros(size(Links, 1), 2);
nSleepingLinks = 0;
for i = 1:size(Links, 1)
    if all(bestLoads(i,3:4) == 0)
        nSleepingLinks = nSleepingLinks + 1;
        sleepingLinks(nSleepingLinks,:) = Links(i,1:2);
    end
end
sleepingLinks = sleepingLinks(1:nSleepingLinks,:);

fprintf('\n3.e - Multi Start Hill Climbing (alpha = %.1f, all paths):\n', alpha);
fprintf('Energy consumption of the best solution = %.2f\n', bestEnergy);
fprintf('Worst link load of the best solution = %.2f Gbps\n', bestWorstLoad);
fprintf('Average link load of the best solution = %.2f Gbps\n', bestAverageLoad);
fprintf('Number of algorithm iterations = %d\n', noCycles);
fprintf('Running time of the best solution = %.2f sec\n', bestTime);
fprintf('Links in sleeping mode:');
for i = 1:size(sleepingLinks, 1)
    fprintf(' {%d-%d}', sleepingLinks(i,1), sleepingLinks(i,2));
end
fprintf('\n');



%% 3.f
alpha = 0.7;
timeLimit = 30;
sP6 = cell(1, nFlows);
nSP6 = zeros(1, nFlows);
for f = 1:nFlows
    [sP6{f}, pathCosts] = kShortestPath(L, T(f,1), T(f,2), 6);
    nSP6(f) = length(pathCosts);
end

[bestSol6,noCycles6,~,bestTime6,bestEnergy6] = ...
    MultiStartHillClimbAlg(nNodes,Links,T,sP6,nSP6,timeLimit,L,C,alpha);
bestLoads6 = calcLinkLoads(nNodes,Links,T,sP6,bestSol6);
bestWorstLoad6 = max(max(bestLoads6(:,3:4)));
bestAverageLoad6 = mean(mean(bestLoads6(:,3:4)));

sleepingLinks6 = zeros(size(Links, 1), 2);
nSleepingLinks6 = 0;
for i = 1:size(Links, 1)
    if all(bestLoads6(i,3:4) == 0)
        nSleepingLinks6 = nSleepingLinks6 + 1;
        sleepingLinks6(nSleepingLinks6,:) = Links(i,1:2);
    end
end
sleepingLinks6 = sleepingLinks6(1:nSleepingLinks6,:);

fprintf('\n3.f - Multi Start Hill Climbing (alpha = %.1f, 6 paths):\n', alpha);
fprintf('Energy consumption of the best solution = %.2f\n', bestEnergy6);
fprintf('Worst link load of the best solution = %.2f Gbps\n', bestWorstLoad6);
fprintf('Average link load of the best solution = %.2f Gbps\n', bestAverageLoad6);
fprintf('Number of algorithm iterations = %d\n', noCycles6);
fprintf('Running time of the best solution = %.2f sec\n', bestTime6);
fprintf('Links in sleeping mode:');
for i = 1:size(sleepingLinks6, 1)
    fprintf(' {%d-%d}', sleepingLinks6(i,1), sleepingLinks6(i,2));
end
fprintf('\n');
