function [Etx, Erx] = energy_model(packetSize, E_elec, E_amp, d)
Etx = E_elec * packetSize + E_amp * packetSize * (d^2);
Erx = E_elec * packetSize;
end
