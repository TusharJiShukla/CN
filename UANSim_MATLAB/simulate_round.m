function [nodes, stat] = simulate_round(nodes, D, cfg, r)
N = numel(nodes);
stat = struct();
% Get DBR forwarding plan
[txPlan, CHlist] = dbr_forward(nodes, D, cfg);
stat.CHlist = CHlist;

% Process transmissions: for each txPlan entry, update energy for sender and receiver
for t = 1:numel(txPlan)
    s = txPlan(t).src;
    if nodes(s).energy <= 0, continue; end
    dist = txPlan(t).dist;
    % tx energy
    Et = energy_tx(cfg.packetSize, cfg.E_elec, cfg.E_amp, dist);
    nodes(s).energy = nodes(s).energy - Et;
    if nodes(s).energy <= 0
        nodes(s).energy = 0; nodes(s).alive = false; continue;
    end
    % if nextHop==0 -> sink (no receive energy modeled for sink)
    if txPlan(t).nextHop ~= 0
        nb = txPlan(t).nextHop;
        if nodes(nb).energy > 0
            Erx = energy_rx(cfg.packetSize, cfg.E_elec);
            nodes(nb).energy = nodes(nb).energy - Erx;
            if nodes(nb).energy <= 0
                nodes(nb).energy = 0; nodes(nb).alive = false;
            end
        end
    end
end

% Optional: mark nodes with energy <=0 as dead
for i=1:N
    if nodes(i).energy <= 0
        nodes(i).alive = false;
    end
end
end
