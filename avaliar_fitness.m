function [fit, area, n_ativas] = avaliar_fitness(X, Y, A, p, g)
%AVALIAR_FITNESS  Fitness de cada individuo (linhas de X, Y, A: P x N).
%   fitness = area_coberta/area_regiao - lambda * n_ativas/n_max
P = size(X, 1);
fit = zeros(P, 1); area = zeros(P, 1); n_ativas = sum(A, 2);
for i = 1:P
    area(i) = calcular_cobertura(X(i,:), Y(i,:), A(i,:), p, g);
    fit(i)  = area(i) / p.area_regiao_efetiva - p.lambda * n_ativas(i) / p.n_max;
end
end
