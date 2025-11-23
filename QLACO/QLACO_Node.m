classdef QLACO_Node
    % QLACO_Node: Implements the node-level logic for the QLACO routing algorithm.

    properties
        id              % Node ID
        initial_energy  % Initial energy for normalization
        residual_energy % Current residual energy
        
        % Weights (Set in the main script for easy modification)
        ALPHA1 = 0.5; BETA1 = 0.5; GAMMA1 = 0.5; % Success reward weights
        ALPHA2 = 0.2; BETA2 = 0.2; GAMMA2 = 0.2; % Penalty reward weights

        % Q-learning parameters
        LEARNING_RATE = 0.1;    % Alpha
        DISCOUNT_FACTOR = 0.8;  % Gamma

        % Q-Table: Stores Q(neighbor_id) values. 
        % Key: neighbor_id, Value: Q-value
        Q_table = containers.Map('KeyType', 'double', 'ValueType', 'double');
        
        % Neighbors' status. 
        % Key: neighbor_id, Value: struct('energy', E, 'stability', F, 'depth_norm', D)
        neighbors_status = containers.Map('KeyType', 'double', 'ValueType', 'any');
    end

    methods
        function obj = QLACO_Node(node_id, initial_energy)
            % Constructor
            obj.id = node_id;
            obj.initial_energy = initial_energy;
            obj.residual_energy = initial_energy;
            disp(['Node ', num2str(obj.id), ' initialized.']);
        end

        function obj = update_neighbor_status(obj, neighbor_id, residual_energy, link_stability, neighbor_depth_norm)
            % Simulates receiving a beacon frame and updates neighbor status.
            % neighbor_depth_norm: D_j (Normalized Depth of the neighbor)
            
            % Update neighbor status
            status.energy = residual_energy;
            status.stability = link_stability;
            status.depth_norm = neighbor_depth_norm; % D_j parameter
            obj.neighbors_status(neighbor_id) = status;

            % Initialize Q-value if new neighbor
            if ~obj.Q_table.isKey(neighbor_id)
                obj.Q_table(neighbor_id) = 0.0;
            end
        end

        function reward = calculate_reward(obj, neighbor_id, success)
            % Calculates the direct reward R (Eq. 14 & 17).
            
            if ~obj.neighbors_status.isKey(neighbor_id)
                reward = -inf; % Invalid action
                return;
            end

            status = obj.neighbors_status(neighbor_id);

            % 1. Energy Parameter E_j (Eq. 16)
            E_j = status.energy / obj.initial_energy; % Normalized residual energy (0 to 1)

            % 2. Link Stability/Latency Parameter F_ij (Eq. 15)
            F_ij = status.stability; % Link Stability (0 to 1)
            
            % 3. Depth Parameter D_j (Normalized Depth of the neighbor)
            D_j = status.depth_norm; % Normalized Depth (0 to 1)

            % --- QLACO Reward Definition (Equation 14 & 17) ---
            if success
                % R_s_t_s_t+1^a_t (Successful transmission)
                % Formula: -BETA1 * F_ij - ALPHA1 * D_j + GAMMA1 * E_j
                reward = -obj.BETA1 * F_ij - obj.ALPHA1 * D_j + obj.GAMMA1 * E_j;
            else
                % R_s_t_s_t^a_t (Failed transmission/Penalty)
                % Formula: -BETA2 * F_ij - ALPHA2 * D_j + GAMMA2 * E_j 
                reward = -obj.BETA2 * F_ij - obj.ALPHA2 * D_j + obj.GAMMA2 * E_j;
            end
        end

        function obj = update_q_value(obj, neighbor_id, next_hop_Q_max, success)
            % Updates the Q-value (Equation 11c).
            % next_hop_Q_max: max(Q(s', a'))
            
            R_t = obj.calculate_reward(neighbor_id, success);
            
            if isinf(R_t)
                disp(['Warning: Attempted to update Q-value for uninitialized neighbor ', num2str(neighbor_id)]);
                return;
            end

            old_Q = obj.Q_table(neighbor_id);
            
            % Q-learning Update Rule: Q(s, a) = Q(s, a) + LR * [R + Gamma * max(Q(s', a')) - Q(s, a)]
            new_Q = old_Q + obj.LEARNING_RATE * (R_t + obj.DISCOUNT_FACTOR * next_hop_Q_max - old_Q);
            
            obj.Q_table(neighbor_id) = new_Q;
        end

        function [best_neighbor, max_Q] = next_hop_selection(obj, forbidden_list)
            % Chooses the next hop based on the maximum Q-value (greedy choice).
            % forbidden_list: Anti-void mechanism (optional).
            
            if nargin < 2
                forbidden_list = []; % Default empty list
            end

            neighbor_ids = cell2mat(obj.Q_table.keys);
            
            if isempty(neighbor_ids)
                best_neighbor = [];
                max_Q = -inf;
                return;
            end
            
            max_Q = -inf;
            best_neighbor = [];

            % Filter neighbors
            eligible_neighbors = setdiff(neighbor_ids, forbidden_list);
            
            if isempty(eligible_neighbors)
                disp('No eligible neighbors (all are forbidden).');
                return;
            end

            % Find the neighbor with the maximum Q-value
            for i = 1:length(eligible_neighbors)
                neighbor_id = eligible_neighbors(i);
                Q_value = obj.Q_table(neighbor_id);
                
                if Q_value > max_Q
                    max_Q = Q_value;
                    best_neighbor = neighbor_id;
                end
            end
        end
    end
end