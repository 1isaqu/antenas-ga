function g = criar_grade(p)
%CRIAR_GRADE  Grade de centros de celulas que discretiza a regiao [0,L]^2.
%   A area coberta e estimada como (celulas cobertas) * (area da celula),
%   descontando sobreposicoes automaticamente (uma celula conta uma vez).
n = max(1, round(p.lado / p.passo_grade));
h = p.lado / n;
c = ((1:n) - 0.5) * h;
[g.X, g.Y] = meshgrid(c, c);
g.n = n; g.h = h; g.area_celula = h^2;
end
