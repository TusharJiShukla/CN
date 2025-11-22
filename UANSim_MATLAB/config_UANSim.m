function cfg = config_UANSim()
% Simulation and physical parameters (tweak as needed)
cfg.N = 50;                % number of nodes
cfg.areaX = 200; cfg.areaY = 200;  % horizontal area (m)
cfg.maxDepth = 100;        % maximum depth (m) (depth 0 = surface)
cfg.sink = [100, 250, 0];  % sink position (x,y,depth=0 at surface)
cfg.initEnergy = 1;        % joules
cfg.packetSize = 4000;     % bits
cfg.E_elec = 50e-9;        % J/bit
cfg.E_amp = 100e-12;       % J/bit/m^2
cfg.rounds = 300;          % number of rounds
cfg.plot_step = 20;        % plot every n rounds
cfg.radioRange = 80;       % communication range (m)
cfg.dbr_depth_threshold = 0; % DBR: forward only if neighbor depth < my depth -  (we use strict less)
cfg.verbose = false;
end
