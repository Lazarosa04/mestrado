clear;
clc;
load('InputData.mat');
nNodes = size(Nodes, 1);
nFlows = size(T, 1);

%% 3.a
k = 1;
sP = cell(1, nFlows);
nSP = zeros(1, nFlows);
for f = 1:nFlows
    [shortestPath, totalCost] = kShortestPath(L, T(f,1), T(f,2), k);
    sP{f} = shortestPath;
    nSP(f) = length(totalCost);
end

sol = ones(1, nFlows);
Loads = calcLinkLoads(nNodes, Links, T, sP, sol);
sleepingLinks = sum(Loads(:,3:4), 2) == 0;
en = calcEnergy(Loads, L);
worstLinkLoad = max(max(Loads(:,3:4)));
averageLinkLoad = mean(mean(Loads(:,3:4)));

fprintf('Energy consumption = %.2f\n', en);
fprintf('Worst link load = %.2f Gbps\n', worstLinkLoad);
fprintf('Average link load = %.2f Gbps\n', averageLinkLoad);
fprintf('Links in sleeping mode (endpoints):');
for i = find(sleepingLinks)'
    fprintf(' %d-%d,', Links(i,1), Links(i,2));
end
fprintf('\n');

%% 3.c 
k = inf;                
sP = cell(1, nFlows);
nSP = zeros(1, nFlows);
for f = 1:nFlows
    [shortestPath, totalCost] = kShortestPath(L, T(f,1), T(f,2), k);
    sP{f} = shortestPath;
    nSP(f) = length(totalCost);
end

alpha = 1;
timeLimit = 30;
[bSol, noCycles, avEnergy, bTime] = MultiStartHillClimbAlg(nNodes, Links, T, sP, nSP, timeLimit, L, alpha);

if isempty(bSol)
    fprintf('3.c: nenhuma solução admissível encontrada.\n');
else
    Loads = calcLinkLoads(nNodes, Links, T, sP, bSol);
    sleepingLinks = sum(Loads(:,3:4), 2) == 0;
    fprintf('\n--- 3.a (alpha = 1, %d s) ---\n', timeLimit);
    fprintf('Energy consumption = %.2f\n', calcEnergy(Loads, L));
    fprintf('Worst link load = %.2f Gbps\n', max(max(Loads(:,3:4))));
    fprintf('Average link load = %.2f Gbps\n', mean(mean(Loads(:,3:4))));
    fprintf('Number of iterations = %d\n', noCycles);
    fprintf('Time of best solution = %.2f s\n', bTime);
    fprintf('Links in sleeping mode (endpoints):');
    for i = find(sleepingLinks)'
        fprintf(' %d-%d,', Links(i,1), Links(i,2));
    end
    fprintf('\n');
end

%% 3.d
k = 6;
sP = cell(1, nFlows);
nSP = zeros(1, nFlows);
for f = 1:nFlows
    [shortestPath, totalCost] = kShortestPath(L, T(f,1), T(f,2), k);
    sP{f} = shortestPath;
    nSP(f) = length(totalCost);
end

alpha = 1;
timeLimit = 30;
[bSol, noCycles, avEnergy, bTime] = MultiStartHillClimbAlg(nNodes, Links, T, sP, nSP, timeLimit, L, alpha);

if isempty(bSol)
    fprintf('3.d: nenhuma solução admissível encontrada.\n');
else
    Loads = calcLinkLoads(nNodes, Links, T, sP, bSol);
    sleepingLinks = sum(Loads(:,3:4), 2) == 0;
    fprintf('\n--- 3.d (alpha = 1, %d s, até 6 shortest paths) ---\n', timeLimit);
    fprintf('Energy consumption = %.2f\n', calcEnergy(Loads, L));
    fprintf('Worst link load = %.2f Gbps\n', max(max(Loads(:,3:4))));
    fprintf('Average link load = %.2f Gbps\n', mean(mean(Loads(:,3:4))));
    fprintf('Number of iterations = %d\n', noCycles);
    fprintf('Time of best solution = %.2f s\n', bTime);
    fprintf('Links in sleeping mode (endpoints):');
    for i = find(sleepingLinks)'
        fprintf(' %d-%d,', Links(i,1), Links(i,2));
    end
    fprintf('\n');
end

%% 3.e
k = inf;
sP = cell(1, nFlows);
nSP = zeros(1, nFlows);
for f = 1:nFlows
    [shortestPath, totalCost] = kShortestPath(L, T(f,1), T(f,2), k);
    sP{f} = shortestPath;
    nSP(f) = length(totalCost);
end

alpha = 0.7;
timeLimit = 30;
[bSol, noCycles, avEnergy, bTime] = MultiStartHillClimbAlg(nNodes, Links, T, sP, nSP, timeLimit, L, alpha);

if isempty(bSol)
    fprintf('3.e: nenhuma solução admissível encontrada.\n');
else
    Loads = calcLinkLoads(nNodes, Links, T, sP, bSol);
    sleepingLinks = sum(Loads(:,3:4), 2) == 0;
    fprintf('\n--- 3.e (alpha = 0.7, %d s) ---\n', timeLimit);
    fprintf('Energy consumption = %.2f\n', calcEnergy(Loads, L));
    fprintf('Worst link load = %.2f Gbps\n', max(max(Loads(:,3:4))));
    fprintf('Average link load = %.2f Gbps\n', mean(mean(Loads(:,3:4))));
    fprintf('Number of iterations = %d\n', noCycles);
    fprintf('Time of best solution = %.2f s\n', bTime);
    fprintf('Links in sleeping mode (endpoints):');
    for i = find(sleepingLinks)'
        fprintf(' %d-%d,', Links(i,1), Links(i,2));
    end
    fprintf('\n');
end

%% 3.f
k = 6;
sP = cell(1, nFlows);
nSP = zeros(1, nFlows);
for f = 1:nFlows
    [shortestPath, totalCost] = kShortestPath(L, T(f,1), T(f,2), k);
    sP{f} = shortestPath;
    nSP(f) = length(totalCost);
end

alpha = 0.7;
timeLimit = 30;
[bSol, noCycles, avEnergy, bTime] = MultiStartHillClimbAlg(nNodes, Links, T, sP, nSP, timeLimit, L, alpha);

if isempty(bSol)
    fprintf('3.f: nenhuma solução admissível encontrada.\n');
else
    Loads = calcLinkLoads(nNodes, Links, T, sP, bSol);
    sleepingLinks = sum(Loads(:,3:4), 2) == 0;
    fprintf('\n--- 3.f (alpha = 0.7, %d s, até 6 shortest paths) ---\n', timeLimit);
    fprintf('Energy consumption = %.2f\n', calcEnergy(Loads, L));
    fprintf('Worst link load = %.2f Gbps\n', max(max(Loads(:,3:4))));
    fprintf('Average link load = %.2f Gbps\n', mean(mean(Loads(:,3:4))));
    fprintf('Number of iterations = %d\n', noCycles);
    fprintf('Time of best solution = %.2f s\n', bTime);
    fprintf('Links in sleeping mode (endpoints):');
    for i = find(sleepingLinks)'
        fprintf(' %d-%d,', Links(i,1), Links(i,2));
    end
    fprintf('\n');
end


%% calcEnergy
function en = calcEnergy(Loads, L)
    sleepingLinks = sum(Loads(:,3:4), 2) == 0;
    linkLengths = L(sub2ind(size(L), Loads(:,1), Loads(:,2)));
    en = sum(2 * sleepingLinks + (20 + 0.2 * linkLengths) .* ~sleepingLinks);
end

