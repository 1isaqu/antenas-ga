function p = parametros_padrao()
%PARAMETROS_PADRAO  Parametros padrao do AG de posicionamento de antenas.
%   Todos os campos podem ser sobrescritos: p = parametros_padrao(); p.pop = 200;

% --- Problema ---------------------------------------------------------
p.area_regiao   = 200;                % km^2 (enunciado)
p.lado          = sqrt(p.area_regiao);% km (regiao quadrada, 1o quadrante)
p.raio          = 10;                 % km (diametro 20 km)
p.n_max         = 5;                  % maximo de antenas
p.passo_grade   = 0.1;                % km, resolucao da grade p/ calcular area

% --- Funcao fitness ----------------------------------------------------
% fitness = cobertura_frac - lambda * (n_ativas / n_max)
% Cada antena "custa" lambda/n_max (em fracao da area): so compensa ligar
% uma antena se ela cobrir mais que isso de area NOVA. Com lambda = 0.10 e
% n_max = 5, o limiar e 2% da regiao por antena.
p.lambda        = 0.10;

% --- Algoritmo genetico ------------------------------------------------
p.pop           = 100;     % tamanho da populacao
p.geracoes      = 150;     % numero de geracoes
p.p_cruz        = 0.80;    % taxa de cruzamento
p.p_mut         = 0.10;    % taxa de mutacao (por gene/antena)
p.sigma_mut     = 0.10;    % desvio da mutacao gaussiana (fracao do lado)
p.p_ativa_ini   = 0.70;    % prob. de antena ativa na populacao inicial
p.n_elite       = 2;       % individuos preservados por geracao (elitismo)
p.k_torneio     = 3;       % tamanho do torneio

% --- Execucao ----------------------------------------------------------
p.semente       = [];      % [] = aleatoria; inteiro = reprodutivel
p.verbose       = false;
end
