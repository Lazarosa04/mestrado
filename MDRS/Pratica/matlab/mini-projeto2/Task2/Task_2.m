%% Mini-Project 2 - Task 2

clear;
clc;

scriptDir = fileparts(mfilename('fullpath'));
projectDir = fileparts(scriptDir);
matlabCodesDir = fullfile(projectDir, 'MATLABcodes');
addpath(matlabCodesDir);

load(fullfile(projectDir, 'InputDataProject2.mat'), ...
    'Nodes', 'Links', 'L', 'T1', 'T2');

nNodes = size(Nodes, 1);
MTTR = 12;
CC = 220;
MTBF = (CC * 365 * 24) ./ L;
linkAvailability = MTBF ./ (MTBF + MTTR);
linkAvailability(isnan(linkAvailability)) = 1;
linkAvailability(~isfinite(L)) = 1;

kValues = [6 12 20];
timeLimit = 60;
results = cell(numel(kValues),1);

for kIndex = 1:numel(kValues)
    k = kValues(kIndex);
    fprintf('\n====================================================\n');
    fprintf('Task 2: k = %d candidate paths/pairs, time limit = %d s\n', ...
        k, timeLimit);
    fprintf('Generating candidate paths...\n');

    [sP1,nSP1] = generateService1Paths(L,T1,k);
    [sP2,nSP2] = generateService2Pairs(L,T2,k);

    [bestSol1,bestSol2,noCycles,bestTime,bestEnergy] = ...
        MultiStartHillClimbingEnergy(nNodes,Links,T1,T2,L, ...
        sP1,nSP1,sP2,nSP2,timeLimit);

    result = reportBestSolution(k,nNodes,Links,T1,T2,L, ...
        linkAvailability,sP1,sP2,bestSol1,bestSol2, ...
        noCycles,bestTime,bestEnergy);
    results{kIndex} = result;
end

%% 2.d - Impact of candidate path/pair count
fprintf('\n====================================================\n');
fprintf('Task 2.d - Comparison of candidate set sizes\n');
fprintf(' k   Energy    Investment   Worst load   Avg. load   Avail. S1   Avail. S2\n');
for i = 1:numel(results)
    fprintf('%2d  %8.2f  %11.2f  %11.2f  %9.2f  %10.8f  %10.8f\n', ...
        results{i}.k, results{i}.energy, results{i}.investment, ...
        results{i}.worstLoad, results{i}.averageLoad, ...
        results{i}.averageAvailability1, ...
        results{i}.averageAvailability2);
end
fprintf(['Increasing k is intended to provide a broader set of candidate ' ...
    'routes. Because this is a randomized, time-limited heuristic, results ' ...
    'can vary between runs and need not improve monotonically with k.\n']);
for i = 2:numel(results)
    fprintf(['From k = %d to k = %d: energy changed by %+.2f, investment ' ...
        'by %+.2f, worst load by %+.2f Gbps, and average load by ' ...
        '%+.2f Gbps.\n'], ...
        results{i-1}.k,results{i}.k, ...
        results{i}.energy-results{i-1}.energy, ...
        results{i}.investment-results{i-1}.investment, ...
        results{i}.worstLoad-results{i-1}.worstLoad, ...
        results{i}.averageLoad-results{i-1}.averageLoad);
end
fprintf(['Energy is the optimization objective; investment, link loads, ' ...
    'and service availability are reported outcomes, not objectives of ' ...
    'this algorithm.\n']);


function [sP,nSP] = generateService1Paths(L,T,k)
    nFlows = size(T,1);
    sP = cell(nFlows,1);
    nSP = zeros(1,nFlows);
    for f = 1:nFlows
        [sP{f},pathCosts] = kShortestPath( ...
            L,T(f,1),T(f,2),k);
        nSP(f) = numel(pathCosts);
        if nSP(f) == 0
            error('Task2:NoService1Path', ...
                'No candidate path found for Service 1 flow %d.',f);
        end
    end
end

function [sP,nSP] = generateService2Pairs(L,T,k)
    nFlows = size(T,1);
    sP = cell(2,nFlows);
    nSP = zeros(1,nFlows);
    for f = 1:nFlows
        [sP{1,f},sP{2,f},pairCosts] = kShortestPathPairs( ...
            L,T(f,1),T(f,2),k);
        nSP(f) = numel(pairCosts);
        if nSP(f) == 0
            error('Task2:NoService2Pair', ...
                'No link-disjoint path pair found for Service 2 flow %d.',f);
        end
    end
end

