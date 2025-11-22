function plot_snapshot(nodes, cfg, roundNo, CHlist)
clf; hold on;
N = numel(nodes);

% Separate alive and dead node coordinates
aliveX = [nodes([nodes.alive]).x];
aliveY = [nodes([nodes.alive]).y];
deadX = [nodes(~[nodes.alive]).x];
deadY = [nodes(~[nodes.alive]).y];

% Plot alive and dead nodes only once (so legend works)
if ~isempty(aliveX)
    h1 = plot(aliveX, aliveY, 'bo', 'MarkerFaceColor', 'b', 'MarkerSize', 6);
else
    h1 = plot(nan, nan, 'bo', 'MarkerFaceColor', 'b'); % placeholder
end

if ~isempty(deadX)
    h2 = plot(deadX, deadY, 'kx', 'MarkerSize', 8, 'LineWidth', 1.2);
else
    h2 = plot(nan, nan, 'kx'); % placeholder
end

% Plot sink node
h3 = plot(cfg.sink(1), cfg.sink(2), 'p', 'MarkerFaceColor', 'g', 'MarkerSize', 14);

% Labels, title, and legend
title(sprintf('Depth-Based Routing (Round %d)  |  Alive Nodes: %d', roundNo, sum([nodes.alive])));
xlabel('X (m)'); ylabel('Y (m)');
xlim([-10 cfg.areaX+20]); ylim([-10 cfg.areaY+120]);
grid on;

% Ensure legend always appears
legend([h1 h2 h3], {'Alive Nodes', 'Dead Nodes', 'Sink Node'}, ...
    'Location', 'southoutside', 'Orientation', 'horizontal');

drawnow;
end
