%% Mini-Project 2 - Task 1

clear;
clc;

scriptDir = fileparts(mfilename('fullpath'));
projectDir = fileparts(scriptDir);
matlabCodesDir = fullfile(projectDir, 'MATLABcodes');

addpath(matlabCodesDir);
load(fullfile(projectDir, 'InputDataProject2.mat'), ...
    'Nodes', 'Links', 'L', 'T1', 'T2');

nFlows1 = size(T1, 1);
nFlows2 = size(T2, 1);

%% Network link availabilities
MTTR = 12;
CC = 220;

MTBF = (CC * 365 * 24) ./ L;
A = MTBF ./ (MTBF + MTTR);
A(isnan(A)) = 1;
A(~isfinite(L)) = 1;

% Availability cost: the sum of -log(A) along a path is
% -log(product(A)); therefore minimizing this cost maximizes path availability.
availabilityCost = -log(A);
availabilityCost(~isfinite(L)) = inf;

%% 1.a - Most available path of each Service 1 flow
service1Availability = zeros(nFlows1, 1);
service1Paths = cell(nFlows1, 1);

fprintf('Task 1.a - Service 1\n');
for f = 1:nFlows1
    source = T1(f, 1);
    destination = T1(f, 2);

    [candidatePaths, ~] = kShortestPath( ...
        availabilityCost, source, destination, inf);

    bestAvailability = 0;
    bestPath = [];
    for p = 1:length(candidatePaths)
        pathAvailability = pathAvailabilityValue(candidatePaths{p}, A);
        if pathAvailability > bestAvailability
            bestAvailability = pathAvailability;
            bestPath = candidatePaths{p};
        end
    end

    service1Paths{f} = bestPath;
    service1Availability(f) = bestAvailability;

    fprintf('Flow %2d: availability = %.8f, Path = %s\n', ...
        f, bestAvailability, num2str(bestPath));
end

averageAvailability1 = mean(service1Availability);
fprintf('Average availability of Service 1 = %.8f\n', averageAvailability1);

%% 1.a - Most available pair of paths of each Service 2 flow
service2Availability = zeros(nFlows2, 1);
service2PairPaths = cell(nFlows2, 2);

fprintf('\nTask 1.a - Service 2\n');
for f = 1:nFlows2
    source = T2(f, 1);
    destination = T2(f, 2);

    [firstPaths, secondPaths, ~] = kShortestPathPairs( ...
        availabilityCost, source, destination, inf);

    bestPairAvailability = 0;
    bestFirstPath = [];
    bestSecondPath = [];

    for p = 1:length(firstPaths)
        firstAvailability = pathAvailabilityValue(firstPaths{p}, A);
        secondAvailability = pathAvailabilityValue(secondPaths{p}, A);
        pairAvailability = 1 - ...
            (1 - firstAvailability) * (1 - secondAvailability);

        if pairAvailability > bestPairAvailability
            bestPairAvailability = pairAvailability;
            bestFirstPath = firstPaths{p};
            bestSecondPath = secondPaths{p};
        end
    end

    service2PairPaths{f, 1} = bestFirstPath;
    service2PairPaths{f, 2} = bestSecondPath;
    service2Availability(f) = bestPairAvailability;

    fprintf(['Flow %2d: availability = %.8f\n', ...
             '         Path 1 = %s\n', ...
             '         Path 2 = %s\n'], f, bestPairAvailability, ...
        num2str(bestFirstPath), num2str(bestSecondPath));
end

averageAvailability2 = mean(service2Availability);
fprintf('Average availability of Service 2 = %.8f\n', averageAvailability2);

%% 1.b - Required throughput capacity and investment cost
service1Candidates = cell(nFlows1, 1);
for f = 1:nFlows1
    service1Candidates{f} = {service1Paths{f}};
end

service2Candidates = cell(2, nFlows2);
for f = 1:nFlows2
    service2Candidates{1, f} = {service2PairPaths{f, 1}};
    service2Candidates{2, f} = {service2PairPaths{f, 2}};
end

solution1 = ones(nFlows1, 1);
solution2 = ones(nFlows2, 1);
nNodes = size(Nodes, 1);

