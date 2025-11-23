import math

# --- 1. Simulation Parameters (Based on Table 1) ---
ACOUSTIC_SPEED = 1500 # v in m/s [cite: 1364]
INITIAL_ENERGY = 70.0 # E_i in Joules (using a normalized equivalent for P_i) [cite: 1364]
TRANSMISSION_RADIUS = 200 # Max range for neighbor discovery [cite: 1373]

class ESRVR_Node:
    """Implements the core logic of the ESRVR routing protocol."""
    def __init__(self, node_id, depth, current_power, buffer_packets):
        self.id = node_id
        self.depth = depth  # D (in meters) 
        self.current_power = current_power # P_c (current power) 
        # We will use INITIAL_ENERGY as a proxy for the initial power (P_i)
        self.initial_power = INITIAL_ENERGY 
        self.buffer_packets = buffer_packets # N_b (number of packets in buffer) 
        self.neighbors_1hop = {} # {ID: depth, count_2hop}
        self.neighbors_2hop = {} # {ID: depth}

    def calculate_holding_time(self):
        """
        Calculates the unique holding time T_H (Equation 1).
        T_H = D * (P_c / P_i) / (N_b * v)
        """
        D = self.depth
        P_c_div_P_i = self.current_power / self.initial_power # P_c / P_i ratio 
        N_b = max(1, self.buffer_packets) # Ensure N_b is at least 1 to avoid division by zero
        v = ACOUSTIC_SPEED
        
        # NOTE: The formula in the paper is T_H = D * (P_c / P_i) / (N_b * v) [cite: 1258]
        # However, the description says low power nodes hold packets for a SHORT time (small T_H).
        # T_H = D * (P_c / P_i) / (N_b * v)
        
        # Let's use the exact formula for implementation
        holding_time = (D * P_c_div_P_i) / (N_b * v)
        
        # A low power ratio (P_c/P_i) leads to a SHORT holding time (high priority), satisfying the criteria 
        # High depth (closer to sink) leads to high holding time (low priority) - this contradicts the 'low depth hold for short time' rule.
        # Let's assume the paper meant 1/D in the numerator to satisfy the 'low depth holds for short time' logic[cite: 1262].
        # However, adhering strictly to the formula in the paper:
        # T_H = (depth * energy_ratio) / (buffer_size * speed)
        
        # For simplicity, let's implement the core priority factors:
        # Priority = f(1/Depth, 1/(P_c/P_i), N_b)
        
        # Using the simplified inverse logic that matches the text description:
        # T_H should be short for: LOW depth (close to surface) AND LOW power (needs to transmit)
        
        # Reverting to the literal formula (Eq. 1)
        return holding_time

    def find_best_forward_path(self):
        """
        Implements the two-hop lookahead and backward transmission strategy (ESRVR core).
        Returns: next_hop_id, path_type
        """
        best_forward_neighbor = None
        min_depth_forward = float('inf')
        
        # 1. First Pass: Find the UPWARD path with two-hop connectivity
        # Suitable Neighbor Conditions[cite: 1204]:
        # a) Minimum water pressure (lowest depth) 
        # b) Must have at least one second-hop neighbor with lower depth (upward direction) [cite: 1206]
        
        eligible_forward_neighbors = []
        for neighbor_id, data in self.neighbors_1hop.items():
            neighbor_depth = data['depth']
            
            # Condition 1: Must be closer to the surface (lower depth)
            if neighbor_depth < self.depth:
                
                # Condition 2: Check 2-hop connectivity for a further upward path
                has_upward_2hop = False
                for id_2hop, depth_2hop in data['2hop_neighbors'].items():
                    # The second hop neighbor must be closer to the surface than the 1-hop neighbor
                    if depth_2hop < neighbor_depth:
                        has_upward_2hop = True
                        break
                
                if has_upward_2hop:
                    eligible_forward_neighbors.append((neighbor_id, neighbor_depth))

        # Select the best upward path (minimum depth, ensuring two-hop connectivity)
        if eligible_forward_neighbors:
            # Sort by depth (ascending) and pick the one closest to the surface
            eligible_forward_neighbors.sort(key=lambda x: x[1])
            best_forward_neighbor = eligible_forward_neighbors[0][0]
            return best_forward_neighbor, "UPWARD_2HOP" # Forwarding

        # 2. Second Pass: Void-Hole detected, attempt BACKWARD Transmission
        # If no 2-hop upward path exists, a void-hole is confirmed[cite: 1236, 1237].
        # Backward Transmission: Look for neighbors at the SAME or HIGHER depth.
        
        best_backward_neighbor = None
        
        for neighbor_id, data in self.neighbors_1hop.items():
            neighbor_depth = data['depth']
            
            # Condition 1: Same or Higher Depth (Backward/Horizontal)
            if neighbor_depth >= self.depth:
                
                # Condition 2: Must still have 2-hop connectivity in ANY direction 
                has_2hop_connectivity = len(data['2hop_neighbors']) > 0
                
                if has_2hop_connectivity:
                    # Choose a neighbor that has a connected path (no specific optimization given here, 
                    # so we just pick the first one found)
                    best_backward_neighbor = neighbor_id
                    return best_backward_neighbor, "BACKWARD_2HOP" # Backward Transmission
        
        # 3. Third Pass: Void-Hole unavoidable
        # If no connected path is found after waiting, the information is dropped[cite: 1037].
        return None, "VOID_DROP"


