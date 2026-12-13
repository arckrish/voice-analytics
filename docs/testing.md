# Testes e homologação

[Voltar ao README](../README.md)

## Testes automatizados

```bash
python -m pip check
python -m unittest discover -s tests -v
```

A suíte histórica cobre normalização e comparação linguística, qualidade temporal, G2P, alinhamento, motor educacional, persistência, CRUD, agregações de dashboard e catálogos i18n. Alguns testes podem exigir dependências externas; execute no ambiente configurado. Não trate a passagem dos testes unitários como validação pedagógica ou garantia de funcionamento do navegador.

## Smoke test de dependências

```bash
python - <<'PYTEST'
import sys
assert sys.version_info[:2] == (3, 11)
import numpy, scipy, soundfile, librosa, parselmouth, matplotlib
import torch, torchaudio, silero_vad, onnxruntime, df.enhance
import faster_whisper, ctranslate2, streamlit, pandas, plotly, pyarrow, dotenv
print('Imports OK')
PYTEST
./run-mfa.sh version
./run-mfa.sh model list acoustic
./run-mfa.sh model list dictionary
./run-mfa.sh model list g2p
espeak-ng -q --ipa -v pt-br dificuldades
```

No container, execute `podman exec voice-analytics /opt/app-root/venv-311/bin/python --version` e `podman exec voice-analytics /opt/conda/bin/conda run -n voice-mfa python --version`. Esperado: 3.11 e 3.14, respectivamente. Verifique também `podman exec voice-analytics ./run-mfa.sh version`.

## Cenários de aceite

| Cenário | Resultado esperado |
|---|---|
| Criar turma, aluno e atividade | Registros disponíveis na nova avaliação |
| Gravar em localhost | Navegador pede permissão; WAV chega à aplicação |
| Upload WAV válido | Análise salva e disponível para revisão |
| Arquivo inválido ou acima do limite | Erro controlado; sem avaliação concluída |
| Texto com nomes ou palavras OOV | Alinhamento tratado; localização incerta não apresentada como segura |
| ASR diverge entre modelos | Candidato para escuta, não erro automático |
| Marcar correto/divergência/inconclusivo | Estado e progresso atualizados |
| Confirmar restantes | Apenas pendentes não sinalizados são confirmados |
| Inserção não revisada | Avaliação não entra no desempenho confirmado |
| Reabrir decisão | Indicadores finais deixam de considerar avaliação incompleta |
| Duas gravações comparáveis distintas | Evolução disponível |
| Reenviar mesmo áudio | Deduplicação nas agregações confirmadas |
| Arquivar aluno/atividade com histórico | Histórico preservado; indisponível para nova avaliação |
| Trocar idioma | Rótulos mudam; dados não são traduzidos |
| Reiniciar e recriar container | Dados preservados nos volumes |
| UID arbitrário | Inicialização, gravação, MFA e persistência sem root |

## Regressão de leitura

Use texto fictício conhecido e gravações de teste autorizadas. Inclua leitura integral, omissão, substituição, inserção, ruído, pausas, palavras repetidas e palavras fora do dicionário. Compare as decisões com escuta humana, não com uma transcrição presumida. Registre tempo de processamento, memória, falhas e cobertura de alinhamento. Teste separadamente diferentes idades, sotaques e condições acústicas antes de qualquer uso institucional.

## Container e navegador

```bash
curl -fsS http://localhost:8501/_stcore/health
podman logs voice-analytics
podman run --rm --user 1000670000:0 -p 127.0.0.1:8502:8501 voice-analytics:5.2
```

O último comando é um teste de UID arbitrário com dados descartáveis; abra localhost:8502 e execute uma avaliação completa. Não basta verificar que a página abre. Em ambiente remoto, teste HTTPS confiável, permissão de microfone, upload, WebSocket e persistência. Para o build de referência, registre digest da imagem, versões dos ambientes e resultados. Esta documentação não executou a suíte nem o build atual.
