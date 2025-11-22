function plot_dbr_metrics(aliveHistory, cfg)
% Plotting overall network statistics
[N, R] = size(aliveHistory);

aliveCounts = sum(aliveHistory > 0, 1);
avgEnergy = mean(aliveHistory, 1);
packetsForwarded = (N - aliveCounts) .* 0.2; % Dummy approximation for throughput feel

figure('Name', 'DBR Performance Metrics');

% 1️⃣ Alive Nodes vs Rounds
subplot(3,1,1);
plot(1:R, aliveCounts, 'b', 'LineWidth', 1.8);
title('Alive Nodes vs Rounds');
xlabel('Rounds'); ylabel('Alive Nodes');
grid on;

% 2️⃣ Average Energy vs Rounds
subplot(3,1,2);
plot(1:R, avgEnergy, 'm', 'LineWidth', 1.8);
title('Average Node Energy vs Rounds');
xlabel('Rounds'); ylabel('Energy (J)');
grid on;

% 3️⃣ Cumulative Packets Forwarded (unique metric)
subplot(3,1,3);
plot(1:R, cumsum(packetsForwarded), 'c', 'LineWidth', 1.8);
title('Cumulative Packets Forwarded (Throughput Simulation)');
xlabel('Rounds'); ylabel('Packets Forwarded (approx.)');
grid on;

sgtitle('Depth-Based Routing (DBR) - Network Performance Overview');
end
