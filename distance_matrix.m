function D = distance_matrix(x,y)
N = numel(x);
D = zeros(N);
for i=1:N
    for j=1:N
        D(i,j) = sqrt( (x(i)-x(j))^2 + (y(i)-y(j))^2 );
    end
end
end
