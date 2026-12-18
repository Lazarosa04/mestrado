function [bSol1,bSol2,noCycles,bTime,bestCost] = MultiStartHillClimbingEnergy(nNodes,Links,T1,T2,L,sP1,nSP1,sP2,nSP2,timeLimit)
% INPUT:
%   nNodes    - number of nodes of the network
%   Links     - matrix with the links of the network
%   T1        - traffic flows of Service 1
%   T2        - traffic flows of Service 2
%   L         - link lengths
%   sP1       - candidate routing paths of each Service 1 flow
%   nSP1      - number of candidate paths of each Service 1 flow
%   sP2       - candidate link-disjoint path pairs of each Service 2 flow
%   nSP2      - number of candidate path pairs of each Service 2 flow
%   timeLimit - runtime limit of the algorithm
% OUTPUT:
%   bSol1       - vector with the selected routing path index for each Service 1 flow
%   bSol2       - vector with the selected routing path-pair index for each Service 2 flow
%   noCycles    - number of hill-climbing runs completed
%   bTime       - runtime at which the algorithm found the best solution
%   bestCost    - objective value of the best feasible solution (its energy)

    t = tic;
    bestCost = inf;
    noCycles = 0;

    while toc(t) < timeLimit
        [sol1,sol2] = RandomGreedySelection(nNodes,Links,T1,T2,L,sP1,nSP1,sP2,nSP2);
        [sol1,sol2] = HillClimbingSelection(nNodes,Links,T1,T2,L,sP1,nSP1,sP2,nSP2,sol1,sol2);
        [cost,energy] = evalSol(nNodes,Links,T1,T2,L,sP1,sP2,sol1,sol2);
        noCycles = noCycles + 1;
        if cost == energy && cost < bestCost
            bestCost = cost;
            bSol1 = sol1;
            bSol2 = sol2;
            bTime = toc(t);
        end
    end
    if isinf(bestCost)
        error('MultiStartHillClimbingEnergy:NoFeasibleSolution', ...
            ['No feasible solution with cost equal to energy was found ' ...
             'within the time limit.']);
    end
end

function [sol1,sol2] = RandomGreedySelection(nNodes,Links,T1,T2,L,sP1,nSP1,sP2,nSP2)
    nFlows1 = size(T1,1);
    nFlows2 = size(T2,1);
    sol1 = zeros(1,nFlows1);
    sol2 = zeros(1,nFlows2);

    flowOrder1 = randperm(nFlows1);
    for f = flowOrder1
        bestCost = inf;
        bestPath = 0;
        for p = 1:nSP1(f)
            sol1(f) = p;
            cost = evalSol(nNodes,Links,T1,T2,L,sP1,sP2,sol1,sol2);
            if cost < bestCost
                bestCost = cost;
                bestPath = p;
            end
        end
        sol1(f) = bestPath;
    end

    flowOrder2 = randperm(nFlows2);
    for f = flowOrder2
        bestCost = inf;
        bestPair = 0;
        for p = 1:nSP2(f)
            sol2(f) = p;
            cost = evalSol(nNodes,Links,T1,T2,L,sP1,sP2,sol1,sol2);
            if cost < bestCost
                bestCost = cost;
                bestPair = p;
            end
        end
        sol2(f) = bestPair;
    end
end

function [sol1,sol2] = HillClimbingSelection(nNodes,Links,T1,T2,L,sP1,nSP1,sP2,nSP2,sol1,sol2)
    nFlows1 = size(T1,1);
    nFlows2 = size(T2,1);
    currentCost = evalSol(nNodes,Links,T1,T2,L,sP1,sP2,sol1,sol2);
    while true
        bestCost = currentCost;
        bestSol1 = sol1;
        bestSol2 = sol2;

        for f = 1:nFlows1
            for p = 1:nSP1(f)
                if p == sol1(f), continue; end
                candidate1 = sol1;
                candidate1(f) = p;
                cost = evalSol(nNodes,Links,T1,T2,L,sP1,sP2,candidate1,sol2);
                if cost < bestCost
                    bestCost = cost;
                    bestSol1 = candidate1;
                    bestSol2 = sol2;
                end
            end
        end

        for f = 1:nFlows2
            for p = 1:nSP2(f)
                if p == sol2(f), continue; end
                candidate2 = sol2;
                candidate2(f) = p;
                cost = evalSol(nNodes,Links,T1,T2,L,sP1,sP2,sol1,candidate2);
                if cost < bestCost
                    bestCost = cost;
                    bestSol1 = sol1;
                    bestSol2 = candidate2;
                end
            end
        end
        if bestCost >= currentCost
            break;
        end
        sol1 = bestSol1;
        sol2 = bestSol2;
        currentCost = bestCost;
    end
end

function [cost,energy] = evalSol(nNodes,Links,T1,T2,L,sP1,sP2,sol1,sol2)
    loads1 = calcLinkLoads(nNodes,Links,T1,sP1,sol1);
    loads2Protected = calcLinkBand1to1(nNodes,Links,T2,sP2,sol2);
    requiredLoads = [Links,loads1(:,3:4) + loads2Protected(:,3:4)];

    workingPaths2 = cell(numel(sol2),1);
    for f = 1:numel(sol2)
        if sol2(f) > 0
            workingPaths2{f} = {sP2{1,f}{sol2(f)}};
        else
            workingPaths2{f} = {[]};
        end
    end
    loads2Working = calcLinkLoads(nNodes,Links,T2,workingPaths2,ones(1,size(T2,1)));
    normalLoads = [Links,loads1(:,3:4) + loads2Working(:,3:4)];

    energy = calcEnergy(normalLoads,requiredLoads,L);
    excess = sum(max(0,requiredLoads(:,3:4) - 200),'all');
    if excess > 1e-9
        cost = energy + 1e6 + 1e3 * excess;
    else
        cost = energy;
    end
end

function energy = calcEnergy(normalLoads,requiredLoads,L)
    energy = 0;
    for link = 1:size(normalLoads,1)
        isActive = any(normalLoads(link,3:4) > 0);
        if ~isActive
            energy = energy + 4;
        elseif any(requiredLoads(link,3:4) > 100)
            linkLength = L(normalLoads(link,1),normalLoads(link,2));
            energy = energy + 20 + 0.2 * linkLength;
        else
            linkLength = L(normalLoads(link,1),normalLoads(link,2));
            energy = energy + 14 + 0.1 * linkLength;
        end
    end
end