# Segurança, privacidade e limites de uso

[Voltar ao README](../README.md)

## Estado atual

O modo `local` utiliza uma identidade lógica fixa, compartilhada entre sessões. Não é autenticação, nem isolamento real entre professores. A configuração institucional ainda não está implementada; valores de autenticação não suportados falham de forma fechada na implementação de referência. Não publique a aplicação em rede aberta e não utilize dados reais de estudantes sem controles institucionais adequados.

## Dados tratados

Nomes, vínculos escolares, textos, gravações de voz, transcrições, observações pedagógicas e datas. A voz e as observações podem identificar estudantes. Hash de áudio não anonimiza a gravação. Não há criptografia em repouso, anonimização, trilha de auditoria completa ou política de retenção automatizada demonstradas na implementação atual.

## Controles necessários antes de piloto institucional

- Definir finalidade, base legal, transparência e responsabilidades com a instituição e encarregado de dados, considerando LGPD e melhor interesse de crianças e adolescentes.
- Minimizar dados, restringir acesso por perfil e turma, implementar autenticação institucional e autorização efetiva.
- Usar HTTPS confiável, proteger PVCs, backups e relatórios exportados; definir retenção e descarte incluindo cópias.
- Não incluir gravações, bancos, credenciais ou logs identificáveis no Git, imagens ou registries.
- Validar segurança de dependências e modelos, fixar versões e checksums, gerar SBOM e verificar vulnerabilidades antes da publicação.
- Testar execução sem root, UID arbitrário, permissões mínimas e limites de recursos; evitar modo privilegiado.
- Definir procedimento de atendimento a direitos dos titulares, incidentes e exclusão efetiva. Arquivamento funcional não é exclusão de dados pessoais.

A lista é orientação de engenharia, não parecer jurídico nem declaração de conformidade. A instituição deve avaliar requisitos aplicáveis.

## Limites pedagógicos e vieses

Modelos ASR e alinhamento podem falhar com sotaques, idades, ruído e variações de fala. A revisão humana é indispensável, e a ausência de divergência detectada não prova competência. Não use resultados para diagnóstico, punição, ranking ou decisões automatizadas de alto impacto. Valide a ferramenta com profissionais e amostras representativas antes de adoção ampla.

## Rede e dependências

O processamento de referência ocorre no ambiente da aplicação; não há API externa de LLM no pipeline. Downloads de pacotes e modelos requerem rede e envolvem fornecedores externos. Não afirme operação totalmente offline até testar com todos os modelos em cache. Se futuramente integrar agentes ou serviços externos, revise finalidade, autorização, minimização, transferência de dados e risco de exposição antes de enviar qualquer informação de estudante.
