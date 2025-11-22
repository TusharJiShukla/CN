function [bestMask, bestFitness] = genetic_CH_selection(nodes, popSize, generations, pCH, packetSize, E_elec, E_amp, sink, D)
% Chromosome: binary vector length N, 1-> cluster head
N = numel(nodes);
% Initialize population with bias toward pCH fraction ones
pop = rand(popSize, N) < pCH;

% Fitness: minimize total predicted energy spent in this round
bestFitness = inf;
bestMask = pop(1,:);

for g=1:generations
    fitness = zeros(popSize,1);
    for k=1:popSize
        mask = pop(k,:);
        if sum(mask)==0
            fitness(k) = 1e6; continue;
        end
        % For each node, compute energy cost this round (approx)
        cost = 0;
        for i=1:N
            if mask(i)==1
                % a CH: will receive from members and transmit to sink
                % find members (nodes that will choose this CH as nearest among CHs)
                % build CH list
                CHs = find(mask==1);
                % assign each non-CH to nearest CH
                % compute distances quickly:
                d_to_ch = min(D(~mask, mask), [], 2); % but mapping is awkward; easier compute brute-force
            end
        end
        % Simpler approximate cost:
        % non-CH will send to nearest CH: estimate average distance to CH
        CHs = find(mask==1);
        if isempty(CHs)
            fitness(k) = 1e6; continue;
        end
        % compute for each non-CH:
        for i=1:N
            if mask(i)==0
                dmin = min(D(i, CHs));
                cost = cost + energy_tx(packetSize, E_elec, E_amp, dmin);
            end
        end
        % CH cost: receive from members (assume avg members = (N/CHs -1))
        avgMembers = (N - numel(CHs)) / numel(CHs);
        % CH receives avgMembers packets, and each CH transmits one aggregated to sink
        for ch = CHs
            % receive cost:
            cost = cost + avgMembers * energy_rx(packetSize, E_elec);
            % transmit to sink
            d2sink = norm([nodes(ch).x nodes(ch).y] - sink);
            cost = cost + energy_tx(packetSize, E_elec, E_amp, d2sink);
        end
        fitness(k) = cost;
    end
    % selection (tournament)
    [~, idx] = sort(fitness);
    eliteCount = max(1, round(0.2*popSize));
    newpop = pop(idx(1:eliteCount), :);
    % create rest by crossover & mutation
    while size(newpop,1) < popSize
        % select parents by roulette on inverse-fitness
        probs = (1./(fitness + 1e-9));
        probs = probs / sum(probs);
        p1 = pop( randsample(1:popSize,1,true,probs), :);
        p2 = pop( randsample(1:popSize,1,true,probs), :);
        % single-point crossover
        pt = randi([1 N-1]);
        child = [p1(1:pt) p2(pt+1:end)];
        % mutation
        mut_rate = 0.01;
        flip = rand(1,N) < mut_rate;
        child(flip) = ~child(flip);
        % ensure at least one CH (if none, randomly flip one)
        if sum(child)==0
            child(randi(N)) = 1;
        end
        newpop = [newpop; child];
    end
    pop = newpop;
    % update best
    if fitness(idx(1)) < bestFitness
        bestFitness = fitness(idx(1));
        bestMask = pop(idx(1),:);
    end
end
% ensure output is logical row
bestMask = logical(bestMask);
end
