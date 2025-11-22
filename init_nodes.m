function nodes = init_nodes(N, areaX, areaY, initE)
rng('shuffle');
for i=1:N
    nodes(i).id = i;
    nodes(i).x = rand()*areaX;
    nodes(i).y = rand()*areaY;
    nodes(i).energy = initE;
end
end
