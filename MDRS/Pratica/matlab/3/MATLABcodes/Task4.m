%% 4.a - Average network availability
% vai ver o slide 18 do guiao 8.

clear;
clc;
load('InputData.mat');

nNodes = size(Nodes, 1);
nFlows = size(T, 1);

%disponibilidade de cada link
MTTR = 24;
CC = 450;
MTBF = (CC * 365 * 24) ./ L;
A = MTBF ./ (MTBF + MTTR);
A(isnan(A)) = 1;


linkExists = isfinite(L) & (L > 0);

Alog = inf(size(L));
Alog(linkExists) = -log(A(linkExists));

%most available path para cada flow

availabilityTotal = 0;
for f = 1:nFlows
    [paths, ~] = kShortestPath(Alog, T(f,1), T(f,2), 1);
    path = paths{1};

    %availability deste path
    flowAvailability = 1;

    for i = 1:length(path)-1
        flowAvailability = flowAvailability * A(path(i), path(i+1));
    end

    availabilityTotal = availabilityTotal + flowAvailability;

    fprintf('Flow %d: Availability = %.7f | Path: %s\n', f, flowAvailability, num2str(path));

end

%availability media dos paths escolhidos para cada flow
averageAvailability = availabilityTotal / nFlows;

fprintf('\nAverage availability = %.7f (%.4f%%)\n', averageAvailability, 100 * averageAvailability);


%% 4.b
availabilityTotal = 0;
sP = cell(2, nFlows);
for f = 1:nFlows
    [firstPaths, secondPaths, ~] = ...
        kShortestPathPairs(Alog, T(f,1), T(f,2), 1);

    if isempty(firstPaths)
        error('No link-disjoint path pair found for flow %d.', f);
    end

    path1 = firstPaths{1};
    path2 = secondPaths{1};
    sP{1,f} = firstPaths;
    sP{2,f} = secondPaths;

    path1Availability = 1;
    for i = 1:length(path1)-1
        path1Availability = path1Availability * ...
            A(path1(i), path1(i+1));
    end

    availabilityTotal = availabilityTotal + path1Availability;
    fprintf('Flow %2d: avail. = %.8f    Path 1: %s\n', ...
        f, path1Availability, num2str(path1));
    fprintf('                                Path 2: %s\n', num2str(path2));
end

averageAvailability = availabilityTotal / nFlows;

fprintf('\nAverage availability = %.8f (%.4f%%)\n', ...
    averageAvailability, 100 * averageAvailability);

%% 4.c
% Em alguns fluxos, o caminho mais disponivel
% individualmente nao faz parte do par mais disponivel.

% Isto acontece porque, ao procurar um par de caminhos,
% nao se pretende apenas maximizar a disponibilidade
% individual, mas tambem garantir redundancia entre eles.

% Por exemplo, o caminho 1-5-4-3 pode ser o mais
% disponivel individualmente, mas o par formado por
% 1-2-4-3 e 1-5-7-8-3 pode ter maior disponibilidade.

% Isto acontece porque os dois caminhos nao partilham
% ligacoes, reduzindo a dependencia entre eles.

% Como as disponibilidades das ligacoes sao relativamente
% semelhantes, a diversidade dos caminhos torna-se
% particularmente importante para a disponibilidade
% global do par.

%% 4.d
% Capacidade requerida por link para transportar os dois caminhos
% de cada fluxo em simultaneo (protecao 1+1).
sol = ones(1, nFlows);
Loads = calcLinkBand1plus1(nNodes, Links, T, sP, sol);

fprintf('\nBandwidth capacity required per link (Gbps):\n');
for i = 1:size(Links, 1)
    fprintf('Link %d-%d: %.2f Gbps (%d->%d), %.2f Gbps (%d->%d)\n', ...
        Loads(i,1), Loads(i,2), Loads(i,3), Loads(i,1), Loads(i,2), ...
        Loads(i,4), Loads(i,2), Loads(i,1));
end

worstBandwidth = max(max(Loads(:,3:4)));
totalBandwidth = sum(sum(Loads(:,3:4)));
fprintf('Worst bandwidth capacity required = %.2f Gbps\n', worstBandwidth);
fprintf('Total bandwidth required in all links = %.2f Gbps\n', totalBandwidth);
% não é possível suportar porque há ligações que ultrapassam o limite de 10gbps

