# Indicadores e interpretação

[Voltar ao README](../README.md)

## Indicadores confirmados

Considere N palavras do texto normalizado, C palavras confirmadas sem divergência, D divergências confirmadas e T duração total da gravação em segundos. Pendências = N − C − D. A avaliação só entra nos painéis de desempenho quando não há pendências de palavras nem ocorrências adicionais não resolvidas.

| Indicador | Cálculo / significado |
|---|---|
| Precisão | 100 × C/N (%) |
| Palavras corretas por minuto (PCPM) | 60 × C/T; inclui silêncios iniciais e finais |
| Divergências por 100 palavras | 100 × D/N |
| Cobertura da turma | 100 × alunos ativos com avaliação / alunos ativos |
| Progresso de revisão | itens resolvidos / (N + ocorrências adicionais) |
| Precisão média da turma | média das precisões da última avaliação concluída por aluno no grupo |
| Prevalência de categoria | alunos com ao menos uma ocorrência confirmada / alunos com revisão concluída na base |
| Proporção por posição | alunos com divergência naquela posição / alunos com última avaliação compatível |

Exemplo fictício: texto de 20 palavras, 18 corretas, 2 divergências, 30 segundos de gravação e nenhuma pendência adicional. Precisão = 90%; PCPM = 36; divergências por 100 palavras = 10. Se uma palavra ainda estiver pendente, não apresente precisão final. Inserções confirmadas não são subtraídas de C na fórmula de precisão atual; não confunda precisão com WER.

## Métricas técnicas versus pedagógicas

ASR produz hipóteses e probabilidades não calibradas para confiança fonética. A concordância entre modelos não confirma a leitura. WER, quando usado na análise técnica, é (substituições + omissões + inserções)/N e pode ultrapassar 100%. Não é a precisão confirmada pelo professor. Métricas acústicas como pitch, jitter, shimmer, HNR, formantes e MFCC são exploratórias e não devem gerar rótulos clínicos ou notas.

## Comparações

- Somente avaliações concluídas, agrupadas pelo protocolo definido pelo professor.
- Gravações duplicadas do mesmo aluno são deduplicadas por SHA-256 nas agregações confirmadas, mantendo a mais recente dentro da seleção.
- Evolução coletiva usa os mesmos alunos com duas ou mais avaliações distintas; não compara turmas com composição diferente.
- Diferença de precisão é expressa em pontos percentuais: 80% para 90% = +10 p.p.
- A tabela de vocabulário usa ocorrências confirmadas da leitura observada e oportunidades da palavra no texto.
- O perfil individual contém dimensões sobrepostas (corretas, sem omissão, sem outras divergências), não uma nota composta.

## Pausas e comportamento

O motor registra pausas entre palavras consecutivas com localização MFA válida quando a lacuna é de pelo menos 150 ms. A compatibilidade com pontuação é uma regra exploratória baseada no texto original. Cobertura parcial deve ser indicada. Pausas podem refletir pontuação, respiração, planejamento ou condições da gravação; não são erros por si mesmas. Repetições adjacentes em ASR são candidatos técnicos. Hesitações e autocorreções não são avaliadas de modo confiável, e compreensão não é medida.

## Categorias e sugestões

As observações confirmadas de palavras de referência são agrupadas em omissão, possível redução de encontro consonantal (ex.: prato/pato) e outras divergências. A redução é uma hipótese baseada em regra textual, não diagnóstico fonológico. Recorrência exige pelo menos duas gravações distintas para a categoria. Sugestões incluem leitura acompanhada, comparação guiada de palavras e retomada de trechos. Não há LLM gerando essas sugestões.

Não use faixas universais de fluência, ranking ou diagnóstico automático. Zero ocorrências significa zero registrado na base, não ausência garantida de dificuldade. Sem dados deve ser representado como indisponível. Avalie a representatividade, contexto e variações linguísticas.
