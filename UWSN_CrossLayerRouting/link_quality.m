function LQ = link_quality(D)
% Link quality inversely related to distance (simply modeled)
LQ = 1 ./ (1 + D);
LQ(eye(size(LQ))==1) = 0; % no self-links
end
