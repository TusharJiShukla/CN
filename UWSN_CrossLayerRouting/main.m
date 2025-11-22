<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> 557a42c (added CrossLayerRouting code)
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
<<<<<<< HEAD
=======
=======
% ===================== main.m =====================
% Cross-Layer Routing Simulation in UWSN
% ==================================================

clc; clear; close all;

% -------------------- Simulation Parameters --------------------
numNodes   = 40;          % number of sensor nodes
areaX      = 200; areaY = 200;
sink       = [100, 250];  % sink/base-station position
initEnergy = 1;           % initial node energy (J)
packetSize = 4000;        % bits per packet
E_elec     = 50e-9;       % electronics energy (J/bit)
E_amp      = 100e-10;     % amplifier energy (J/bit/m^2)
rounds     = 200;         % total simulation rounds

% -------------------- Initialize Nodes -------------------------
nodes = init_nodes(numNodes, areaX, areaY, initEnergy);
D     = distance_matrix([nodes.x]', [nodes.y]');
aliveHistory = zeros(numNodes, rounds);
aliveCount   = zeros(1, rounds);

% -------------------- Simulation Loop --------------------------
for r = 1:rounds
    % 1. Compute link quality (cross-layer info)
    LQ = link_quality(D);

    % 2. Perform routing and energy updates
    nodes = cross_layer_routing(nodes, sink, D, LQ, packetSize, E_elec, E_amp);

    % 3. Store remaining energy
    aliveHistory(:,r) = [nodes.energy]';
    aliveCount(r) = sum([nodes.energy] > 0);

    % 4. Plot network snapshot
    update_plot(nodes, sink, r);

    % 5. Stop if all nodes are dead
    if all([nodes.energy] <= 0)
>>>>>>> cbb566c (added CrossLayerRouting code)
>>>>>>> 557a42c (added CrossLayerRouting code)
        fprintf('All nodes dead at round %d\n', r);
        break;
    end
end

<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> 557a42c (added CrossLayerRouting code)
% Final plot: nodes energy over rounds
figure; hold on;
for i=1:numNodes
    plot(1:r, max(0, aliveHistory(i,1:r)), 'LineWidth', 1);
end
xlabel('Round'); ylabel('Node Energy (J)');
title('Node energy vs rounds');
grid on;
<<<<<<< HEAD
=======
=======
% -------------------- Energy Graph -----------------------------
figure; hold on;
for i = 1:numNodes
    plot(1:r, max(0, aliveHistory(i,1:r)), 'LineWidth', 1);
end
xlabel('Rounds'); ylabel('Node Energy (J)');
title('Node Energy vs Rounds - Cross Layer Routing');
grid on;

% -------------------- Alive Nodes Graph ------------------------
figure;
plot(1:r, aliveCount(1:r), 'LineWidth', 2, 'Color', 'b');
xlabel('Rounds'); ylabel('Alive Nodes');
title('Alive Nodes vs Rounds - Cross Layer Routing');
grid on;

fprintf('Simulation completed till round %d.\n', r);
% ===============================================================
>>>>>>> cbb566c (added CrossLayerRouting code)
>>>>>>> 557a42c (added CrossLayerRouting code)
