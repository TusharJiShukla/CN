<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> 557a42c (added CrossLayerRouting code)
function update_plot(nodes, CH_idx, sink, roundNo)
clf;
hold on;
N = numel(nodes);

% Separate alive, dead, and CH nodes
aliveIdx = find([nodes.energy] > 0 & ~ismember(1:N, CH_idx));
deadIdx  = find([nodes.energy] <= 0);
CH_alive = CH_idx([nodes(CH_idx).energy] > 0);

% Plot each category separately (important for correct legend colors)
p1 = plot([nodes(aliveIdx).x], [nodes(aliveIdx).y], 'bo', 'MarkerFaceColor','b', 'DisplayName','Alive Node');
hold on;
p2 = plot([nodes(deadIdx).x], [nodes(deadIdx).y], 'kx', 'LineWidth',1.5, 'DisplayName','Dead Node');
p3 = plot([nodes(CH_alive).x], [nodes(CH_alive).y], 'rs', 'MarkerSize',10, 'MarkerFaceColor','r', 'DisplayName','Cluster Head');
p4 = plot(sink(1), sink(2), 'p', 'MarkerSize',14, 'MarkerFaceColor','g', 'MarkerEdgeColor','k', 'DisplayName','Sink');

title(sprintf('Round %d | CHs: %d', roundNo, numel(CH_alive)));
xlabel('X (m)'); ylabel('Y (m)');
xlim([-10 max([nodes.x])*1.2+10]);
ylim([-10 max([nodes.y, sink(2)])*1.2+10]);
grid on;

legend([p1 p2 p3 p4],'Location','bestoutside');
<<<<<<< HEAD
=======
=======
function update_plot(nodes, sink, roundNo)
clf; hold on;

aliveIdx = find([nodes.energy] > 0);
deadIdx  = find([nodes.energy] <= 0);

% Alive nodes
if ~isempty(aliveIdx)
    plot([nodes(aliveIdx).x], [nodes(aliveIdx).y], 'bo', 'MarkerFaceColor','b');
end

% Dead nodes
if ~isempty(deadIdx)
    plot([nodes(deadIdx).x], [nodes(deadIdx).y], 'kx', 'LineWidth',1.5);
end

% Sink node
plot(sink(1), sink(2), 'p', 'MarkerSize',12, ...
    'MarkerFaceColor','g', 'MarkerEdgeColor','k');

title(sprintf('Cross-Layer Routing | Round %d', roundNo));
xlabel('X (m)'); ylabel('Y (m)');
xlim([-10 220]); ylim([-10 270]);
legend({'Alive Nodes','Dead Nodes','Sink Node'}, 'Location','bestoutside');
grid on;
>>>>>>> cbb566c (added CrossLayerRouting code)
>>>>>>> 557a42c (added CrossLayerRouting code)
drawnow;
end
