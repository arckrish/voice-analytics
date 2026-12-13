# Manual de funcionalidades

[Voltar ao README](../README.md)

## 1. Para quem é a ferramenta?

Professores e pedagogos que acompanham leitura oral. O sistema ajuda a organizar avaliações, localizar trechos para escuta e acompanhar evidências confirmadas. Não substitui a observação docente, não mede compreensão e não diagnostica dificuldades clínicas.

## 2. Primeiro acesso

Abra http://localhost:8501 no ambiente local ou a URL HTTPS fornecida pela instituição. Autorize o microfone se desejar gravar. A tela inicial (Meu painel) apresenta turmas, alunos ativos, avaliações e pendências, com atalhos para avaliar, revisar e acompanhar. No modo experimental não existe login individual: use apenas dados fictícios ou ambiente controlado autorizado.

## 3. Turmas

Abra **Turmas**, expanda Novo cadastro, informe o nome (ex.: Turma A) e cadastre. Use Pesquisar para localizar registros. Abra uma turma para editar o nome ou excluir mediante confirmação. Turmas com alunos vinculados, inclusive arquivados, não podem ser excluídas.

## 4. Alunos

Abra **Alunos**, informe nome e turma, e cadastre. É possível editar o nome e mudar a turma de alunos sem histórico. A transferência de alunos com avaliações é bloqueada para preservar o contexto histórico. A exclusão de aluno com histórico resulta em arquivamento; alunos arquivados não aparecem para novas avaliações e podem ser restaurados. Arquivar não apaga gravações.

## 5. Atividades

Abra **Atividades** e informe título, texto de leitura e grupo de atividades comparáveis. Exemplo fictício:

| Campo | Exemplo |
|---|---|
| Título | Leitura de frases — atividade 1 |
| Texto | O gato dorme no tapete. A menina abre a janela. |
| Grupo | Frases curtas — protocolo A |

O grupo identifica atividades com nível, condições e protocolo de aplicação comparáveis, definidos pelo professor. Não reúna textos muito diferentes apenas para produzir um gráfico. Atividades existentes não são editáveis nesta versão: crie outra atividade para alterar o texto. Excluir uma atividade com histórico a arquiva; restaure se necessário.

## 6. Nova avaliação

1. Abra **Nova avaliação**.
2. Selecione turma, aluno ativo e atividade ativa. Confira o texto exibido.
3. Escolha Enviar WAV ou Gravar agora. Use ambiente silencioso, distância confortável do microfone e uma única pessoa lendo.
4. Para gravar, permita o acesso ao microfone, inicie a gravação, peça a leitura e finalize. Para upload, escolha WAV de até 3 minutos e 50 MiB.
5. Escute a gravação quando o controle permitir; refaça se estiver inaudível ou contiver outra pessoa falando.
6. Clique em Analisar leitura e aguarde. A primeira análise pode demorar mais devido ao carregamento dos modelos. Não envie repetidamente enquanto processa.
7. Após a confirmação de salvamento, vá para Revisar leitura.

A gravação é capturada pelo navegador, não pelo container. Se não funcionar em `http://0.0.0.0:8501`, acesse `http://localhost:8501`. Para acesso remoto use HTTPS confiável.

## 7. Revisar leitura

Filtre por turma, aluno, atividade e situação (todas, a revisar ou concluídas). Selecione a avaliação e escute a gravação completa. A tela mostra palavras do texto e possíveis palavras adicionais. A sinalização automática indica necessidade de conferência, não erro confirmado.

| Símbolo | Significado |
|---|---|
| ✓ | Sem divergência, confirmado |
| ! | Divergência confirmada |
| ? | Inconclusivo |
| ⚑ | Pendente sinalizado pelo sistema |
| ○ | Pendente sem sinalização |

Selecione uma palavra para ouvir o trecho, quando disponível. Se a localização for aproximada ou indisponível, escute o áudio completo. Escolha a decisão:

