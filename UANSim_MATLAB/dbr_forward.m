function [txPlan, CHlist] = dbr_forward(nodes, D, cfg)
% For this simplified simulator:
% - Source: all nodes generate one packet and attempt to forward to sink.
% - DBR rule: a node will forward packet to a neighbor only if neighbor.depth < node.depth
% - If no neighbor is shallower within range, node attempts direct to sink.
% - txPlan: array of structs {src, nextHop, dist}
N = numel(nodes);
txPlan = [];
CHlist = []; % not used here but kept to match visualizer interface

% Build neighbor lists based on radioRange
for i=1:N
    if nodes(i).energy <= 0, continue; end
    neighbors = find(D(i,:) <= cfg.radioRange & (1:N)~=i);
    % Among neighbors choose candidate next hop(s) with depth < my depth and minimal depth (closest to surface)
    better = [];
    for nb = neighbors
        if nodes(nb).depth < nodes(i).depth
            better(end+1) = nb;
        end
    end
    if ~isempty(better)
        % choose the neighbor that has minimum depth (closest to surface)
        [~, idx] = min([nodes(better).depth]);
        next = better(idx);
        txPlan(end+1).src = i; %#ok<*AGROW>
        txPlan(end).nextHop = next;
        txPlan(end).dist = D(i,next);
    else
        % fallback: send directly to sink
        txPlan(end+1).src = i;
        txPlan(end).nextHop = 0; % sink marker
        % distance to sink:
        dx = nodes(i).x - cfg.sink(1);
        dy = nodes(i).y - cfg.sink(2);
        dz = nodes(i).depth - cfg.sink(3);
        txPlan(end).dist = sqrt(dx^2 + dy^2 + dz^2);
    end
end
end
