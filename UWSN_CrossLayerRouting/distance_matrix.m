<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> 557a42c (added CrossLayerRouting code)
function D = distance_matrix(x,y)
N = numel(x);
D = zeros(N);
for i=1:N
    for j=1:N
        D(i,j) = sqrt( (x(i)-x(j))^2 + (y(i)-y(j))^2 );
<<<<<<< HEAD
=======
=======
function D = distance_matrix(X, Y)
n = length(X);
D = zeros(n);
for i = 1:n
    for j = 1:n
        D(i,j) = sqrt((X(i)-X(j))^2 + (Y(i)-Y(j))^2);
>>>>>>> cbb566c (added CrossLayerRouting code)
>>>>>>> 557a42c (added CrossLayerRouting code)
    end
end
end