- **Sem divergência:** leitura considerada adequada pelo professor.
- **Registrar divergência:** informe o que foi ouvido; se a palavra foi omitida, marque Palavra omitida. Confirme a divergência.
- **Não consegui identificar:** mantenha inconclusivo quando a evidência não for suficiente.
- **Voltar para pendente:** reabra a decisão para revisão posterior.

Revise também as possíveis palavras adicionais. Confirme a divergência somente se a inserção realmente ocorreu; marque sem divergência se a sinalização não se sustentar. A barra de progresso inclui palavras do texto e ocorrências adicionais.

Depois de ouvir a gravação completa, é possível confirmar em lote as palavras restantes **não sinalizadas e ainda pendentes**, marcando a declaração correspondente. Isso não confirma automaticamente itens sinalizados ou inconclusivos. Uma avaliação só fica concluída quando todos os itens necessários forem resolvidos. Se houver incerteza, não force uma decisão apenas para completar a barra.

A síntese mostra corretas, divergências, pendências, pausas estimadas e indicadores confirmados quando concluída. Use **Baixar síntese pedagógica** para obter um TXT. Proteja esse arquivo como dado pessoal. É possível reabrir decisões; isso pode retirar a avaliação dos indicadores de desempenho até nova conclusão.

## 8. Minha turma

Selecione uma turma. O painel apresenta alunos ativos, cobertura de avaliação, pendências, alunos sem avaliação e sugestões de nova avaliação conforme intervalo configurável (1 a 365 dias, padrão 30). Cobertura considera avaliações existentes, inclusive ainda pendentes; não confunda com desempenho confirmado.

Selecione o grupo de atividades comparáveis para visualizar precisão média, palavras corretas por minuto, evolução coletiva, mapa de dificuldades e mapa de atenção por aluno. A média atual usa a última avaliação concluída de cada aluno. A evolução compara primeira e última avaliação dos mesmos alunos com pelo menos duas gravações distintas. Ausência de evidência não é zero nem sinal de dificuldade.

Use o painel para planejar acompanhamento, não para ranking ou atribuição automática de notas.

## 9. Evolução do aluno

Selecione turma, aluno e grupo comparável. Veja última precisão, palavras corretas por minuto, quantidade de avaliações concluídas, evolução temporal, primeira versus última avaliação e relação entre velocidade e precisão. Consulte palavras para praticar, perfil de leitura, pausas e jornada de atividades. Sugestões são baseadas em regras e observações confirmadas; não são prescrições clínicas.

Exemplo: se uma palavra apareceu em três oportunidades e houve uma divergência confirmada, a tabela pode apresentar 1/3. Observe contexto e quantidade de oportunidades antes de interpretar recorrência. Uma única leitura não estabelece um padrão.

## 10. Análise das atividades

Selecione turma e atividade. O painel usa a última avaliação concluída compatível com o texto por aluno. O mapa de calor apresenta divergências por posição da palavra no texto normalizado; palavras repetidas em posições diferentes são tratadas separadamente. Verde significa nenhuma divergência registrada naquela base, não domínio garantido. A tabela indica quantos alunos apresentaram divergência em cada posição e a proporção correspondente.

Use essas informações para escolher trechos a retomar coletivamente. Uma dificuldade observada em vários alunos também pode refletir a complexidade do texto ou condições de aplicação.

## 11. Idioma

O seletor na barra lateral permite português, inglês e espanhol. A troca afeta rótulos, mensagens e gráficos, não traduz nomes, textos cadastrados ou a fala analisada. Datas, números e fuso mantêm a formatação existente. Salve formulários e decisões antes de trocar o idioma; a preferência vale para a sessão.

## 12. Rotina sugerida

Prepare uma atividade adequada, aplique em condições comparáveis, revise todas as ocorrências, consulte os painéis, planeje uma intervenção e repita a avaliação quando pedagogicamente apropriado. Registre compreensão textual por uma atividade separada. Respeite variantes regionais, sotaques e o contexto do estudante. Consulte [indicadores](metrics.md) e [privacidade](security.md).
