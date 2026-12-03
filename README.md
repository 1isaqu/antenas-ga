# Algoritmo Genético para Posicionamento de Antenas (MATLAB)

Otimiza até 5 antenas (raio 10 km) numa região quadrada de 200 km² (lado √200 ≈ 14,14 km, 1º quadrante),
maximizando a área coberta e minimizando o número de antenas.

## Como executar
```matlab
executar_experimentos     % >=10 execucoes, estatisticas, melhor solucao, graficos e CSV em resultados/
analise_parametros        % varre pop, p_cruz, p_mut, sigma_mut, n_elite, lambda (resultados/varredura.csv)
analise_parametros_lado40 % mesma varredura na regiao 40x40 km (resultados/varredura_lado40.csv)
res = ga_antenas();       % uma execucao com parametros padrao
plotar_solucao(res); plotar_evolucao(res);
```
Parâmetros em `parametros_padrao.m` (população, gerações, taxas de cruzamento/mutação, elitismo, torneio, λ, etc.).
Resultados abaixo obtidos em MATLAB R2026b (também roda em GNU Octave); usa apenas funções básicas, sem toolboxes.

## Arquivos
| Arquivo | Função |
|---|---|
| `parametros_padrao.m` | todos os parâmetros configuráveis |
| `ga_antenas.m` | AG (inicialização, torneio, cruzamento, mutação, elitismo) |
| `criar_grade.m`, `calcular_cobertura.m` | área da união dos círculos ∩ região, sem dupla contagem |
| `avaliar_fitness.m` | fitness |
| `plotar_solucao.m`, `plotar_evolucao.m` | gráficos |
| `executar_experimentos.m`, `analise_parametros.m`, `analise_parametros_lado40.m` | experimentos e análise |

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
Todas as 10 execuções convergiram para **1 antena, 200 km² (100%), fitness 0,9800** (ótimo teórico), em 5–14 gerações
(média 9,6, dp 2,7). Melhor solução: antena A1 ≈ (7,14; 7,05) km (centro = 7,07; 7,07). Tabela completa em `resultados/execucoes.csv`;
gráficos em `resultados/*.png`. Como todas atingem o mesmo valor, o desvio-padrão do fitness é 0 — a diferença entre execuções
aparece só na velocidade de convergência.

## Efeito dos parâmetros (10 execuções por valor; `resultados/varredura.csv`)
Cenário literal (a métrica útil é a geração de convergência, pois o fitness final satura):

| Parâmetro | Valores → geração de convergência (média) |
|---|---|
| população | 10 → 50,9 · 30 → 18,9 · 100 → 8,6 · 300 → 6,0 |
| p_cruz | 0 → 22,0 · 0,4 → 12,5 · 0,8 → 8,6 · 1,0 → 8,7 |
| p_mut | 0 → 6,7 · 0,02 → 7,0 · 0,1 → 8,6 · 0,3 → 22,4 |
| sigma_mut | 0,02 → 7,4 · 0,1 → 8,6 · 0,3 → 9,7 |
| n_elite | 0 → 10,4 · 2 → 8,6 · 10 → 8,0 |
| λ | 0 → fitness 1,0 mas 4,4 antenas em média (sem custo, nada pressiona a reduzir) · 0,05 → 0,99 · 0,10 → 0,98 · 0,30 → 0,94 (todos com 1 antena) |

Todas as combinações (exceto λ = 0) chegaram ao ótimo de 1 antena e 100% de cobertura em todas as 10 execuções.

Leituras (cuidado: são inferências de um problema fácil, não conclusões gerais):
- População pequena (10) ainda acha o ótimo, mas leva ~6× mais gerações (50,9 vs. 8,6) e fica perto do limite de 150. No Octave, com outras sementes, uma execução com pop = 10 parou em 2 antenas: com população pequena o sucesso depende da sorte. População maior converge mais rápido, com retorno decrescente (e custo ∝ população).
- Cruzamento acelera a convergência (recombina bons slots), mas mesmo sem ele a mutação resolve este problema.
- Mutação muito alta (0,3) atrapalha: destrói bons indivíduos e a convergência fica ~2,6× mais lenta. Mutação 0 funcionou aqui só porque o ótimo é fácil de alcançar por recombinação/inicialização — não é seguro em geral.
- λ define *qual* problema se resolve: λ=0 premia qualquer solução de 100%, inclusive com várias antenas.

### Cenário extra: região 40×40 km (`analise_parametros_lado40.m`, `resultados/varredura_lado40.csv`)
1600 km², grade 0,25 km, 10 execuções por valor (sementes 1001–1010), demais parâmetros no padrão (★):