%% 4.e
% Capacidade requerida por link para transportar os dois caminhos
% de cada fluxo em simultaneo (protecao 1:1).
sol = ones(1, nFlows);
Loads = calcLinkBand1to1(nNodes, Links, T, sP, sol);

fprintf('\nBandwidth capacity required per link (Gbps):\n');
for i = 1:size(Links, 1)
    fprintf('Link %d-%d: %.2f Gbps (%d->%d), %.2f Gbps (%d->%d)\n', ...
        Loads(i,1), Loads(i,2), Loads(i,3), Loads(i,1), Loads(i,2), ...
        Loads(i,4), Loads(i,2), Loads(i,1));
end

worstBandwidth = max(max(Loads(:,3:4)));
totalBandwidth = sum(sum(Loads(:,3:4)));
fprintf('Worst bandwidth capacity required = %.2f Gbps\n', worstBandwidth);
fprintf('Total bandwidth required in all links = %.2f Gbps\n', totalBandwidth);
% o custo é menor comparado com 4.d mas continua a não ser possível implementar
% a proteção 1 para 1 para todos os flows

%% 4.g
% Generate all candidate link-disjoint path pairs for each flow.
k = inf;
sP1to1 = cell(2, nFlows);
nSP1to1 = zeros(1, nFlows);
for f = 1:nFlows
    [firstPaths, secondPaths, pairCosts] = ...
        kShortestPathPairs(L, T(f,1), T(f,2), k);
    if isempty(pairCosts)
        error('No link-disjoint path pair found for flow %d.', f);
    end
    sP1to1{1,f} = firstPaths;
    sP1to1{2,f} = secondPaths;
    nSP1to1(f) = length(pairCosts);
end

timeLimit = 120;
[bestSol, noCycles, averageWorstBandwidth, bestTime] = ...
    MultiStartHillClimb1to1(nNodes, Links, T, sP1to1, nSP1to1, timeLimit);

bestLoads = calcLinkBand1to1(nNodes, Links, T, sP1to1, bestSol);
bestWorstBandwidth = max(max(bestLoads(:,3:4)));
totalBandwidth = sum(sum(bestLoads(:,3:4)));

fprintf('\nWorst bandwidth capacity   = %.2f Gbps\n', bestWorstBandwidth);
fprintf('Total bandwidth capacity on all links = %.2f Gbps\n', totalBandwidth);
for i = 1:size(Links, 1)
    fprintf('{ %2d - %2d}: %5.2f %5.2f\n', ...
        bestLoads(i,1), bestLoads(i,2), bestLoads(i,3), bestLoads(i,4));
end

availabilityTotal = 0;
for f = 1:nFlows
    path1 = sP1to1{1,f}{bestSol(f)};
    path2 = sP1to1{2,f}{bestSol(f)};
    pathAvailability = ones(1, 2);
    paths = {path1, path2};

    for p = 1:2
        path = paths{p};
        for i = 1:length(path)-1
            pathAvailability(p) = pathAvailability(p) * ...
                A(path(i), path(i+1));
        end
    end

    flowAvailability = 1 - prod(1 - pathAvailability);
    availabilityTotal = availabilityTotal + flowAvailability;
end

averageAvailability = availabilityTotal / nFlows;
fprintf('Avg. availability = %.8f\n', averageAvailability);

%% 4.h
% Link load in normal operation uses the primary path of each selected pair.
sPWorking = cell(1, nFlows);
for f = 1:nFlows
    sPWorking{f} = sP1to1{1,f};
end

Loads = calcLinkLoads(nNodes, Links, T, sPWorking, bestSol);
worstLinkLoad = max(max(Loads(:,3:4)));
totalLinkLoad = sum(sum(Loads(:,3:4)));

fprintf('\nWorst link load = %.2f Gbps\n', worstLinkLoad);
fprintf('Total link load = %.2f Gbps\n', totalLinkLoad);
for i = 1:size(Links, 1)
    fprintf('{ %2d - %2d}: %5.2f %5.2f\n', ...
        Loads(i,1), Loads(i,2), Loads(i,3), Loads(i,4));
end