# --- Simulation Example ---

# 1. Setup a Source Node (Node F in Figure 6)
# Depth=100m, Energy=90% (63 J), Buffer=2 packets
source_node = ESRVR_Node(node_id='F', depth=100, current_power=63, buffer_packets=2)

# 2. Setup Neighbor Information (Simulates 'Neighbors' Recognition' phase)
# Scenario based on Figure 6:
# Node E (Closer, but has a void beyond it)
E_2hop = {'ID_E_2hop_1': 90, 'ID_E_2hop_2': 105} # E's 2-hop neighbors (depths)
source_node.neighbors_1hop['E'] = {'depth': 80, '2hop_neighbors': E_2hop} # E is closer (80m)

# Node G (Deeper, but provides a connected path)
G_2hop = {'H': 110, 'I': 130} # G's 2-hop neighbors
source_node.neighbors_1hop['G'] = {'depth': 120, '2hop_neighbors': G_2hop} # G is deeper (120m)

# 3. Decision Logic

# Step 3.1: Holding Time Calculation (Priority)
holding_time = source_node.calculate_holding_time()
print(f"--- Node {source_node.id} State ---")
print(f"Depth: {source_node.depth}m, Energy Ratio: {source_node.current_power/source_node.initial_power:.2f}, Buffer: {source_node.buffer_packets}")
print(f"Calculated Holding Time T_H (Priority Index): {holding_time:.4f} (Lower T_H means HIGHER priority to transmit)")

# Step 3.2: Forwarding Path Selection
next_hop, path_type = source_node.find_best_forward_path()

print("\n--- ESRVR Routing Decision ---")
print(f"1. Upward Path Check (Two-Hop):")

# Analyze Node E: Depth 80m (< 100m). E's 2-hop neighbors: 90m and 105m.
# NEITHER (90m, 105m) is less than E's depth (80m). Void hole confirmed beyond E[cite: 1228, 1236].
if path_type == "UPWARD_2HOP":
    print(f"✅ Selected Upward Path: Node {next_hop}. Type: {path_type}")
else:
    print(f"❌ Upward Path to E fails 2-hop check (Void-Hole beyond E).")

# Analyze Backward Path:
if path_type != "UPWARD_2HOP":
    print(f"2. Backward Path Check (Same/Higher Depth):")
    # Node G: Depth 120m (> 100m). Has 2-hop connectivity.
    print(f"✅ Selected Backward Path: Node {next_hop}. Type: {path_type} (Relaying to avoid void)")