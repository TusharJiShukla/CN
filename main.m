% main.m
clear; close all; clc;

% ------------------ Simulation parameters ------------------
numNodes = 50;          % number of sensor nodes
areaX = 200; areaY = 200; % deployment area (meters)
sink = [100, 250];      % sink (surface) position (outside areaY to simulate surface)
initEnergy = 1;         % initial energy in Joules (per node)
packetSize = 4000;      % bits per packet
E_elec = 50e-9;         % energy per bit for tx/rx (J/bit)
E_amp = 100e-12;        % amp energy (J/bit/m^2) (free space simplified)
rounds = 200;           % number of rounds
popSize = 30;           % GA population size
generations = 30;       % GA generations per round
pCH = 0.05;             % expected fraction of CHs (for GA bias)

% ------------------ Initialize nodes ------------------------
nodes = init_nodes(numNodes, areaX, areaY, initEnergy);

% Precompute distances
D = distance_matrix([nodes.x]', [nodes.y]');

% Stats
dead = zeros(1,rounds);
aliveHistory = zeros(numNodes, rounds);

% Simulation rounds
for r = 1:rounds
    % Build fitness: run GA to select CH set for this round
    [CH_mask, bestFitness] = genetic_CH_selection(nodes, popSize, generations, pCH, packetSize, E_elec, E_amp, sink, D);
    CH_idx = find(CH_mask==1);
    
    % Form clusters (assign each non-CH node to nearest CH)
    clusters = form_clusters(nodes, CH_idx, D);
    
    % Data transmission: each non-CH -> CH, then CH -> sink
    % Compute energy consumption and update nodes
    for i = 1:numNodes
        if nodes(i).energy <= 0
            continue;
        end
        if ismember(i, CH_idx)
            % CH aggregates data from members (assume one packet per member)
            members = clusters{i}; % for CH i, store members
            numMembers = length(members);
            % receive from members
            for m = members
                if m==i, continue; end
                % rx energy at CH
                nodes(i).energy = nodes(i).energy - energy_rx(packetSize, E_elec);
                % tx energy for member sending
                nodes(m).energy = nodes(m).energy - energy_tx(packetSize, E_elec, E_amp, D(m,i));
            end
            % CH transmits aggregated packet to sink (assume aggregated size = packetSize)
            d2sink = norm([nodes(i).x nodes(i).y] - sink);
            nodes(i).energy = nodes(i).energy - energy_tx(packetSize, E_elec, E_amp, d2sink);
        else
            % non-CH nodes: their tx to CH handled above when CH iterated members
            % But to be safe, if not assigned (no CH) - they try direct to sink
            chOfNode = find(cellfun(@(c) ismember(i,c), clusters),1);
            if isempty(chOfNode)
                d2sink = norm([nodes(i).x nodes(i).y] - sink);
                nodes(i).energy = nodes(i).energy - energy_tx(packetSize, E_elec, E_amp, d2sink);
            end
        end
    end
    
    % Update dead/alive stats
    alive = sum([nodes.energy] > 0);
    dead(r) = numNodes - alive;
    aliveHistory(:,r) = [nodes.energy]';
    
    % Plot snapshot
    update_plot(nodes, CH_idx, sink, r);
    
    % Stop if all dead
    if alive==0
        fprintf('All nodes dead at round %d\n', r);
        break;
    end
end

% Final plot: nodes energy over rounds
figure; hold on;
for i=1:numNodes
    plot(1:r, max(0, aliveHistory(i,1:r)), 'LineWidth', 1);
end
xlabel('Round'); ylabel('Node Energy (J)');
title('Node energy vs rounds');
grid on;
