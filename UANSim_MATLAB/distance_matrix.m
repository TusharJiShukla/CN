function D = distance_matrix(xs, ys, depths)
N = numel(xs);
D = zeros(N,N);
for i=1:N
    for j=1:N
        dxy = sqrt((xs(i)-xs(j))^2 + (ys(i)-ys(j))^2);
        dz = depths(i) - depths(j);
        D(i,j) = sqrt(dxy^2 + dz^2);
    end
end
end
