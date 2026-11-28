function plotar_solucao(res, titulo)
%PLOTAR_SOLUCAO  Regiao, antenas e areas de cobertura.
if nargin < 2, titulo = 'Melhor solucao'; end
p = res.params; g = res.grade; b = res.melhor; L = p.lado;
[~, mask] = calcular_cobertura(b.x, b.y, true(1, numel(b.x)), p, g);
figure('Name', titulo); hold on; axis equal;
c = (1:g.n) * g.h - g.h/2;
imagesc(c, c, double(mask)); set(gca, 'YDir', 'normal');
colormap([1 1 1; 0.7 0.85 1]);
rectangle('Position', [0 0 L L], 'EdgeColor', 'k', 'LineWidth', 2);
for k = 1:numel(b.x)
    rectangle('Position', [b.x(k)-p.raio b.y(k)-p.raio 2*p.raio 2*p.raio], ...
              'Curvature', [1 1], 'EdgeColor', 'b', 'LineStyle', '--');
    plot(b.x(k), b.y(k), 'r^', 'MarkerFaceColor', 'r');
    text(b.x(k), b.y(k), sprintf('  A%d', k));
end
m = 0.1 * L; m = max(m, p.raio) * 1.1;
xlim([-m L+m]); ylim([-m L+m]); grid on;
xlabel('x (km)'); ylabel('y (km)');
title(sprintf('%s: %d antena(s), %.2f km^2 (%.2f%%), fitness %.4f', ...
      titulo, b.n_antenas, b.area, b.percentual, b.fitness));
end
