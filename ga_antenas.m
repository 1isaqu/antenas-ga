function res = ga_antenas(p)
%GA_ANTENAS  Algoritmo genetico para posicionar antenas.
%   res = ga_antenas(p)   (p vem de parametros_padrao)
%
% Individuo: N "slots" de antena, cada um com (x, y, ativa).
%   x,y in [0, lado]  -> antena sempre dentro da regiao
%   ativa in {0,1}    -> permite usar de 0 a N antenas (minimiza quantidade)
% Representado por tres matrizes P x N: X, Y, A.
if nargin < 1, p = parametros_padrao(); end
if ~isempty(p.semente), rand('twister', p.semente); randn('state', p.semente); end %#ok<RAND>
p.area_regiao_efetiva = p.lado^2;   % area usada na normalizacao
g = criar_grade(p);
P = p.pop; N = p.n_max; L = p.lado;

% --- populacao inicial --------------------------------------------------
X = L * rand(P, N);  Y = L * rand(P, N);  A = rand(P, N) < p.p_ativa_ini;
A = garantir_uma_ativa(A);
[fit, area, nat] = avaliar_fitness(X, Y, A, p, g);

hist_best = zeros(p.geracoes + 1, 1); hist_mean = hist_best; hist_area = hist_best;
hist_nat  = hist_best;
[hist_best(1), hist_mean(1), hist_area(1), hist_nat(1)] = registrar(fit, area, nat);

for t = 1:p.geracoes
    % --- elitismo: guarda os melhores -----------------------------------
    [~, ord] = sort(fit, 'descend');
    el = ord(1:p.n_elite);
    Xn = X(el,:); Yn = Y(el,:); An = A(el,:);
    fit_n = fit(el); area_n = area(el); nat_n = nat(el);

    % --- gera filhos ate completar a populacao --------------------------
    nf = P - p.n_elite;
    Xf = zeros(nf+1, N); Yf = Xf; Af = false(nf+1, N);
    k = 0;
    while k < nf
        i1 = torneio(fit, p.k_torneio); i2 = torneio(fit, p.k_torneio);
        [cx1, cy1, ca1, cx2, cy2, ca2] = cruzar(X(i1,:), Y(i1,:), A(i1,:), ...
                                                X(i2,:), Y(i2,:), A(i2,:), p);
        [cx1, cy1, ca1] = mutar(cx1, cy1, ca1, p);
        [cx2, cy2, ca2] = mutar(cx2, cy2, ca2, p);
        Xf(k+1,:) = cx1; Yf(k+1,:) = cy1; Af(k+1,:) = ca1;
        Xf(k+2,:) = cx2; Yf(k+2,:) = cy2; Af(k+2,:) = ca2;
        k = k + 2;
    end
    Xf = Xf(1:nf,:); Yf = Yf(1:nf,:); Af = garantir_uma_ativa(Af(1:nf,:));
    [fit_f, area_f, nat_f] = avaliar_fitness(Xf, Yf, Af, p, g);

    X = [Xn; Xf]; Y = [Yn; Yf]; A = [An; Af];
    fit = [fit_n; fit_f]; area = [area_n; area_f]; nat = [nat_n; nat_f];
    [hist_best(t+1), hist_mean(t+1), hist_area(t+1), hist_nat(t+1)] = registrar(fit, area, nat);
    if p.verbose && mod(t,10)==0
        fprintf('ger %3d  melhor fit %.4f  area %.2f km2  antenas %d\n', ...
                t, hist_best(t+1), hist_area(t+1), hist_nat(t+1));
    end
end

[~, ib] = max(fit);
res.melhor.x = X(ib, A(ib,:)); res.melhor.y = Y(ib, A(ib,:));
res.melhor.fitness = fit(ib); res.melhor.area = area(ib);
res.melhor.n_antenas = nat(ib);
res.melhor.percentual = 100 * area(ib) / p.lado^2;
res.hist_melhor_fit = hist_best; res.hist_media_fit = hist_mean;
res.hist_area = hist_area; res.hist_n_antenas = hist_nat;
res.params = p; res.grade = g;
% geracao em que o melhor fitness final foi atingido (convergencia)
res.ger_convergencia = find(hist_best >= hist_best(end) - 1e-12, 1) - 1;
end

% ======================= funcoes auxiliares =============================
function [b, m, a, n] = registrar(fit, area, nat)
[b, i] = max(fit); m = mean(fit); a = area(i); n = nat(i);
end

function A = garantir_uma_ativa(A)
% Nenhuma antena ativa = cobertura 0; forca ao menos uma ativa.
vazias = find(~any(A, 2));
for i = vazias(:)'
    A(i, randi(size(A,2))) = true;
end
end

function idx = torneio(fit, k)
% Seleciona por torneio: sorteia k individuos e devolve o de maior fitness.
c = randi(numel(fit), k, 1);
[~, j] = max(fit(c)); idx = c(j);
end

function [x1, y1, a1, x2, y2, a2] = cruzar(xa, ya, aa, xb, yb, ab, p)
% Cruzamento aritmetico (blend) nas posicoes, por slot, + troca uniforme
% da flag de ativacao. A combinacao convexa mantem os filhos na regiao.
x1 = xa; y1 = ya; a1 = aa; x2 = xb; y2 = yb; a2 = ab;
if rand < p.p_cruz
    N = numel(xa); beta = rand(1, N);
    x1 = beta.*xa + (1-beta).*xb;  x2 = (1-beta).*xa + beta.*xb;
    y1 = beta.*ya + (1-beta).*yb;  y2 = (1-beta).*ya + beta.*yb;
    troca = rand(1, N) < 0.5;
    a1 = aa; a1(troca) = ab(troca);
    a2 = ab; a2(troca) = aa(troca);
end
end

function [x, y, a] = mutar(x, y, a, p)
% Mutacao gaussiana nas coordenadas (truncada na borda da regiao) e flip
% da flag de ativacao, cada gene com probabilidade p_mut.
N = numel(x); L = p.lado;
m = rand(1, N) < p.p_mut;
x(m) = min(max(x(m) + p.sigma_mut * L * randn(1, nnz(m)), 0), L);
m = rand(1, N) < p.p_mut;
y(m) = min(max(y(m) + p.sigma_mut * L * randn(1, nnz(m)), 0), L);
m = rand(1, N) < p.p_mut;
a(m) = ~a(m);
end
