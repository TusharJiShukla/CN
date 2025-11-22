function clusters = form_clusters(nodes, CH_idx, D)
N = numel(nodes);
clusters = cell(N,1);
if isempty(CH_idx)
    % no CHs => everyone sends to sink (no clusters)
    for i=1:N
        clusters{i} = i;
    end
    return;
end
for i=1:N
    if ismember(i, CH_idx)
        clusters{i} = []; % will add members later
    end
end
for i=1:N
    if ismember(i, CH_idx)
        continue;
    end
    % find nearest CH
    dvals = D(i, CH_idx);
    [~, idmin] = min(dvals);
    chosenCH = CH_idx(idmin);
    % add to chosenCH's member list
    clusters{chosenCH} = [clusters{chosenCH}, i];
end
% Also add each CH to its own list
for ch = CH_idx
    clusters{ch} = unique([ch clusters{ch}]);
end
end
