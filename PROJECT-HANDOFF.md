# Garmin CGM Direct — passagem de contexto

Atualizado: 2026-12-17  
Repositório: <https://github.com/asilleit/garmin-cgm-direct>  
Branch principal: `main`  
Último commit confirmado: `04d4900` — `docs: confirm direct Libre 3 Plus alternative on fenix6xpro`

Este documento é a fonte de contexto para continuar o trabalho noutro computador.
Leia-o juntamente com `REQUIREMENTS.md`, `README.md` e
`docs/protocol-feasibility.md`. Distingue a aplicação deste repositório da
alternativa de terceiros Libre 3 Kerfstok.

## Objetivo do utilizador

Mostrar as leituras do CGM **Abbott FreeStyle Libre 3 Plus**, no braço, num
Garmin fēnix 6X Pro durante atividades, idealmente por ligação BLE direta
sensor → relógio e sem levar o telemóvel. O utilizador não precisa do histórico
do sensor: pretende as leituras atuais/notificações e o tempo de receção relativo
ao início da atividade. Também quer poder consultar os valores quando desejar;
isso pode exigir uma Watch App, pois um Data Field não tem botão próprio.

O utilizador pediu que alterações locais sejam testadas/validadas e enviadas ao
GitHub; podem ser usadas branches. Não enviar um pacote à Garmin nem publicar
uma nova versão sem pedido/autorização explícita. Em commits, incluir:

`Co-authored-by: Copilot <223556219+Copilot@users.noreply.github.com>`

## Situação em resumo

### O que este repositório contém

- Projeto Connect IQ do tipo **Data Field**, atualmente versão `0.3.1`.
- Dados DEMO e fonte BLE genérica para teste com o perfil padrão Bluetooth SIG
  Continuous Glucose Monitoring (CGM), serviço `0x181F`, medição `0x2AA7`.
- Parser de SFLOAT, valor/tendência e validação de leituras.
- Conversão mg/dL ↔ mmol/L, idade da leitura e tempo decorrido da atividade no
  instante em que uma leitura BLE chega.
- Manifesto expandido para 13 produtos fēnix 6/7.
- Documentação do projeto, lista de testes, publicação e viabilidade.

### O que não contém

- **Não contém adaptador nem protocolo Libre 3/Libre 3 Plus.**
- `0x181F` é usado para ensaiar um periférico compatível de teste; isso não
  implica que o Libre exponha esse perfil.
- Não houve ensaio BLE com um CGM real nem teste físico de BLE desta aplicação.
- Esta aplicação não deve ser apresentada como monitor médico, nem usada para
  decisões terapêuticas. Dados DEMO nunca são leituras clínicas.

### Estado da loja

- O Beta submetido na Connect IQ Store foi a versão **0.3.0**, com manifesto
  limitado à compatibilidade anterior. A página apresentou “App pending” e
  depois ativou o botão Download para a conta do programador.
- A versão local **0.3.1**, incluindo os 13 produtos fēnix 6/7, foi compilada e
  enviada ao GitHub, mas **não foi submetida à Garmin**.
- Link do Beta existente: <https://apps.garmin.com/apps/c7ef5c46-6f9f-48d3-b299-5ad47544df55>
- Não criar a versão pública com o `appID` do Beta. O guia de publicação do
  utilizador indica usar um `appID` novo na submissão pública; confirmar a regra
  atual na Garmin antes de agir.

## Descoberta importante: alternativa que já funciona

