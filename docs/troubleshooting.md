# Operação e solução de problemas

[Voltar ao README](../README.md)

## Diagnóstico rápido

| Sintoma | Verificação / ação |
|---|---|
| Microfone não funciona | Use localhost ou HTTPS; confira permissão do navegador |
| `No match for argument: espeak-ng` | RPM indisponível na UBI9 habilitada; compile fonte conforme guia |
| `Unable to read consumer identity` | Aviso de subscription-manager; não é por si só a causa de RPM ausente |
| `FileNotFoundError: mfa` | Verifique `LEIA_MFA`, wrapper executável, CONDA_HOME e ambiente |
| `ImportError` CTranslate2 | Confirme Python 3.11, CTranslate2 4.6.0 e bibliotecas nativas |
| Conflito Packaging/DeepFilterNet | Preserve Packaging 23.0 com DeepFilterNet 0.5.6 |
| Erro NumPy/PyArrow | Confirme NumPy 1.26.4 e PyArrow 19.0.1 no mesmo interpretador |
| SciPy sem wheel | Verifique Python 3.11 e arquitetura; não use Python 3.14 para a aplicação |
| Alinhamento incompatível | Compare tokens ASR/MFA, cobertura OOV, duração e logs; não ignore validação |
| Avaliação não aparece no desempenho | Conclua palavras e ocorrências adicionais; confira grupo e filtros |
| Horário incorreto | Configure LEIA_TIMEZONE; datas persistidas em UTC |
| Dados sumiram após recriar | Confira volume montado e LEIA_DATA_DIR; não inicialize sobre backup sem conferir |
| Permission denied | Confira UID/GID, permissões do volume, SELinux e diretórios MFA/cache |
| Primeira análise lenta | Downloads e inicialização dos modelos; verifique espaço, rede e recursos |

## Microfone: caso confirmado

O servidor escuta em `0.0.0.0:8501`, mas o navegador deve acessar `http://localhost:8501` ou `http://127.0.0.1:8501` localmente. O endereço `http://0.0.0.0:8501` não disponibilizou a captura no teste relatado; trocar para localhost resolveu. Em acesso remoto, use HTTPS confiável. Não habilite `/dev/snd`, `--privileged` ou desabilite CORS/XSRF para resolver esse caso.

No console do navegador:

```javascript
window.isSecureContext
navigator.mediaDevices
```

Se o contexto não for seguro, corrija a URL. Se for seguro, verifique permissão do site, dispositivo selecionado e permissões do sistema. Um teste de captura (encerra as trilhas imediatamente):

```javascript
navigator.mediaDevices.getUserMedia({audio: true})
  .then(s => s.getTracks().forEach(t => t.stop()))
  .catch(e => console.error(e.name, e.message));
```

Para acesso a servidor remoto com porta publicada apenas em loopback:

```bash
ssh -L 8501:127.0.0.1:8501 usuario@servidor
```

## Diagnóstico do container

```bash
podman ps -a
podman logs --tail 100 voice-analytics
podman inspect voice-analytics --format '{{json .Mounts}}'
podman exec voice-analytics id
podman exec voice-analytics python -m pip check
podman exec voice-analytics ./run-mfa.sh version
podman exec voice-analytics df -h /data
```

Para falhas no build, identifique a primeira instrução que falhou. Não use `--no-cache` automaticamente: alterações nas instruções invalidam o cache correspondente. Para reaplicar atualizações de segurança, reconstrua sem cache e com base atualizada conforme política. Não remova dependências essenciais apenas para fazer o build passar.

## Diagnóstico de alinhamento

Execute o fluxo CLI em diretório novo conforme [desenvolvimento](development.md). Confira `transcription.json`, `alignment.json`, `mfa.log` e, quando gerado, `alignment_diagnostic.json`. A presença de palavras sem fonemas pode indicar OOV; confira dicionário e G2P MFA. Não confunda G2P eSpeak com o modelo G2P do MFA. Se tokens não corresponderem, preserve a falha e investigue; não invente timestamps. O pipeline de produto usa diretórios temporários e pode exibir mensagem genérica, por isso o log do container nem sempre contém a causa completa.

## Backup e recuperação

Pare a aplicação antes de copiar o diretório completo de dados. Exemplo para volume Podman (verifique suporte da versão instalada):

```bash
podman stop voice-analytics
podman volume export voice-analytics-data --output voice-analytics-data-backup.tar
podman start voice-analytics
```

Proteja o arquivo de backup. Para testar restauração, crie um volume novo, importe o tar e execute uma instância isolada em outra porta. Nunca importe sobre a única cópia existente. Confirme cadastros, áudio e revisão; não restaure somente o SQLite sem os WAVs. O cache pode ser reconstruído, mas requer acesso aos modelos. Defina retenção e descarte autorizado.
