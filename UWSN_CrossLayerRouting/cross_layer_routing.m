function nodes = cross_layer_routing(nodes, sink, D, LQ, packetSize, E_elec, E_amp)
numNodes = numel(nodes);

for i = 1:numNodes
    if nodes(i).energy <= 0
        continue; % skip dead
    end

    % --- Select next hop (best neighbor based on energy & link quality) ---
    score = zeros(1, numNodes);
    for j = 1:numNodes
        if j ~= i && nodes(j).energy > 0 && D(i,j) > 0
            score(j) = (nodes(j).energy * LQ(i,j)) / (D(i,j)^2);
        end
    end
    [~, nextHop] = max(score);

    % --- Compute transmission distance ---
    if isempty(nextHop) || score(nextHop) == 0
        d = sqrt((nodes(i).x - sink(1))^2 + (nodes(i).y - sink(2))^2);
        [Etx, ~] = energy_model(packetSize, E_elec, E_amp, d);
        nodes(i).energy = nodes(i).energy - Etx;
    else
        d = D(i, nextHop);
        [Etx, Erx] = energy_model(packetSize, E_elec, E_amp, d);
        nodes(i).energy = nodes(i).energy - Etx;
        nodes(nextHop).energy = nodes(nextHop).energy - Erx;
    end

    % --- Bound energies ---
    nodes(i).energy = max(nodes(i).energy, 0);
end
end
