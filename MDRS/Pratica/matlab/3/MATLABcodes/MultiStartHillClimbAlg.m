function [bSol,noCycles,avObjective,bTime] = MultiStartHillClimbingAlg(nNodes,Links,T,sP,nSP,timeLimit,L ,alpha)
% INPUT:
%   nNodes    - number of nodes of the network
%   Links     - matrix with the links of the network
%   T         - matrix with the traffic flows
%   sP        - cell array with the candidate routing paths of each flow
%   nSP       - row vector with the number of candidate routing paths of each flow
%   timeLimit - runtime limit of the algorithm
%   L         - link lengths
%   C         - link capacities
%   alpha     - maximum allowed link load fraction
% OUTPUT:
%   bSol        - vector with the selected routing path index for each flow
%   noCycles    - number of cycles run by the algorithm with the runtime limit
%   avObjective - average worst link load value among all generated solutions
%   bTime       - runtime at which the algorithm found the best solution

    t= tic;
    nFlows= size(T,1);  % no. of flows equal to the no. of rows of matrix T
    bObjective= inf;
    noCycles= 0;
    aux= 0;
    while toc(t) < timeLimit
        sol= RandomGreedySelection(nNodes,Links,T,sP,nSP);
        sol= HillClimbingSelection(sol,nNodes,Links,T,sP,nSP);
        Loads= calcLinkLoads(nNodes,Links,T,sP,sol);
        load= max(max(Loads(:,3:4)));
        noCycles= noCycles+1;
        aux= aux+load;
        if load<bObjective
            bSol= sol;
            bObjective= load;
            bTime= toc(t);
        end
    end
    avObjective= aux/noCycles;
end



function sol= RandomGreedySelection(nNodes,Links,T,sP,nSP)
    nFlows= size(T,1);
    sol= zeros(1,nFlows);

    flowOrder = randperm(nFlows);

    for i = 1:nFlows
        f = flowOrder(i);
        bestLoad = inf;
        bestPath = 0;
        for p = 1:nSP(f)
            sol(f) = p;
            Loads = calcLinkLoads(nNodes, Links, T, sP, sol);
            currentLoad = max(max(Loads(:,3:4)));
            if currentLoad < bestLoad
                bestLoad = currentLoad;
                bestPath = p;
            end
        end
        sol(f) = bestPath;
    end
end

function sol= HillClimbingSelection(sol,nNodes,Links,T,sP,nSP)
    nFlows= size(T,1);
    Loads= calcLinkLoads(nNodes,Links,T,sP,sol);
    currentLoad= max(max(Loads(:,3:4)));

    while true
        bestSol= sol;
        bestLoad= currentLoad;

        for f= 1:nFlows
            for p= 1:nSP(f)
                if p == sol(f)
                    continue;
                end

                candidate= sol;
                candidate(f)= p;
                Loads= calcLinkLoads(nNodes,Links,T,sP,candidate);
                candidateLoad= max(max(Loads(:,3:4)));

                if candidateLoad < bestLoad
                    bestSol= candidate;
                    bestLoad= candidateLoad;
                end
            end
        end

        if bestLoad >= currentLoad
            break;
        end

        sol= bestSol;
        currentLoad= bestLoad;
    end
end