function result = reportBestSolution(k,nNodes,Links,T1,T2,L, ...
    linkAvailability,sP1,sP2,sol1,sol2,noCycles,bestTime,bestEnergy)

    loads1 = calcLinkLoads(nNodes,Links,T1,sP1,sol1);
    protectedLoads2 = calcLinkBand1to1(nNodes,Links,T2,sP2,sol2);
    requiredLoads = [Links,loads1(:,3:4) + protectedLoads2(:,3:4)];

    workingPaths2 = cell(size(T2,1),1);
    service1Availabilities = zeros(size(T1,1),1);
    service2Availabilities = zeros(size(T2,1),1);
    for f = 1:size(T1,1)
        path = sP1{f}{sol1(f)};
        service1Availabilities(f) = pathAvailability(path,linkAvailability);
    end
    for f = 1:size(T2,1)
        firstPathCandidates = sP2{1,f};
        secondPathCandidates = sP2{2,f};
        firstPath = firstPathCandidates{sol2(f)};
        secondPath = secondPathCandidates{sol2(f)};
        workingPaths2{f} = {firstPath};
        firstAvailability = pathAvailability(firstPath,linkAvailability);
        secondAvailability = pathAvailability(secondPath,linkAvailability);
        service2Availabilities(f) = 1 - ...
            (1-firstAvailability) * (1-secondAvailability);
    end

    loads2Working = calcLinkLoads(nNodes,Links,T2, ...
        workingPaths2,ones(1,size(T2,1)));
    normalLoads = [Links,loads1(:,3:4) + loads2Working(:,3:4)];
    worstLoad = max(normalLoads(:,3:4),[],'all');
    averageLoad = mean(normalLoads(:,3:4),'all');

    upgradedLinks = any(requiredLoads(:,3:4) > 100,2);
    investment = 0;
    for link = find(upgradedLinks)'
        lengthKm = L(Links(link,1),Links(link,2));
        investment = investment + 500 + 0.5 * lengthKm;
    end

    sleepingLinks = normalLoads(:,3) == 0 & normalLoads(:,4) == 0;
    linkEnergy = zeros(size(Links,1),1);
    for link = 1:size(Links,1)
        if sleepingLinks(link)
            linkEnergy(link) = 4;
        elseif upgradedLinks(link)
            lengthKm = L(Links(link,1),Links(link,2));
            linkEnergy(link) = 20 + 0.2 * lengthKm;
        else
            lengthKm = L(Links(link,1),Links(link,2));
            linkEnergy(link) = 14 + 0.1 * lengthKm;
        end
    end
    totalEnergy = sum(linkEnergy);

    fprintf('\nBest solution for k = %d:\n',k);
    fprintf('Average availability of Service 1 = %.8f\n', ...
        mean(service1Availabilities));
    fprintf('Average availability of Service 2 = %.8f\n', ...
        mean(service2Availabilities));
    fprintf('Required investment cost = %.2f\n',investment);
    fprintf('Upgraded links:\n');
    for link = find(upgradedLinks)'
        fprintf('  %d-%d\n',Links(link,1),Links(link,2));
    end
    fprintf('Worst normal-operation link load = %.2f Gbps\n',worstLoad);
    fprintf('Average normal-operation link load = %.2f Gbps\n',averageLoad);
    fprintf('Total energy consumption = %.2f\n',totalEnergy);
    fprintf('Links in sleeping mode:\n  {');
    for link = find(sleepingLinks)'
        fprintf(' %d-%d',Links(link,1),Links(link,2));
    end
    fprintf(' }\n');
    fprintf('Running time of best solution = %.2f s\n',bestTime);
    fprintf('Number of Hill Climbing runs = %d\n',noCycles);

    if abs(totalEnergy-bestEnergy) > 1e-8
        warning('Task2:EnergyMismatch', ...
            ['Reported energy (%.6f) differs from algorithm objective ' ...
             '(%.6f).'],totalEnergy,bestEnergy);
    end

    result.k = k;
    result.energy = totalEnergy;
    result.investment = investment;
    result.worstLoad = worstLoad;
    result.averageLoad = averageLoad;
    result.averageAvailability1 = mean(service1Availabilities);
    result.averageAvailability2 = mean(service2Availabilities);
    result.bestTime = bestTime;
    result.noCycles = noCycles;
    result.bestSol1 = sol1;
    result.bestSol2 = sol2;
end

function availability = pathAvailability(path,linkAvailability)
    availability = 1;
    for i = 2:numel(path)
        availability = availability * ...
            linkAvailability(path(i-1),path(i));
    end
end
