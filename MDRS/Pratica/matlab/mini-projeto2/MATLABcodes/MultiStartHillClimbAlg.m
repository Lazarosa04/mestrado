function [bSol,noCycles,avObjective,bTime] = MultiStartHillClimbAlg(nNodes,Links,T,sP,nSP,timeLimit,L,alpha)
% INPUT:
%   nNodes    - number of nodes of the network
%   Links     - matrix with the links of the network
%   T         - matrix with the traffic flows
%   sP        - cell array with the candidate routing paths of each flow
%   nSP       - row vector with the number of candidate routing paths of each flow
%   timeLimit - runtime limit of the algorithm
%   L         - link lengths
%   alpha     - maximum allowed link load fraction
% OUTPUT:
%   bSol        - vector with the selected routing path index for each flow
%   noCycles    - number of cycles run by the algorithm with the runtime limit
%   avObjective - average worst link load value among all generated solutions
%   bTime       - runtime at which the algorithm found the best solution

    t= tic;
    bObjective= inf;
    noCycles= 0;
    aux= 0;
    C = 10;                 % capacity of all links = 10 Gbps
    capLimit = alpha * C;   % cap vai ser uma percentagem da capacidade
    while toc(t) < timeLimit
        sol= RandomGreedySelection(nNodes,Links,T,sP,nSP,L,capLimit);
        sol= HillClimbingSelection(sol,nNodes,Links,T,sP,nSP,L,capLimit);
        cost= evalSol(sol,nNodes,Links,T,sP,L,capLimit);
        noCycles= noCycles+1;
        aux= aux+cost;
        if cost < bObjective
            bSol= sol;
            bObjective= cost;
            bTime= toc(t);
        end
    end
    avObjective= aux/noCycles;
end


function en=  calcEnergy(Loads,L)
    en = 0;
    nLinks = size(Loads,1);
    for i = 1:nLinks
        if sum(Loads(i,3:4)) == 0
            en = en + 2;
        else
            en = en + 20+ 0.2*L(Loads(i,1), Loads(i,2));
        end
    end
end


function cost= evalSol(sol,nNodes,Links,T,sP,L,capLimit)
    Loads= calcLinkLoads(nNodes,Links,T,sP,sol);
    en= calcEnergy(Loads,L);
    excess= max(max(Loads(:,3:4))) - capLimit;
    if excess > 1e-9
        cost= en + 1e6 + 1e3*excess;       % inadmissível, mas não posso discartar porque depois lixa me o resto por isso toma uma penalty grandita
    else
        cost= en;
    end
end

function sol= RandomGreedySelection(nNodes,Links,T,sP,nSP,L,capLimit)
    nFlows= size(T,1);
    sol= zeros(1,nFlows);
    flowOrder= randperm(nFlows);
    for i= 1:nFlows
        f= flowOrder(i);
        bestCost= inf;
        bestPath= 0;
        for p= 1:nSP(f)
            sol(f)= p;
            currentCost= evalSol(sol,nNodes,Links,T,sP,L,capLimit);
            if currentCost < bestCost
                bestCost= currentCost;
                bestPath= p;
            end
        end
        sol(f)= bestPath;
    end
end

function sol= HillClimbingSelection(sol,nNodes,Links,T,sP,nSP,L,capLimit)
    nFlows= size(T,1);
    currentCost= evalSol(sol,nNodes,Links,T,sP,L,capLimit);
    while true
        bestSol= sol;
        bestCost= currentCost;
        for f= 1:nFlows
            for p= 1:nSP(f)
                if p == sol(f), continue; end
                candidate= sol;
                candidate(f)= p;
                candidateCost= evalSol(candidate,nNodes,Links,T,sP,L,capLimit);   % candidate!
                if candidateCost < bestCost
                    bestSol= candidate;
                    bestCost= candidateCost;
                end
            end
        end
        if bestCost >= currentCost
            break;
        end
        sol= bestSol;
        currentCost= bestCost;
    end
end