service1Loads = calcLinkLoads(nNodes, Links, T1, ...
    service1Candidates, solution1');
service2Loads = calcLinkBand1to1(nNodes, Links, T2, ...
    service2Candidates, solution2');

requiredCapacity = [Links zeros(size(Links, 1), 2)];
for i = 1:size(Links, 1)
    requiredCapacity(i, 3) = ...
        service1Loads(i, 3) + service2Loads(i, 3);
    requiredCapacity(i, 4) = ...
        service1Loads(i, 4) + service2Loads(i, 4);
end

upgradedLinks = false(size(Links, 1), 1);
investmentCost = 0;

fprintf('\nTask 1.b - Required throughput capacity:\n');
for i = 1:size(Links, 1)
    fprintf('Link %2d-%2d: %6.2f Gbps | %6.2f Gbps%s\n', ...
        requiredCapacity(i, 1), requiredCapacity(i, 2), ...
        requiredCapacity(i, 3), requiredCapacity(i, 4), ...
        upgradeText(requiredCapacity(i, 3:4)));

    if requiredCapacity(i, 3) > 100 || requiredCapacity(i, 4) > 100
        upgradedLinks(i) = true;
        linkLength = L(requiredCapacity(i, 1), requiredCapacity(i, 2));
        investmentCost = investmentCost + (500 + 0.5 * linkLength);
    end
end

fprintf('\nLinks requiring upgrade:\n');
for i = find(upgradedLinks)'
    linkLength = L(requiredCapacity(i, 1), requiredCapacity(i, 2));
    linkCost = 500 + 0.5 * linkLength;
    fprintf('  %2d-%2d: length = %.2f km, cost = %.2f\n', ...
        requiredCapacity(i, 1), requiredCapacity(i, 2), ...
        linkLength, linkCost);
end
fprintf('Required investment cost = %.2f\n', investmentCost);

%% 1.c - All link loads with all links available
service2WorkingCandidates = cell(nFlows2, 1);
for f = 1:nFlows2
    service2WorkingCandidates{f} = {service2PairPaths{f, 1}};
end

service2NormalLoads = calcLinkLoads(nNodes, Links, T2, ...
    service2WorkingCandidates, solution2');

normalLoads = [Links zeros(size(Links, 1), 2)];
normalLoads(:, 3:4) = service1Loads(:, 3:4) + ...
    service2NormalLoads(:, 3:4);

worstNormalLoad = max(normalLoads(:, 3:4), [], 'all');
averageNormalLoad = mean(normalLoads(:, 3:4), 'all');

fprintf('\nTask 1.c - Link loads with all links available:\n');
for i = 1:size(normalLoads, 1)
    fprintf('Link %2d-%2d: %6.2f Gbps | %6.2f Gbps\n', ...
        normalLoads(i, 1), normalLoads(i, 2), ...
        normalLoads(i, 3), normalLoads(i, 4));
end

fprintf('Worst link load = %.2f Gbps\n', worstNormalLoad);
fprintf('Average link load = %.2f Gbps\n', averageNormalLoad);

%% 1.d - Total energy consumption and sleeping links
sleepingLinks = false(size(Links, 1), 1);
linkEnergy = zeros(size(Links, 1), 1);

for i = 1:size(Links, 1)
    node1 = Links(i, 1);
    node2 = Links(i, 2);

    % The link is in sleeping mode when no Service 1 path and no
    % Service 2 working path use it. A backup-only link is sleeping.
    if normalLoads(i, 3) == 0 && normalLoads(i, 4) == 0
        sleepingLinks(i) = true;
        linkEnergy(i) = 4;
    elseif upgradedLinks(i)
        linkLength = L(node1, node2);
        linkEnergy(i) = 20 + 0.2 * linkLength;
    else
        linkLength = L(node1, node2);
        linkEnergy(i) = 14 + 0.1 * linkLength;
    end
end

totalEnergyConsumption = sum(linkEnergy);

fprintf('\nTask 1.d - Energy consumption:\n');
for i = 1:size(Links, 1)
    linkState = 'operation';
    if sleepingLinks(i)
        linkState = 'sleeping';
    end
    fprintf('Link %2d-%2d: %.2f - %s\n', ...
        Links(i, 1), Links(i, 2), linkEnergy(i), linkState);
end

fprintf('\nLinks in sleeping mode:\n');
fprintf('{');
for i = find(sleepingLinks)'
    fprintf(' %d-%d', Links(i, 1), Links(i, 2));
end
fprintf(' }\n');
fprintf('Total energy consumption = %.2f\n', totalEnergyConsumption);

%% 1.e - Overall characterization
fprintf('\nTask 1.e - Overall characterization:\n');
fprintf(['The maximization of availability produces average availabilities ' ...
    'of %.8f for Service 1 and %.8f for Service 2.\n'], ...
    averageAvailability1, averageAvailability2);
fprintf(['Service 2 has higher availability because 1:1 protection uses ' ...
    'two link-disjoint paths for every flow.\n']);
fprintf(['The protection requirements force %d links to be upgraded, ' ...
    'at a total investment cost of %.2f.\n'], ...
    sum(upgradedLinks), investmentCost);
fprintf(['With all links available, the worst link load is %.2f Gbps and ' ...
    'the average load is %.2f Gbps.\n'], ...
    worstNormalLoad, averageNormalLoad);
fprintf(['The solution consumes %.2f energy units, with %d links in ' ...
    'sleeping mode.\n'], totalEnergyConsumption, sum(sleepingLinks));
fprintf(['The solution prioritizes availability and therefore does not ' ...
    'take into account investment or energy optimization. It also requires ' ...
    'the backup links of Service 2 to be ready for failure scenarios.\n']);

function availability = pathAvailabilityValue(path, linkAvailability)
    availability = 1;
    for i = 2:length(path)
        availability = availability * linkAvailability(path(i-1), path(i));
    end
end

function text = upgradeText(directionLoads)
    if directionLoads(1) > 100 || directionLoads(2) > 100
        text = ' - upgrade';
    else
        text = '';
    end
end
