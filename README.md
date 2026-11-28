# Algoritmo Genético para Posicionamento de Antenas (MATLAB)

Otimiza até 5 antenas (raio 10 km) numa região quadrada de 200 km² (lado √200 ≈ 14,14 km, 1º quadrante),
maximizando a área coberta e minimizando o número de antenas.

## Como executar
```matlab
executar_experimentos     % >=10 execucoes, estatisticas, melhor solucao, graficos e CSV em resultados/
analise_parametros        % varre pop, p_cruz, p_mut, sigma_mut, n_elite, lambda (resultados/varredura.csv)
res = ga_antenas();       % uma execucao com parametros padrao
plotar_solucao(res); plotar_evolucao(res);
```
Parâmetros em `parametros_padrao.m` (população, gerações, taxas de cruzamento/mutação, elitismo, torneio, λ, etc.).
Testado em GNU Octave; usa apenas funções básicas compatíveis com MATLAB (sem toolboxes).

## Arquivos
| Arquivo | Função |
|---|---|
| `parametros_padrao.m` | todos os parâmetros configuráveis |
| `ga_antenas.m` | AG (inicialização, torneio, cruzamento, mutação, elitismo) |
| `criar_grade.m`, `calcular_cobertura.m` | área da união dos círculos ∩ região, sem dupla contagem |
| `avaliar_fitness.m` | fitness |
| `plotar_solucao.m`, `plotar_evolucao.m` | gráficos |
| `executar_experimentos.m`, `analise_parametros.m` | experimentos e análise |

## Decisões de modelagem
- **Indivíduo**: 5 slots `(x, y, ativa)`. `x,y ∈ [0, L]` garante antenas dentro da região; a flag `ativa` permite usar de 1 a 5 antenas (é o que torna possível *minimizar* a quantidade).
- **Área coberta**: grade de células (passo 0,1 km por padrão); uma célula conta uma vez se algum círculo a cobre. Só existe grade dentro da região, então a parte do círculo que sai dela é descontada, e sobreposições não são contadas duas vezes. É uma aproximação (erro ~ perímetro·passo); reduzir `passo_grade` aumenta a precisão e o custo.
- **Fitness** (maximizar): `cobertura/area_regiao − λ · n_ativas/n_max`, com λ = 0,10. Cada antena custa 2% da região: só compensa ligar uma antena se ela adicionar mais de 2% de área nova. λ→0 ignora o custo (usa as 5 antenas); λ grande demais sacrifica cobertura. Ambos os termos ficam na escala [0,1], então λ é diretamente interpretável.
- **Seleção**: torneio (k=3). **Cruzamento**: aritmético por slot (combinação convexa, mantém os filhos na região) + troca uniforme da flag. **Mutação**: gaussiana truncada nas bordas (σ = 10% do lado) e flip da flag, por gene. **Elitismo**: 2 melhores passam intactos.
- Indivíduos sem nenhuma antena ativa são corrigidos (cobertura zero não interessa).

## Observação importante sobre o cenário
Um quadrado de 200 km² tem meia-diagonal = 10 km = raio da antena. Logo **1 antena no centro (7,07; 7,07) cobre 100%** da região
(fitness ótimo = 1 − λ/5 = 0,98). O problema com os valores do enunciado tem solução ótima trivial e conhecida; usamos isso como
**validação do AG** (todas as execuções devem convergir para ela). Como o cenário literal não diferencia parâmetros, a análise
também foi repetida com `p.lado = 40` (1600 km², 5 antenas cobrem no máximo ~1570 km² sem sobreposição), onde o AG precisa
realmente decidir entre cobertura e número de antenas.

## Resultados (10 execuções, sementes 1–10, parâmetros padrão, cenário literal)
Todas as 10 execuções convergiram para **1 antena, 200 km² (100%), fitness 0,9800** (ótimo teórico), em 6–12 gerações
(média 9,5). Melhor solução: antena A1 ≈ (7,03; 7,09) km (centro = 7,07; 7,07). Tabela completa em `resultados/execucoes.csv`;
gráficos em `resultados/*.png`. Como todas atingem o mesmo valor, o desvio-padrão do fitness é 0 — a diferença entre execuções
aparece só na velocidade de convergência.

## Efeito dos parâmetros (10 execuções por valor; `resultados/varredura.csv`)
Cenário literal (a métrica útil é a geração de convergência, pois o fitness final satura):

| Parâmetro | Valores → geração de convergência (média) |
|---|---|
| população | 10 → 40,7 (e 1 execução com 2 antenas, fit 0,976) · 30 → 16,6 · 100 → 9,5 · 300 → 6,2 |
| p_cruz | 0 → 24,7 · 0,4 → 14,4 · 0,8 → 9,5 · 1,0 → 7,4 |
| p_mut | 0 → 8,6 · 0,02 → 9,7 · 0,1 → 9,5 · 0,3 → 24,0 |
| sigma_mut | 0,02 → 7,7 · 0,1 → 9,5 · 0,3 → 9,3 |
| n_elite | 0 → 10,1 · 2 → 9,5 · 10 → 7,5 |
| λ | 0 → fitness 1,0 mas ~4 antenas (sem custo, nada pressiona a reduzir) · 0,05 → 0,99 · 0,10 → 0,98 · 0,30 → 0,94 (todos com 1 antena) |

Leituras (cuidado: são inferências de um problema fácil, não conclusões gerais):
- População pequena (10) é o único caso que falha em achar o ótimo; população maior converge mais rápido, com retorno decrescente (e custo ∝ população).
- Cruzamento acelera a convergência (recombina bons slots), mas mesmo sem ele a mutação resolve este problema.
- Mutação muito alta (0,3) atrapalha: destrói bons indivíduos e a convergência fica ~2,5× mais lenta. Mutação 0 funcionou aqui só porque o ótimo é fácil de alcançar por recombinação/inicialização — não é seguro em geral.
- λ define *qual* problema se resolve: λ=0 premia qualquer solução de 100%, inclusive com várias antenas.

Cenário extra (`analise_parametros_lado40.m`, 1600 km², onde as 5 antenas são todas necessárias; resultados parciais, varredura ainda em execução quando este README foi escrito):
pop 10 → fit 0,7458 · 30 → 0,7580 · 100 → 0,7587 · 300 → 0,7586; p_cruz 0 → 0,7578 · 1,0 → 0,7585; **p_mut 0 → 0,7095 (dp 0,028, ~81% de cobertura)** vs. 0,02 → 0,7588.
Aqui a mutação é essencial (sem ela o AG fica preso à população inicial) e população ≥ 30 basta; o resto praticamente empata (diferenças ~0,001, comparáveis ao desvio).
Cobertura típica ≈ 85,9% com 5 antenas (limite teórico sem sobreposição ≈ 98%, portanto o AG não é garantido global ótimo nesse cenário).

## Limitações
- Área por grade é aproximada (resolução 0,1 km → erro da ordem de 0,1%); o corner case do cenário literal (cantos exatamente a 10 km) é tratado pelo centro de célula.
- Resultados do relatório obtidos em GNU Octave; em MATLAB os números diferem nas sementes (gerador de números aleatórios distinto), mas o comportamento qualitativo deve ser o mesmo.
