function E = energy_tx(L_bits, E_elec, E_amp, d)
% simple radio model: E = E_elec*L + E_amp*L*d^2
E = E_elec * L_bits + E_amp * L_bits * (d^2);
end