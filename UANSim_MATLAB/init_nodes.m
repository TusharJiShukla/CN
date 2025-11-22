function nodes = init_nodes(cfg)
rng(1); % seed for reproducibility
N = cfg.N;
for i=1:N
    nodes(i).id = i;
    nodes(i).x = rand()*cfg.areaX;
    nodes(i).y = rand()*cfg.areaY;
    nodes(i).depth = rand()*cfg.maxDepth; % depth (0 = surface)
    nodes(i).energy = cfg.initEnergy;
    nodes(i).alive = true;
end
end
