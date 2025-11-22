function metrics_report(aliveHistory, cfg)
% Determine FND, HND, LND
[N, R] = size(aliveHistory);
aliveCounts = sum(aliveHistory > 0, 1);
firstDead = find(aliveCounts <= (N-1), 1); % first node died
halfDead = find(aliveCounts <= N/2, 1);
allDead = find(aliveCounts == 0, 1);

fprintf('\n=== Metrics ===\n');
if isempty(firstDead), fprintf('FND: > %d rounds\n', R); else fprintf('FND: round %d\n', firstDead); end
if isempty(halfDead), fprintf('HND: > %d rounds\n', R); else fprintf('HND: round %d\n', halfDead); end
if isempty(allDead), fprintf('LND: > %d rounds\n', R); else fprintf('LND: round %d\n', allDead); end
end