Foi confirmada a aplicação de terceiros
[Libre 3 Kerfstok](https://apps.garmin.com/apps/44d1b2ed-bb3d-4b14-a6cf-e52544207f6c).
Em 15/12/2026:

- A descrição e as instruções oficiais da app mencionavam **Libre 3 e Libre 3
  Plus**.
- A lista “Compatible Devices” incluía **fēnix 6X Pro**.
- Configuração descrita pelo autor: iniciar o sensor com Juggluco no telemóvel,
  primeiro confirmar o fluxo para Kerfstok e selecionar “watch” em
  “Direct sensor connection (Libre3)”. Depois da configuração/autenticação, a
  watch app anuncia a ligação direta do sensor ao relógio sem telemóvel durante
  a atividade.
- É uma **Watch App com gravação de atividade própria**, não um Data Field a
  inserir numa atividade nativa Garmin.
- A descrição avisa que o relógio conserva cerca de 12 horas do stream e que
  Juggluco deve voltar a comunicar periodicamente com o relógio para sincronizar.
  Também recomenda alternar a ligação ao telefone para recuperar determinados
  dados históricos.
- O suporte listado é uma declaração do autor/loja; não foi testado por este
  projeto e não constitui certificação da Abbott.

Documentação detalhada do autor:
<https://www.juggluco.nl/Jugglucohelp/kerfstok.html?lang=en>

Fonte pública anunciada pelo autor:
<https://github.com/j-kaltes/Kerfstok>

No momento da inspeção, o código público apontava para uma versão que descreve
sensor → Juggluco → relógio; não foi identificada nessa árvore a implementação
direta da app publicada como Libre 3 Kerfstok. A página de fonte diz que se pode
modificar o código de Kerfstok, mas isso não estabelece automaticamente as
condições de reutilização da implementação direta, que não foi encontrada.

Foi enviado, através do formulário “Contact Developer” da Garmin e com
autorização do utilizador, um pedido ao autor perguntando:

- se existe código-fonte da edição direta ou interface/documentação;
- quais são as condições de reutilização e distribuição;
- se a implementação pode ser adaptada a um Data Field respeitando limites de
  memória/ciclo de vida;
- que só são necessárias leituras live, sem histórico do sensor.

O utilizador autorizou incluir o seu email de resposta
`adrianoleite193@gmail.com`. A Garmin confirmou que a mensagem foi enviada.
**Ainda não há resposta registada.** Não voltar a enviar contactos sem nova
autorização. Verificar a resposta com o utilizador quando retomar.

## Fontes e limites de integração

- [API BluetoothLowEnergy do Connect IQ](https://developer.garmin.com/connect-iq/api-docs/Toybox/BluetoothLowEnergy.html):
  API BLE central, scan, emparelhamento e GATT; inclui o fēnix 6/7. Não é uma API
  NFC.
- [Dexcom com Garmin](https://www.dexcom.com/en-gb/integrations-and-connectivity/lifestyle-devices/garmin):
  Garmin funciona como ecrã secundário e requer smartphone com dados e dentro do
  alcance BLE do CGM e relógio. Não cumpre “sem telemóvel”.
- [Dexcom Direct to Watch](https://www.dexcom.com/en-us/faqs/what-is-direct-to-watch):
  direto ao Apple Watch, não é compatibilidade Garmin.
- [Libre 3 Kerfstok na loja](https://apps.garmin.com/apps/44d1b2ed-bb3d-4b14-a6cf-e52544207f6c):
  fonte primária da descrição e compatibilidade da alternativa de terceiros.
- [Juggluco](https://www.juggluco.nl/Juggluco/index.html): app Android que suporta
  Libre 3/3 Plus e outros sensores; ler sempre a documentação de configuração
  atual antes de orientar o utilizador.

Não implementar handshake, chaves/certificados, protocolo proprietário ou NFC
por inferência, scraping de artefactos, engenharia inversa ou cópia de projeto
terceiro. Aguardar uma interface/documentação/licença adequada ou continuar a
apoiar o utilizador na alternativa publicada. O perfil SIG padrão não é um
substituto para o protocolo Libre.

## Estado técnico deste código

- `manifest.xml`: `type="datafield"`, `minApiLevel="3.1.0"`,
  versão `0.3.1`, `appID` Beta atual
  `0443cdc6-c24b-45f1-966d-c85b56a65b40`.
- Produtos: `fenix6`, `fenix6pro`, `fenix6s`, `fenix6spro`,
  `fenix6xpro`, `fenix7`, `fenix7pro`, `fenix7pronowifi`, `fenix7s`,
  `fenix7spro`, `fenix7x`, `fenix7xpro`, `fenix7xpronowifi`.
- `source/ble/BleManager.mc`: regista o perfil de teste `0x181F`/`0x2AA7`,
  procura por nome `CGMTEST*`, liga, ativa CCCD, interpreta o formato de medição
  padrão e gere retry/desligação. Como o scan filtra o nome `CGMTEST*`, para
  testar deve-se usar periférico simulado com esse nome, serviço GATT e formato
  de medição padrão descritos em `docs/real-ble-test.md`.
- `source/ble/BleGlucoseSource.mc`: envolve o manager; não implementa Libre.
- `source/CgmDataField.mc`: alterna DEMO/BLE pelo setting
  `ble_test_enabled`; mostra idade da medição e tempo `@mm:ss` de atividade
  quando chega nova leitura BLE. O `Info.timerTime` é assumido em milissegundos.
- `source/CgmSettings.mc`: menu legado; alterna unidades e modo “BLE teste”.
  Não foi confirmado no relógio físico que o fluxo do menu seja utilizável.
- `docs/real-ble-test.md`: instruções para testar com nRF Connect.
- `tests/test-cases.md`: matriz maioritariamente manual; automatização pendente.

### Ressalva de qualidade

O código BLE foi compilado, não exercitado em relógio nem periférico real.
Rever antes de afirmar robustez:

- gestão de ligação assíncrona, identidade/bonding e descoberta dos serviços;
- formato completo CGM Measurement, incluindo todos os campos opcionais e
  unidades; garantir que a unidade recebida corresponde ao valor esperado;
- semântica correta do `Time Offset` CGM e deduplicação: é relativo ao início
  da sessão do sensor, não um ID universal de amostra;
- mapping entre tempo de sensor e hora local/tempo decorrido da atividade;
- reabertura/entrada em atividade, background e ciclo de vida do Data Field;
- CC CD write success/failure e erros/permissões BLE;
- exatidão clínica: não validada nem pretendida.

O branch/commit de compatibilidade aumentada compila, mas a exportação de 33
variantes do SDK não equivale a 33 produtos declarados nem a teste físico.

## Build e ambiente Windows

Raiz local usada na máquina de desenvolvimento:

`C:\Users\asilleit\OneDrive - NTT DATA EMEAL\Documentos\Repos\source\repos\Garmin\garmin-cgm-direct`

Ferramentas:

- Connect IQ SDK através de `%APPDATA%\Garmin\ConnectIQ\current-sdk.cfg`.
- Java 17 em `tools\jdk-17\bin`.
- Chave de desenvolvedor em `tools\developer_key`; está ignorada pelo Git.
- Não enviar a chave, JDK, SDK, `.prg`, `.iq` nem `bin/` para o Git.
- Cópia de backup da chave foi criada fora do repositório em
  `C:\Users\asilleit\GarminKeyBackup\developer_key`. Não a mover nem apagar sem
  pedido.

Para compilar e exportar o pacote release para todos os produtos no manifesto:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\build.ps1 -Device fenix6xpro
```

O `-Device` escolhe o `.prg` de validação; o `.iq` de release é exportado para
todos os produtos no manifesto. O SDK atual concluiu “33 OUT OF 33 DEVICES
BUILT”. A compilação para `fenix6spro` também passou. O simulador mostrou o
Data Field DEMO com memória entre cerca de 19 e 21,5 KiB dos 124,5 KiB
indicados pelo simulador; esses valores não são medição de bateria ou BLE.

No Windows, PowerShell pode bloquear a execução do `.ps1`; usar o comando de
execução acima, que aplica `ExecutionPolicy Bypass` só ao processo.

## GitHub e sequência de commits relevante

Remote: <https://github.com/asilleit/garmin-cgm-direct.git>

Commits recentes na `main`:

- `04d4900` — confirma Libre 3 Plus/Kerfstok e compatibilidade `fenix6xpro`;
- `cb6c2d9` — expande a declaração para fēnix 6/7;
- `dbc7832` — corrige ciclo de vida BLE de teste e esclarece viabilidade;
- `1d2c6a4` — versão 0.3.0 e tempo de atividade da leitura;
- `36581ed` — perfil CGM SIG para teste e guia nRF Connect.

No último estado confirmado, `main` e `origin/main` estavam sincronizados em
`04d4900`, sem alterações locais.

## Guia de publicação fornecido pelo utilizador

O guia adicional está no repositório pai `Watch1-Pulso\PUBLISHING-GUIDE.md`.
Princípios importantes a aplicar:

- testar no simulador e corrigir texto cortado antes de publicar;
- exportar `.iq` release;
- Beta primeiro; a Garmin indica que Beta só o programador pode descarregar;
- usar `appID` distinto para uma primeira versão pública segundo a experiência
  descrita nesse guia; verificar orientação atual da Garmin antes de qualquer
  submissão;
- guardar cópia segura da developer key;
- não enviar `developer_key`, SDK/JDK, `.iq`, `.prg` ou `bin/` para GitHub;
- pedir autorização antes de ações irreversíveis/alterações na conta Garmin.

O ícone atual no projeto foi originalmente 40×40; existem imagens de loja
experimentais em `store/`. Confirmar regras e gerar arte final adequada antes
de uma submissão pública.

## Próximos passos recomendados

1. Verificar com o utilizador se houve resposta do autor de Kerfstok.
2. Se recebida, analisar proveniência, licença e o âmbito autorizado. Verificar
   explicitamente se inclui código da ligação direta, Libre 3 Plus, `fenix6xpro`
   e reutilização/distribuição numa app separada.
3. Decidir com o utilizador se o produto final deve ser:
   - Data Field dentro de atividades nativas (requer protocolo/adaptador e teste
     com sensor), ou
   - Watch App com atividade própria, potencialmente mais próxima do desenho
     Libre 3 Kerfstok.
4. Se não existir resposta/código, usar a app existente com o utilizador para
   validar se atende ao objetivo, seguindo as instruções oficiais do autor.
   Essa validação precisa do sensor e relógio reais e deve preservar as
   instruções da app oficial/profissional de saúde.
5. Se o desenvolvimento continuar: rever e corrigir testes BLE de teste, ciclo
   de vida, parser, menus e layouts; adicionar testes automatizados para o que
   puder ser isolado.
6. Só atualizar/submeter Beta após build, revisão da descrição (sem alegar
   Libre real) e consentimento explícito. Não avançar para pública até suporte
   real autorizado, hardware, validação física, privacidade e revisão da loja.

## Não declarar como concluído

- “A nossa app liga ao Libre 3 Plus.”
- “Foi testado sem telemóvel.”
- “O Data Field é clinicamente seguro/aprovado.”
- “Compatível fisicamente com todos os 13 modelos.”
- “A edição direta Kerfstok pode ser reutilizada” sem licença e código
  específicos.

Formulação correta: **há uma app de terceiros na Connect IQ Store que declara
ligação direta ao Libre 3/3 Plus no fēnix 6X Pro após configuração inicial;
este repositório ainda não implementa nem testa essa ligação.**
