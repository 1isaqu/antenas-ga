%EXECUTAR_EXPERIMENTOS  Roda o AG n_exec vezes, analisa e salva resultados.
%   Edite 'p' (e n_exec) abaixo e execute o script.
clear; clc; close all;
n_exec = 10;                      % >= 10 (enunciado)
p = parametros_padrao();
% p.lado = 40;                    % (extra) regiao maior: 1600 km^2
pasta = 'resultados'; if ~exist(pasta, 'dir'), mkdir(pasta); end

R = cell(n_exec, 1);
tab = zeros(n_exec, 6);           % semente, antenas, area, %, fitness, conv.
for i = 1:n_exec
    p.semente = i;
    R{i} = ga_antenas(p); b = R{i}.melhor;
    tab(i,:) = [i, b.n_antenas, b.area, b.percentual, b.fitness, R{i}.ger_convergencia];
    fprintf('exec %2d: %d antena(s)  %.2f km2 (%.2f%%)  fit %.4f  conv. ger %d\n', tab(i,2:end));
end

% --- estatisticas --------------------------------------------------------
nomes = {'antenas', 'area_km2', 'cobertura_pct', 'fitness', 'ger_conv'};
fprintf('\n%-14s %9s %9s %9s %9s %9s\n', '', 'media', 'desvio', 'min', 'mediana', 'max');
for j = 1:5
    v = tab(:, j+1);
    fprintf('%-14s %9.3f %9.3f %9.3f %9.3f %9.3f\n', nomes{j}, mean(v), std(v), min(v), median(v), max(v));
end

% --- melhor solucao -------------------------------------------------------
[~, ib] = max(tab(:,5)); best = R{ib}; b = best.melhor;
fprintf('\n=== MELHOR SOLUCAO (execucao %d, semente %d) ===\n', ib, ib);
for k = 1:numel(b.x), fprintf('  Antena %d: (%.3f, %.3f) km\n', k, b.x(k), b.y(k)); end
fprintf('  Antenas: %d | Area: %.3f km2 | Cobertura: %.2f%% | Fitness: %.5f\n', ...
        b.n_antenas, b.area, b.percentual, b.fitness);

% --- graficos e arquivos -------------------------------------------------
plotar_solucao(best, 'Melhor solucao'); saveas(gcf, fullfile(pasta, 'melhor_solucao.png'));
plotar_evolucao(best);                  saveas(gcf, fullfile(pasta, 'evolucao_melhor.png'));
figure; hold on;
for i = 1:n_exec, plot(0:p.geracoes, R{i}.hist_melhor_fit); end
grid on; xlabel('Geracao'); ylabel('Melhor fitness'); title('Todas as execucoes');
saveas(gcf, fullfile(pasta, 'evolucao_todas.png'));
fid = fopen(fullfile(pasta, 'execucoes.csv'), 'w');
fprintf(fid, 'semente,antenas,area_km2,cobertura_pct,fitness,ger_conv\n');
fprintf(fid, '%d,%d,%.4f,%.4f,%.6f,%d\n', tab');
fclose(fid);
save(fullfile(pasta, 'resultados.mat'), 'R', 'tab', 'p');
