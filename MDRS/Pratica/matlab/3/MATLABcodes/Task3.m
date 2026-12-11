load('InputData.mat')
nNodes= size(Nodes,1);
nLinks= size(Links,1);
nFlows= size(T,1);

k= 1;
sP= cell(1,nFlows);
nSP= zeros(1,nFlows);
% sP{f}{i} is the i-th path of flow f
% nSP(f) is the number of paths of flow f
for f=1:nFlows
    [shortestPath, totalCost] = kShortestPath(L,T(f,1),T(f,2),k);
    sP{f}= shortestPath;
    nSP(f)= length(totalCost);
end

sol= ones(1,nFlows);
Loads= calcLinkLoads(nNodes,Links,T,sP,sol);
en = calcEnergy(Loads,L)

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