%ANALISE_PARAMETROS  Varre um parametro por vez e mede o efeito no resultado.
%   Para cada valor, roda n_exec execucoes e reporta media/desvio do fitness
%   final, da cobertura e da geracao de convergencia.
clear; clc; close all;
n_exec = 10;
base = parametros_padrao();
% base.lado = 40;     % (extra) regiao maior => parametros passam a diferenciar
varredura = {
    'pop',        [10 30 100 300];
    'p_cruz',     [0.0 0.4 0.8 1.0];
    'p_mut',      [0.0 0.02 0.1 0.3];
    'sigma_mut',  [0.02 0.1 0.3];
    'n_elite',    [0 2 10];
    'lambda',     [0 0.05 0.10 0.30];
};
pasta = 'resultados'; if ~exist(pasta, 'dir'), mkdir(pasta); end
fid = fopen(fullfile(pasta, 'varredura.csv'), 'w');
fprintf(fid, 'parametro,valor,fit_medio,fit_desvio,cob_media_pct,antenas_media,ger_conv_media\n');
fprintf('%-10s %8s %9s %9s %9s %8s %9s\n', 'param', 'valor', 'fit_med', 'fit_dp', 'cob%', 'antenas', 'ger_conv');
for s = 1:size(varredura, 1)
    nome = varredura{s,1};
    for v = varredura{s,2}
        p = base; p.(nome) = v; r = zeros(n_exec, 4);
        for i = 1:n_exec
            p.semente = 1000 + i; res = ga_antenas(p); b = res.melhor;
            r(i,:) = [b.fitness, b.percentual, b.n_antenas, res.ger_convergencia];
        end
        m = mean(r,1); sd = std(r(:,1));
        fprintf('%-10s %8.3g %9.4f %9.4f %9.2f %8.2f %9.1f\n', nome, v, m(1), sd, m(2), m(3), m(4));
        fprintf(fid, '%s,%g,%.5f,%.5f,%.3f,%.3f,%.2f\n', nome, v, m(1), sd, m(2), m(3), m(4));
    end
end
fclose(fid);
