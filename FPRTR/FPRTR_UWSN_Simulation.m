%% FPRTR_UWSN_Simulation.m
% Implements the core logic of the Fault Persistent Real Time Routing (FPRTR)
% algorithm for UWSN as described in the paper SSRN ID 3166507.
% Focuses on deployment, energy model, clustering, and real-time deadline-based forwarding.

% --- 1. Simulation Setup and Initialization ---
clear; clc;
disp('Starting FPRTR UWSN Simulation...');

% Network Parameters
NUM_NODES = 50;                  % Total number of sensor nodes (N) [cite: 328]
AREA_SIZE = 1000;                % Cube side length (in meters) for deployment
MAX_DEPTH = 1000;
SINK_POS = [AREA_SIZE/2, AREA_SIZE/2, 0]; % Surface Sink node position (Z=0)
INITIAL_ENERGY = 100;            % Initial battery energy (Joules)
TRANSMISSION_RANGE = 200;        % Node communication range (meters)
PIPE_RADIUS = 50;                % For geometric forwarding restriction (if used, not key to FPRTR)
U = 1.5;                         % Energy dispersion factor (u) for attenuation [cite: 184]
K = 2;                           % Path loss spreading factor (k=2 for spherical spreading) [cite: 212]

% Real-Time/MAC Parameters
TDMA_SLOT_TIME = 0.05;           % Duration of one TDMA slot (seconds)
ACOUSTIC_SPEED = 1500;           % Speed of sound in water (m/s) [cite: 98]
PACKET_SIZE = 256 * 8;           % Packet size in bits (256 Bytes) [cite: 140]
DATA_RATE = 9600;                % Transmission rate (bits/s) [cite: 146]

% --- 2. Node Deployment and Structure ---
% Nodes are deployed randomly in 3D (X, Y, Z)
Nodes.ID = 1:NUM_NODES;
Nodes.X = rand(1, NUM_NODES) * AREA_SIZE;
Nodes.Y = rand(1, NUM_NODES) * AREA_SIZE;
Nodes.Z = rand(1, NUM_NODES) * MAX_DEPTH;
Nodes.Pos = [Nodes.X; Nodes.Y; Nodes.Z]';
Nodes.Energy = ones(1, NUM_NODES) * INITIAL_ENERGY; % Residual Energy
Nodes.isCH = zeros(1, NUM_NODES);                  % Cluster Head status
Nodes.ClusterID = zeros(1, NUM_NODES);             % Cluster Membership

% --- 3. Clustering and CH Selection (Highest Residual Energy) ---
NUM_CLUSTERS_PER_DIM = 2; % Define 2x2x2 = 8 clusters for simplicity
cluster_size_x = AREA_SIZE / NUM_CLUSTERS_PER_DIM;
cluster_size_y = AREA_SIZE / NUM_CLUSTERS_PER_DIM;
cluster_size_z = MAX_DEPTH / NUM_CLUSTERS_PER_DIM;
cluster_counter = 0;

for cx = 1:NUM_CLUSTERS_PER_DIM
    for cy = 1:NUM_CLUSTERS_PER_DIM
        for cz = 1:NUM_CLUSTERS_PER_DIM % Iterate through 3D partitions
            cluster_counter = cluster_counter + 1;
            
            % Define the boundaries for the current cluster
            x_min = (cx-1) * cluster_size_x; x_max = cx * cluster_size_x;
            y_min = (cy-1) * cluster_size_y; y_max = cy * cluster_size_y;
            z_min = (cz-1) * cluster_size_z; z_max = cz * cluster_size_z;
            
            % Find nodes within this cluster region
            idx = find(Nodes.X >= x_min & Nodes.X < x_max & ...
                       Nodes.Y >= y_min & Nodes.Y < y_max & ...
                       Nodes.Z >= z_min & Nodes.Z < z_max);
                   
            if ~isempty(idx)
                % Assign Cluster ID
                Nodes.ClusterID(idx) = cluster_counter;
                
                % CH Selection: Node with the highest residual energy 
                [max_energy, ch_local_idx] = max(Nodes.Energy(idx));
                ch_global_idx = idx(ch_local_idx);
                Nodes.isCH(ch_global_idx) = 1;
                disp(['Cluster ', num2str(cluster_counter), ' CH is Node ', num2str(ch_global_idx), ' with energy ', num2str(max_energy)]);
            end
        end
    end
end

% --- 4. Acoustic and Energy Model Functions (Paper Equations) ---

% Function to calculate Time to transmit packet T_p (Equation 1)
Tp = @(Sp, S) Sp / S; 

% Function to calculate Water absorbent coefficient A_coefficient (Simplified Eq. 2)
% NOTE: This function requires frequency (f) in kHz. Using a placeholder simplified version.
A_coeff = @(f) 0.11 * (10^(-3) * f^2 / (1 + f^2)) + 44 * (10^(-3) * f^2 / (4100 + f^2)) + 2.75 * 10^(-7) * f^2 + 3 * 10^(-6);

% Function to calculate Energy Attenuation A(d) (Simplified Eq. 3 for path loss)
% A(l,f) = (l/lr)^k * a(f)l-lr (Paper Eq. 209) is the common model used.
% We use the simplified common form for practical UWSN simulation: A(d, f) = d^k * alpha(f)^d
Atten = @(d, f) (d / 1)^K * (10^(A_coeff(f)/10))^d; 

