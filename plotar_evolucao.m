function plotar_evolucao(res)
%PLOTAR_EVOLUCAO  Fitness e area coberta por geracao.
t = 0:numel(res.hist_melhor_fit)-1;
figure('Name', 'Evolucao');
subplot(1,2,1);
plot(t, res.hist_melhor_fit, 'b-', t, res.hist_media_fit, 'r--', 'LineWidth', 1.5);
legend('Melhor', 'Media', 'Location', 'southeast'); grid on;
xlabel('Geracao'); ylabel('Fitness'); title('Evolucao do fitness');
subplot(1,2,2);
plot(t, res.hist_area, 'g-', 'LineWidth', 1.5); hold on;
plot(t, res.params.lado^2 * ones(size(t)), 'k:');
grid on; xlabel('Geracao'); ylabel('Area coberta (km^2)');
title('Area coberta do melhor individuo');
end
