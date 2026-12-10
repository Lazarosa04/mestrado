function [bSol,noCycles,avObjective,bTime,bObjective] = MultiStartHillClimbAlg(nNodes,Links,T,sP,nSP,timeLimit,L,C,alpha)
% INPUT:
%   nNodes    - number of nodes of the network
%   Links     - matrix with the links of the network
%   T         - matrix with the traffic flows
%   sP        - cell array with the candidate routing paths of each flow
%   nSP       - row vector with the number of candidate routing paths of each flow
%   timeLimit - runtime limit of the algorithm
%   L         - matrix with the link lengths
%   C         - matrix with the link capacities
%   alpha     - maximum allowed link load fraction
% OUTPUT:
%   bSol        - vector with the selected routing path index for each flow
%   noCycles    - number of starting solutions generated within the time limit
%   avObjective - average energy consumption of feasible local optima
%   bTime       - runtime at which the algorithm found the best solution
%   bObjective  - energy consumption of the best solution
    if ~isscalar(alpha) || isnan(alpha) || alpha <= 0 || alpha > 1
        error('MultiStartHillClimbAlg:InvalidAlpha', ...
            'alpha must be a scalar in the interval (0, 1].');
    end
    if ~isscalar(timeLimit) || isnan(timeLimit) || timeLimit <= 0
        error('MultiStartHillClimbAlg:InvalidTimeLimit', ...
            'timeLimit must be a positive scalar.');
    end

    t= tic;
    bObjective= inf;
    noCycles= 0;
    feasibleCycles= 0;
    aux= 0;
    bSol= [];
    bTime= NaN;

    while toc(t) < timeLimit
        noCycles= noCycles+1;
        sol= RandomGreedySelection(nNodes,Links,T,sP,nSP,L,C,alpha);
        if isempty(sol)
            continue;
        end

        sol= HillClimbingSelection(sol,nNodes,Links,T,sP,nSP,L,C,alpha);
        [energy,feasible]= EvaluateSolution(nNodes,Links,T,sP,sol,L,C,alpha);
        if ~feasible
            continue;
        end

        feasibleCycles= feasibleCycles+1;
        aux= aux+energy;
        if energy < bObjective
            bSol= sol;
            bObjective= energy;
            bTime= toc(t);
        end
    end

    if feasibleCycles == 0
        error('MultiStartHillClimbAlg:NoFeasibleSolution', ...
            'No feasible routing solution was found within the time limit.');
    end
    avObjective= aux/feasibleCycles;
end

function sol= RandomGreedySelection(nNodes,Links,T,sP,nSP,L,C,alpha)
    nFlows= size(T,1);
    sol= zeros(1,nFlows);
    flowOrder= randperm(nFlows);

    for i= 1:nFlows
        f= flowOrder(i);
        bestEnergy= inf;
        bestPath= 0;

        for p= 1:nSP(f)
            candidate= sol;
            candidate(f)= p;
            [energy,feasible]= EvaluateSolution( ...
                nNodes,Links,T,sP,candidate,L,C,alpha);
            if feasible && energy < bestEnergy
                bestEnergy= energy;
                bestPath= p;
            end
        end

        if bestPath == 0
            sol= [];
            return;
        end
        sol(f)= bestPath;
    end
end

function sol= HillClimbingSelection(sol,nNodes,Links,T,sP,nSP,L,C,alpha)
    nFlows= size(T,1);
    [currentEnergy,feasible]= EvaluateSolution( ...
        nNodes,Links,T,sP,sol,L,C,alpha);
    if ~feasible
        error('MultiStartHillClimbAlg:InfeasibleInitialSolution', ...
            'Hill climbing requires a feasible initial solution.');
    end

    while true
        bestSol= sol;
        bestEnergy= currentEnergy;

        for f= 1:nFlows
            for p= 1:nSP(f)
                if p == sol(f)
                    continue;
                end

                candidate= sol;
                candidate(f)= p;
                [candidateEnergy,feasible]= EvaluateSolution( ...
                    nNodes,Links,T,sP,candidate,L,C,alpha);
                if feasible && candidateEnergy < bestEnergy
                    bestSol= candidate;
                    bestEnergy= candidateEnergy;
                end
            end
        end

        if bestEnergy >= currentEnergy
            break;
        end

        sol= bestSol;
        currentEnergy= bestEnergy;
    end
end

function [energy,feasible]= EvaluateSolution(nNodes,Links,T,sP,sol,L,C,alpha)
    Loads= calcLinkLoads(nNodes,Links,T,sP,sol);
    fromNodes= Links(:,1);
    toNodes= Links(:,2);
    forwardCapacity= C(sub2ind(size(C),fromNodes,toNodes));
    reverseCapacity= C(sub2ind(size(C),toNodes,fromNodes));
    loadFractions= Loads(:,3:4)./[forwardCapacity reverseCapacity];
    feasible= max(max(loadFractions)) <= alpha + 1e-12;

    activeLinks= any(Loads(:,3:4) > 0,2);
    linkLengths= L(sub2ind(size(L),fromNodes,toNodes));
    energy= sum(2 + activeLinks.*(18 + 0.2*linkLengths));
end