% Function to calculate Energy utilized for transmitting E_t(d) (Simplified Eq. 4)
% E_t(d) = T_hr * T_p * A(d) (Paper Eq. 186)
E_tx = @(d, f, Sp, S, Thr) Thr * Tp(Sp, S) * Atten(d, f);

% --- 5. FPRTR Real-Time Message Definition and Scheduling Simulation ---

% Define a Message Structure for the real-time simulation (similar to paper T1, T2, T3)
% [ID, Arrival_Slot, Duration(Tp), Deadline_Slot, Hops_to_Sink_Min]
Messages = [
    1, 1, Tp(PACKET_SIZE, DATA_RATE)/TDMA_SLOT_TIME, 20, 3; % T1: Hard Real-Time (Deadline 20 slots)
    2, 5, Tp(PACKET_SIZE, DATA_RATE)/TDMA_SLOT_TIME, 50, 5; % T2: Soft Real-Time (Deadline 50 slots)
    3, 1, Tp(PACKET_SIZE, DATA_RATE)/TDMA_SLOT_TIME, 35, 4  % T3: Moderate Real-Time (Deadline 35 slots)
]; 

% Simulation of a Cluster Head (e.g., Node 1) for scheduling logic
CH_ID = find(Nodes.isCH == 1, 1); % Get the ID of the first found CH
if isempty(CH_ID)
    disp('No Cluster Head selected. Exiting.'); return;
end
CH_Queue = []; % [MessageID, Arrival_Slot, Deadline_Slot, Estimated_Time_Needed]
Current_Slot = 1;
MAX_SIM_SLOTS = 60;

disp(['Processing Scheduler at Cluster Head Node ', num2str(CH_ID), '...']);
disp('----------------------------------------------------');

for slot = 1:MAX_SIM_SLOTS
    % --- Arrival Check (Simulating message generation at the source node) ---
    for i = 1:size(Messages, 1)
        if Messages(i, 2) == slot
            % Message arrived, add to CH queue
            message_data = Messages(i, :);
            % Use the minimum estimated hops to calculate the minimum required time
            min_time_needed = message_data(5) * (message_data(3) + 2); % Hops * (Tx_Time + Guard_Time)
            CH_Queue = [CH_Queue; message_data(1), message_data(2), message_data(4), min_time_needed];
            disp(['[Slot ', num2str(slot, '%02d'), '] ARRIVAL: Msg ', num2str(message_data(1)), ', Deadline: ', num2str(message_data(4))]);
        end
    end
    
    % --- EDF Scheduling (Earliest Deadline First) ---
    if ~isempty(CH_Queue)
        % Sort the queue by the Deadline_Slot (Column 3) in ascending order 
        [~, sorted_idx] = sort(CH_Queue(:, 3));
        CH_Queue = CH_Queue(sorted_idx, :);
        
        % The highest priority message is the one at the top (lowest deadline)
        msg_to_process = CH_Queue(1, :);
        CH_Queue(1, :) = []; % Remove from queue (it's being processed/transmitted)

        % --- Real-Time Deadline Check (FPRTR Core Logic) ---
        msg_deadline = msg_to_process(3);
        msg_min_time_needed = msg_to_process(4);
        
        % Time remaining on the deadline
        time_elapsed = slot - msg_to_process(2);
        remaining_deadline = msg_deadline - time_elapsed;
        
        disp(['[Slot ', num2str(slot, '%02d'), '] PROCESS: Msg ', num2str(msg_to_process(1)), ...
              ' (Deadline: ', num2str(msg_deadline), '). Queue size: ', num2str(size(CH_Queue, 1))]);
          
        if remaining_deadline <= msg_min_time_needed
            % Message is discarded because the time needed to reach the sink
            % is greater than the remaining time before the deadline 
            disp('        ❌ DISCARDED: Deadline cannot be met (Fault Persistent Check).');
            disp(['          Remaining Deadline: ', num2str(remaining_deadline), ' slots. Min Time Needed: ', num2str(msg_min_time_needed), ' slots.']);
        else
            % Message is forwarded (Multipath/Epidemic logic would choose the next node(s))
            disp('        ✅ FORWARDED: Real-Time Constraint Met. Proceeding with Epidemic Forwarding...');
            % In a full model, this is where the node would decrease its energy by E_tx()
            Nodes.Energy(CH_ID) = Nodes.Energy(CH_ID) - 0.1; % Placeholder energy loss
        end
    else
        % Node is idle (TDMA slot used for a 'hello message' or synchronization [cite: 231])
        disp(['[Slot ', num2str(slot, '%02d'), '] IDLE: Sending Hello/Sync Message.']);
    end
end

% --- 6. Results Visualization (Simple 2D Plot) ---
figure;
scatter(Nodes.X, Nodes.Y, 50, Nodes.Energy, 'filled'); % Size 50, color by energy
hold on;
% Highlight Cluster Heads
ch_idx = find(Nodes.isCH == 1);
scatter(Nodes.X(ch_idx), Nodes.Y(ch_idx), 150, Nodes.Energy(ch_idx), 'p', 'filled', 'MarkerEdgeColor', 'k');
title('UWSN Deployment and Cluster Heads (Colored by Residual Energy)');
xlabel('X Coordinate (m)');
ylabel('Y Coordinate (m)');
colorbar;
colormap(jet);
grid on;