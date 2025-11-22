<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> 557a42c (added CrossLayerRouting code)
function nodes = init_nodes(N, areaX, areaY, initE)
rng('shuffle');
for i=1:N
    nodes(i).id = i;
    nodes(i).x = rand()*areaX;
    nodes(i).y = rand()*areaY;
    nodes(i).energy = initE;
<<<<<<< HEAD
=======
=======
function nodes = init_nodes(numNodes, areaX, areaY, initEnergy)
nodes = struct('x', [], 'y', [], 'energy', []);
for i = 1:numNodes
    nodes(i).x = rand * areaX;
    nodes(i).y = rand * areaY;
    nodes(i).energy = initEnergy;
>>>>>>> cbb566c (added CrossLayerRouting code)
>>>>>>> 557a42c (added CrossLayerRouting code)
end
end
