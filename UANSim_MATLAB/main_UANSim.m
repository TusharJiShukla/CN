% main_UANSim.m
clear; close all; clc;
% Add current folder to path (optional)
addpath(pwd);

% Load config
cfg = config_UANSim();

% Initialize nodes
nodes = init_nodes(cfg);

% Precompute distance matrix
D = distance_matrix([nodes.x], [nodes.y], [nodes.depth]);

% Stats arrays
numNodes = cfg.N;
aliveHistory = zeros(numNodes, cfg.rounds);
deadRounds = zeros(1, cfg.rounds);

fprintf('Starting UANSim MATLAB (DBR) simulation with %d nodes, %d rounds\n', cfg.N, cfg.rounds);

for r = 1:cfg.rounds
    % Run one round: sensing + DBR forwarding + energy updates
    [nodes, stat] = simulate_round(nodes, D, cfg, r);
    
    % collect history
    aliveHistory(:,r) = [nodes.energy]';
    deadRounds(r) = sum([nodes.energy] <= 0);
    
    % plot snapshot every few rounds
    if mod(r, cfg.plot_step)==0 || r==1 || r==cfg.rounds
        plot_snapshot(nodes, cfg, r, stat.CHlist);
    end
    
    if all([nodes.energy] <= 0)
        fprintf('All nodes dead at round %d\n', r);
        break;
    end
end

% Report basic metrics
metrics_report(aliveHistory, cfg);
plot_dbr_metrics(aliveHistory, cfg);
fprintf('Simulation finished.\n');
