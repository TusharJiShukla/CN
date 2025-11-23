% qlaco_simulation_main.m
% Dynamic simulation of QLACO routing algorithm. Focuses on final results (plots).

clear; clc; close all;

% --- 1. Simulation Setup ---
NUM_ROUNDS = 50; % Number of simulation rounds (transmission attempts)
MAX_DEPTH = 5000; % For depth normalization

% --- 2. Initialize Nodes and Parameters ---
NODE_I_ID = 10;
INITIAL_ENERGY = 100;

% Suppress the 'Node X initialized.' message from the class constructor
NodeI = QLACO_Node(NODE_I_ID, INITIAL_ENERGY); 

% Define Neighbor IDs
NODE_N1_ID = 11; % Shallow, high stability (GOOD)
NODE_N2_ID = 12; % Deep, low stability (BAD)
NODE_N3_ID = 13; % Medium, high energy (MEDIUM)

% Static Neighbor Status (Simulated Beacon Info)
NeighborData = containers.Map('KeyType', 'double', 'ValueType', 'any');
% [residual_energy, link_stability (F_ij), depth_normalized (D_j)]
NeighborData(NODE_N1_ID) = struct('E', 85, 'F', 0.9, 'D_norm', 500/MAX_DEPTH);
NeighborData(NODE_N2_ID) = struct('E', 30, 'F', 0.3, 'D_norm', 4000/MAX_DEPTH);
NeighborData(NODE_N3_ID) = struct('E', 95, 'F', 0.7, 'D_norm', 2000/MAX_DEPTH);

% Update Node I's view of its neighbors
neighbors_list = NeighborData.keys;
for i = 1:length(neighbors_list)
    id = neighbors_list{i};
    data = NeighborData(id);
    NodeI = NodeI.update_neighbor_status(id, data.E, data.F, data.D_norm);
end

% --- 3. Simulation Variables ---
Q_N1_history = zeros(1, NUM_ROUNDS);
Q_N2_history = zeros(1, NUM_ROUNDS);
Q_N3_history = zeros(1, NUM_ROUNDS);
Best_Hop_history = cell(1, NUM_ROUNDS);

% --- 4. Dynamic Simulation Loop (Silent Execution) ---
% disp('Starting dynamic QLACO simulation...'); % Suppressed detailed start message

for round = 1:NUM_ROUNDS
    % --- Randomly determine the outcome and future reward for each path ---
    
    % N1 (GOOD Path) - High success rate, high future reward (Q_max)
    success_N1 = rand() < 0.9; 
    Q_max_N1 = 4.0 + rand() * 1.0; 
    
    % N2 (BAD Path) - Low success rate, low future reward
    success_N2 = rand() < 0.3; 
    Q_max_N2 = 0.5 + rand() * 1.0; 
    
    % N3 (MEDIUM Path) - Medium success rate, medium future reward
    success_N3 = rand() < 0.7; 
    Q_max_N3 = 2.0 + rand() * 1.0; 
    
    % --- Q-Value Updates (The Learning Process) ---
    NodeI = NodeI.update_q_value(NODE_N1_ID, Q_max_N1, success_N1);
    NodeI = NodeI.update_q_value(NODE_N2_ID, Q_max_N2, success_N2);
    NodeI = NodeI.update_q_value(NODE_N3_ID, Q_max_N3, success_N3);

    % --- Record History ---
    Q_N1_history(round) = NodeI.Q_table(NODE_N1_ID);
    Q_N2_history(round) = NodeI.Q_table(NODE_N2_ID);
    Q_N3_history(round) = NodeI.Q_table(NODE_N3_ID);

    % --- Next Hop Selection (Greedy) ---
    [best_neighbor, ~] = NodeI.next_hop_selection();
    Best_Hop_history{round} = num2str(best_neighbor);
    
    % Simulate energy consumption (optional)
    NodeI.residual_energy = NodeI.residual_energy - 0.1; 
end

% --- 5. Display End Result Summary ---
disp(' ');
disp('====================================================');
disp('✅ QLACO Simulation Complete. Final Results:');
disp('====================================================');

% Display Final Q-Table
disp('Final Q-Table (ID: Q-Value):');
neighbor_ids = cell2mat(NodeI.Q_table.keys);
q_values = cell2mat(NodeI.Q_table.values);
for i = 1:length(neighbor_ids)
    fprintf('  Node %d: %.4f\n', neighbor_ids(i), q_values(i));
end

% Display Final Selection
[final_hop, max_q] = NodeI.next_hop_selection();
disp(' ');
fprintf('➡️ Node %d chooses **Node %d** as the long-term best next hop (Max Q: %.4f).\n', NODE_I_ID, final_hop, max_q);
disp('====================================================');

% --- 6. Plotting Results ---

figure('Name', 'QLACO Q-Value Evolution and Selection');

% Subplot 1: Q-Value Evolution over Rounds
subplot(2, 1, 1);
hold on;
plot(1:NUM_ROUNDS, Q_N1_history, 'LineWidth', 2, 'DisplayName', ['Q-Value N', num2str(NODE_N1_ID)]);
plot(1:NUM_ROUNDS, Q_N2_history, 'LineWidth', 2, 'DisplayName', ['Q-Value N', num2str(NODE_N2_ID)]);
plot(1:NUM_ROUNDS, Q_N3_history, 'LineWidth', 2, 'DisplayName', ['Q-Value N', num2str(NODE_N3_ID)]);
hold off;
title('\fontsize{14}\bf QLACO Q-Value Evolution Over Transmission Rounds');
xlabel('Transmission Round');
ylabel('Q-Value');
legend('show', 'Location', 'best');
grid on;

% Subplot 2: Selected Next Hop Over Rounds
subplot(2, 1, 2);
Best_Hop_numeric = str2double(Best_Hop_history); 
bar(1:NUM_ROUNDS, Best_Hop_numeric, 'FaceColor', [0.3 0.5 0.7], 'EdgeColor', 'k');
title('\fontsize{14}\bf Node I''s Next-Hop Selection (Greedy)');
xlabel('Transmission Round');
ylabel('Selected Neighbor ID');
yticks([NODE_N1_ID, NODE_N2_ID, NODE_N3_ID]);
ylim([min([NODE_N1_ID, NODE_N2_ID, NODE_N3_ID]) - 1, max([NODE_N1_ID, NODE_N2_ID, NODE_N3_ID]) + 1]); 
grid on;