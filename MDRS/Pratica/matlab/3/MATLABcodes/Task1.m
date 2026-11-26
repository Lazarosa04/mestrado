%% 1.a
nFlows = size(T, 1);

for f = 1:nFlows
    [shortestPath, totalCost] = kShortestPath(L, T(f,1), T(f,2), 1);

    fprintf('Fluxo %d: comprimento = %.1f; caminho = %s\n', ...
        f, totalCost(1), num2str(shortestPath{1}));
end

%% 1.b
nNodes = size(Nodes, 1);
sP = cell(1, nFlows);

% Store the shortest path for every flow.
for f = 1:nFlows
    [shortestPath, ~] = kShortestPath(L, T(f,1), T(f,2), 1);
    sP{f} = shortestPath;
end

% Route every flow through its shortest path and calculate link loads.
sol = ones(1, nFlows);
Loads = calcLinkLoads(nNodes, Links, T, sP, sol);

fprintf('\nLink loads:\n');
for i = 1:size(Links, 1)
    fprintf('Link %d-%d: %.2f Gbps (%d->%d), %.2f Gbps (%d->%d)\n', ...
        Loads(i,1), Loads(i,2), Loads(i,3), Loads(i,1), Loads(i,2), ...
        Loads(i,4), Loads(i,2), Loads(i,1));
end

worstLinkLoad = max(max(Loads(:,3:4)));
averageLinkLoad = mean(mean(Loads(:,3:4)));
fprintf('Worst link load = %.2f Gbps\n', worstLinkLoad);
fprintf('Average link load = %.2f Gbps\n', averageLinkLoad);

%% 1.c
k = 4;
f = 1;
[shortestPaths, totalCosts] = kShortestPath(L, T(f,1), T(f,2), k);

fprintf('\n%d shortest paths for flow %d (%d -> %d):\n', ...
    length(totalCosts), f, T(f,1), T(f,2));
for i = 1:length(totalCosts)
    fprintf('Path %d: length = %.1f; nodes = %s\n', ...
        i, totalCosts(i), num2str(shortestPaths{i}));
end

%% 1.d
nPaths = zeros(1, nFlows);

for f = 1:nFlows
    [~, totalCosts] = kShortestPath(L, T(f,1), T(f,2), inf);
    nPaths(f) = length(totalCosts);
    fprintf('Flow %d: %d routing paths\n', f, nPaths(f));
end

averagePaths = mean(nPaths);
minimumPaths = min(nPaths);
maximumPaths = max(nPaths);
minimumFlows = find(nPaths == minimumPaths);
maximumFlows = find(nPaths == maximumPaths);

fprintf('Average number of routing paths per flow = %.2f\n', averagePaths);
fprintf('Minimum number of routing paths = %d (flow(s): %s)\n', ...
    minimumPaths, num2str(minimumFlows));
fprintf('Maximum number of routing paths = %d (flow(s): %s)\n', ...
    maximumPaths, num2str(maximumFlows));