function [area, mascara] = calcular_cobertura(x, y, ativa, p, g)
%CALCULAR_COBERTURA  Area (km^2) da regiao coberta pela uniao dos circulos.
%   x, y, ativa: vetores 1xN (ativa logico). So conta a parte dentro da
%   regiao (a grade so existe dentro dela) e sem dupla contagem.
mascara = false(g.n);
r2 = p.raio^2;
for k = find(ativa(:))'
    mascara = mascara | ((g.X - x(k)).^2 + (g.Y - y(k)).^2 <= r2);
end
area = nnz(mascara) * g.area_celula;
end