| Parâmetro | Valor | Fitness (média ± dp) | Cobertura | Antenas | Ger. conv. |
|---|---|---|---|---|---|
| população | 10 | 0,7534 ± 0,0050 | 85,34% | 5,0 | 145,4 |
| | 30 | 0,7581 ± 0,0011 | 85,81% | 5,0 | 134,7 |
| | 100 ★ | 0,7584 ± 0,0007 | 85,84% | 5,0 | 124,3 |
| | 300 | 0,7585 ± 0,0004 | 85,85% | 5,0 | 122,3 |
| p_cruz | 0 | 0,7580 ± 0,0009 | 85,80% | 5,0 | 140,2 |
| | 0,4 | 0,7583 ± 0,0006 | 85,83% | 5,0 | 137,4 |
| | 0,8 ★ | 0,7584 ± 0,0007 | 85,84% | 5,0 | 124,3 |
| | 1,0 | 0,7584 ± 0,0006 | 85,84% | 5,0 | 120,3 |
| p_mut | 0 | **0,7054 ± 0,0285** | 80,54% | 5,0 | 38,2 |
| | 0,02 | 0,7590 ± 0,0009 | 85,90% | 5,0 | 140,8 |
| | 0,1 ★ | 0,7584 ± 0,0007 | 85,84% | 5,0 | 124,3 |
| | 0,3 | 0,7423 ± 0,0084 | 84,23% | 5,0 | 109,5 |
| sigma_mut | 0,02 | 0,7591 ± 0,0005 | 85,91% | 5,0 | 136,4 |
| | 0,1 ★ | 0,7584 ± 0,0007 | 85,84% | 5,0 | 124,3 |
| | 0,3 | 0,7574 ± 0,0007 | 85,74% | 5,0 | 119,0 |
| n_elite | 0 | 0,7534 ± 0,0025 | 85,34% | 5,0 | 91,5 |
| | 2 ★ | 0,7584 ± 0,0007 | 85,84% | 5,0 | 124,3 |
| | 10 | 0,7588 ± 0,0009 | 85,88% | 5,0 | 133,2 |
| λ | 0 | 0,8584 ± 0,0005 | 85,84% | 5,0 | 132,1 |
| | 0,05 | 0,8084 ± 0,0006 | 85,84% | 5,0 | 126,2 |
| | 0,10 ★ | 0,7584 ± 0,0007 | 85,84% | 5,0 | 124,3 |
| | 0,30 | 0,5570 ± 0,0042 | 85,10% | 4,9 | 120,2 |

Leituras:
- **Mutação é essencial**: com `p_mut = 0` o AG fica preso à população inicial (converge na geração ~38, cobertura 80,5%, desvio 40× maior). Mutação alta (0,3) também piora. O melhor resultado veio de mutação baixa e fina (`p_mut = 0,02`, `sigma_mut = 0,02`).
- População ≥ 30 basta; aumentar mais reduz principalmente o desvio (0,0050 → 0,0004). Cruzamento quase não altera o fitness final, só acelera a convergência.
- Sem elitismo (`n_elite = 0`) a melhor solução pode se perder (0,7534 vs. 0,7584).
- Com λ ≤ 0,10 as 5 antenas são sempre usadas (cada uma acrescenta bem mais que 2% de área nova); a mudança de fitness entre esses λ é só o termo de penalidade, a cobertura é a mesma. Só com λ = 0,30 o AG passa a desligar uma antena em parte das execuções (4,9 em média).
- Cobertura típica ≈ 85,9% com 5 antenas (limite teórico sem sobreposição ≈ 98%, inatingível num quadrado; o AG não é garantido ótimo global nesse cenário). As diferenças entre parâmetros (~0,001) são comparáveis ao desvio.

## Limitações
- Área por grade é aproximada (resolução 0,1 km → erro da ordem de 0,1%); o corner case do cenário literal (cantos exatamente a 10 km) é tratado pelo centro de célula.
- Resultados obtidos em MATLAB R2026b. Em GNU Octave os números por semente diferem (gerador de números aleatórios distinto), mas o comportamento qualitativo é o mesmo.

## Autores
Trabalho em grupo da disciplina (AED). Participaram:

| Integrante | GitHub | Participação |
|---|---|---|
| Isaque Carvalho | [@1isaqu](https://github.com/1isaqu) | Repositório, execução dos experimentos no MATLAB, análise dos resultados |
| Samuel Abrenhosa | [@samuelabrenhosa](https://github.com/samuelabrenhosa) | Vídeo de demonstração do código (5 min) apresentado ao professor |
| Matheus Kottwitz | [@matheuskottwitz2-byte](https://github.com/matheuskottwitz2-byte) | Vídeo de demonstração do código (5 min) apresentado ao professor |
