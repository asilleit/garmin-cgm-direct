# Garmin CGM Direct — Requisitos e plano de implementação

**Versão:** 1.1 — 15/12/2026 (requisito de consulta pontual / «ler agora»)  
**Estado:** Especificação para desenvolvimento; integração com sensor real **não validada**  
**Dispositivo inicial:** Garmin fēnix 6X Pro (`fenix6xpro`)  
**Aplicação pretendida:** Connect IQ **Data Field** para adicionar às páginas de atividade (corrida, ciclismo, etc.)  
**Linguagem:** Monkey C  
**Objetivo inegociável:** durante o treino, o atleta leva **apenas o sensor CGM no corpo e o relógio Garmin**; sem telemóvel, internet, cloud ou equipamento intermédio. **Objetivo adicional prioritário:** quando o atleta quiser consultar a glicose, o relógio deverá obter/apresentar a última leitura disponível do sensor, por ligação BLE direta (sem depender de sincronização prévia com telemóvel). A leitura por mero encosto NFC não é suportada no Connect IQ do fēnix 6X Pro.

> **Instruções ao agente de desenvolvimento:** Implementa por fases e mantém a rastreabilidade entre requisitos, código e testes. Não confundas uma Watch App, um Watch Face e um Data Field. Não declares que a leitura direta de um CGM está operacional até haver teste com hardware e dados autorizados. Se o sensor não for viável, entrega o protótipo com dados simulados e um relatório de bloqueios — não substituas silenciosamente a ligação direta por uma solução que necessite do telemóvel durante a atividade.

---

## 1. Visão do produto

### Problema
Um atleta com diabetes quer consultar a **glicose medida por um sensor CGM** enquanto corre, sem transportar um telemóvel. A informação deve integrar-se, de preferência, na **aplicação de corrida nativa** do Garmin, juntamente com ritmo, distância e frequência cardíaca.

### História de utilizador principal
> Como atleta, quero iniciar a atividade de corrida no Garmin fēnix 6X Pro, adicionar um campo de glicose à página da atividade e consultar a última leitura disponível do meu sensor durante o treino, sem transportar o telemóvel.

### Critérios principais de sucesso
1. O Garmin recebe leituras **diretamente de um CGM compatível por Bluetooth Low Energy (BLE)**, quando viável e autorizado.
2. O atleta não precisa do telemóvel **durante** a corrida. Um telemóvel/computador **antes** do treino para ativação ou preparação do sensor pode ser admissível, mas tem de ficar documentado.
3. O campo mostra o valor, unidade, tendência (se fornecida/validada), idade da leitura e estado da ligação. **Consulta pontual:** ao abrir/ativar o campo, deve procurar ou restabelecer BLE e apresentar o valor mais recente disponibilizado pelo CGM, quando o protocolo o permitir. Não prometer uma medição nova instantânea.
4. Valores antigos ou inválidos **nunca** são apresentados como atuais.
5. O campo funciona dentro de uma página da atividade nativa, mantendo a gravação normal do Garmin.
6. Instalação, configuração, testes e eventual publicação na Connect IQ Store estão documentados.

### Não objetivos da v1
- Leitura NFC por aproximação do relógio ao sensor (API pública Connect IQ não disponibiliza NFC genérico).
- Substituição de dispositivos médicos, alarmes certificados ou recomendações de tratamento.
- Cálculo de doses de insulina ou recomendações clínicas.
- Integração por internet/telemóvel **durante** a corrida.
- Exibição permanente no Watch Face principal: trata-se de **outro tipo de aplicação** e exige análise própria.
- Suporte simultâneo a todas as marcas de CGM no primeiro lançamento.

---

## 1.1. Requisito prioritário: «quero ler a glicose agora»

### Resultado pretendido pelo utilizador
O atleta pode aproximar o pulso do sensor no braço **ou** simplesmente aceder ao campo de glicose durante uma corrida, e quer que o Garmin consulte a **última medição existente no CGM** naquele momento, **sem usar telemóvel**.

### Duas tecnologias que não podem ser confundidas

| Modalidade | Ação do atleta | O que o fēnix 6X Pro permite em Connect IQ | Decisão |
|---|---|---|---|
| Leitura pontual por **NFC** | Encostar o relógio ao sensor | A API pública Connect IQ não disponibiliza leitura NFC genérica; o NFC do Garmin Pay não é uma API de leitura CGM. | **Fora do âmbito e não prometida** neste relógio. |
| Consulta/ligação pontual por **BLE** | Aceder ao Data Field; aproximar pode melhorar o sinal | `Toybox.BluetoothLowEnergy` suporta procura, ligação e operações GATT em Data Fields no `fenix6xpro`. | **Prioridade P0, sujeita ao protocolo e autorização do CGM**. |

**Atenção:** BLE não é NFC nem «scan por encosto». Aproximar o relógio do sensor não desencadeia automaticamente uma nova medição. O CGM poderá transmitir por notificações ou disponibilizar uma característica legível; só usar `requestRead()` se o modelo de sensor efetivamente suportar essa operação. O valor pode ser a última leitura que o sensor já mediu (por exemplo, há cerca de 1 minuto), nunca é garantidamente uma nova medição instantânea.

### Experiência-alvo no Data Field, sem botões próprios
1. O utilizador abre/inicia a atividade Garmin de corrida e navega até à página com o campo de glicose.
2. O Data Field inicia ou retoma a descoberta/ligação direta ao CGM autorizado. A lógica de ligação poderá começar ao iniciar a atividade para reduzir a espera, mas tem de respeitar o ciclo de vida e as restrições de energia.
3. Mostra `A PROCURAR SENSOR`, `A LIGAR` e `A AGUARDAR LEITURA` conforme o estado.
4. Quando chega uma leitura válida, mostra o valor, unidade, tendência se disponível e **idade da medição original**.
5. Se o sensor não responder, ou se o valor estiver antigo, indica explicitamente a falha; **não** mostra um valor antigo como atual.

**Limitação de interação:** a Garmin indica que Data Fields não aceitam diretamente comandos físicos do utilizador na interface de atividade. O fēnix 6X Pro não tem ecrã tátil; portanto **não prometer um botão «Ler agora» dentro de um Data Field**. Para uma ação manual explícita por botão, estudar uma **Watch App** separada (com maior controlo dos botões), preservando que esta não é o mesmo que o campo da atividade nativa.

### Dependências que bloqueiam leitura real
- Escolha do modelo CGM e versão exata, região e firmware.
- Sensor operacional, inicializado e com medições disponíveis.
- Documentação/autorização do protocolo BLE, autenticação e possibilidade de ligação com o Garmin sem outro recetor presente.
- Validação de leitura GATT sob pedido **ou** subscrição a notificações, de acordo com o que o sensor permitir.
- Testes no fēnix 6X Pro físico; o simulador e um periférico BLE de teste não comprovam que um CGM real funcione.

### Aceitação específica de «consulta pontual»
- [ ] Entrar na página do campo com o telemóvel ausente inicia/retoma a comunicação BLE sem intervenção de terceiros.
- [ ] Caso o sensor disponibilize dados, a última leitura recebida aparece com timestamp real e estado de atualização.
- [ ] Medir e registar o **tempo até à primeira leitura** após ligação, sem inventar um SLA antes dos testes.
- [ ] Repetir teste após afastar o relógio e voltar a aproximá-lo: reconexão automática quando viável.
- [ ] Verificar se `requestRead()` é aplicável ao protocolo, ou se é obrigatório aguardar notificações do sensor.
- [ ] A ausência de dados, falha de ligação e leituras antigas são claramente visíveis.
- [ ] Se o requisito for um **botão físico para pedir leitura naquele instante**, produzir proposta de Watch App e registar a limitação do Data Field.

---

## 2. Factos confirmados e hipóteses pendentes

| ID | Afirmação | Estado / consequência |
|---|---|---|
| F01 | fēnix 6X Pro: 280 × 280 px, ecrã circular MIP, 64 cores, sem toque, cinco botões. | Confirmado pela referência Garmin. |
| F02 | Identificador Connect IQ: `fenix6xpro`. | Confirmado. |
| F03 | Limite de memória do Data Field: **131 072 bytes (128 KiB)**; Background: **32 768 bytes (32 KiB)**. | Confirmado na ficha do dispositivo; monitorizar uso real. |
| F04 | `Toybox.BluetoothLowEnergy` existe desde API 3.1 e lista Data Field e fēnix 6X Pro entre os suportados. | Confirmado; exige permissão `BluetoothLowEnergy`. |
| F05 | `WatchUi.DataField.compute()` recebe `Activity.Info` cerca de uma vez por segundo. | Confirmado; **não implica** nova leitura CGM a cada segundo. |
| F06 | A app **Libre 3 Kerfstok** afirma fazer ligação direta ao Libre 3 sem telemóvel durante o treino. | Referência comunitária útil; é uma **Watch App**, não prova que o mesmo funcione num Data Field no fēnix 6X Pro. |
| F07 | O repositório público `j-kaltes/Kerfstok` documenta sobretudo um fluxo **sensor → Juggluco no telemóvel → relógio**. | Não assumir que contém o código da edição direta Libre 3 nem licença automática para copiar esse código. |
| H01 | Um modelo específico de CGM poderá transmitir dados acessíveis por BLE a um Data Field do fēnix 6X Pro. | **Por validar com sensor real, protocolo e requisitos de autorização.** |
| H02 | Uma ligação CGM poderá manter-se/reestabelecer-se durante uma atividade nativa Garmin. | **Por validar no dispositivo físico.** |
| H03 | Uma configuração inicial via app do fabricante/Juggluco poderá deixar o sensor pronto para funcionamento posterior sem telemóvel. | **Dependente do modelo, versão, região e mecanismo permitido.** |

**Atenção às versões:** usar APIs disponíveis no dispositivo-alvo; não introduzir chamadas de API 4.x/5.x apenas porque existem nas versões recentes do SDK. O SDK atual pode compilar para um alvo antigo, mas isso não aumenta as capacidades desse relógio.

---

## 3. Decisão de arquitetura

### 3.1 Percurso ideal

```text
[CGM colocado no corpo]
          |
          | Bluetooth Low Energy (direto, sem Internet)
          v
[Garmin fēnix 6X Pro]
  +----------------------+
  | Data Field: glicose  |
  | valor + tendência    |
  | idade + estado BLE   |
  +----------------------+
          |
          v
[Página de corrida nativa, com os outros campos Garmin]
```

**Dependências da ligação direta:** GATT/serviços/características, formato das leituras, eventual emparelhamento, autenticação, chaves, autorização do fabricante e política de conexões BLE. A Garmin fornecer uma API BLE **não significa** que o sensor permita uma segunda ligação ou disponibilize dados interpretáveis.

### 3.2 Alternativa condicionada: Watch App própria
Se a receção BLE não for viável em Data Field durante a atividade nativa, analisar uma **Watch App** que receba dados e grave atividades. Isto mantém o requisito **sem telemóvel durante o treino**, mas **não** preserva a interface de corrida nativa. Só alterar o âmbito após informar o utilizador e documentar o motivo.

### 3.3 Projeto preparado para vários sensores
Não acoplar o ecrã ao protocolo BLE de um fabricante. Definir `GlucoseReading` e uma interface lógica `GlucoseSource`:

- `MockGlucoseSource`: dados simulados determinísticos, para desenvolvimento sem CGM.
- `BleGlucoseSource`: implementação futura para um sensor **específico, autorizado e testado**.
- `SourceCapabilities`: metadados (intervalo esperado, tendência, disponibilidade).
- Múltiplas fontes futuras apenas através de adaptadores próprios, nunca com suposições sobre formatos/protocolos.

---

## 4. Requisitos funcionais (RF)

| ID | Requisito | Prioridade | Aceitação |
|---|---|---|---|
| RF-01 | Ser um **Connect IQ Data Field** instalável e selecionável em páginas de atividade. | P0 | Surge na lista de campos e rende na corrida nativa. |
| RF-02 | Suportar `fenix6xpro`, sem API incompatível. | P0 | Compila para o target e passa o simulador. |
| RF-03 | Apresentar um valor de glicose, com unidade visível. | P0 | Valor fictício aparece no modo simulado. |
| RF-04 | Suportar **mg/dL** e **mmol/L** com conversão e arredondamento documentados. | P0 | Testes numéricos e casos de fronteira. |
| RF-05 | Apresentar tendência **apenas quando fornecida e validada**. | P0 | Tendência desconhecida mostra `--`, nunca seta inventada. |
| RF-06 | Mostrar idade/horário da última medição real. | P0 | A idade aumenta mesmo quando o ecrã atualiza. |
| RF-07 | Distinguir `SEM_DADOS`, `A_PROCURAR`, `A_LIGAR`, `LIGADO`, `DESLIGADO`, `DADOS_ANTIGOS`, `ERRO`. | P0 | Cada estado é legível e verificável em testes. |
| RF-08 | Obter, se viável, leituras **diretas por BLE**, sem telemóvel durante atividade. | P0 — investigação | Prova de conceito com modelo identificado e hardware real. |
| RF-09 | Procurar, associar, conectar, ler/subscrever e reconectar sem bloqueios. | P0 — após RF-08 | Testes com afastamento, perda de rádio e reinício de atividade. |
| RF-10 | Nunca apresentar leitura antiga como se fosse atual. | P0 | Estado desatualizado sobrepõe-se ao valor/colorido normal. |
| RF-11 | Adaptar a UI a campo inteiro, meio e pequeno. | P1 | Sem truncagem em layouts reais do fēnix 6X Pro. |
| RF-12 | Permitir escolher unidades e estilo de exibição nas configurações. | P1 | Opções persistem após reinício, se API de definições aplicável. |
| RF-13 | Mostrar gráfico histórico curto **apenas se houver amostras fiáveis**. | P2 | Não fabricar pontos quando faltam leituras. |
| RF-14 | Permitir gravar dados no FIT **apenas com opção explícita e avaliação de privacidade**. | P2 | Por omissão desativado; compatibilidade confirmada. |
| RF-15 | Publicar na Connect IQ Store depois de validação técnica, de segurança e regulatória. | P2 | Pacote `.iq`, materiais e revisão preparados. |
| RF-16 | Ao abrir o campo, tentar descobrir/ligar ao CGM **diretamente**, sem telemóvel, e mostrar a última leitura disponível. | P0 — investigação | Teste físico de consulta pontual com CGM específico; registo do tempo até à leitura. |
| RF-17 | Distinguir `A AGUARDAR LEITURA` de `LIGADO`, sem pressupor que ligar por BLE gera nova medição. | P0 | Cenários de ligação sem dados e dados antigos são exibidos corretamente. |
| RF-18 | Documentar que o fēnix 6X Pro não suporta leitura de CGM por NFC via API pública. | P0 | README e UI não prometem consulta NFC por encosto. |
| RF-19 | Não implementar botão «Ler agora» dentro de Data Field com botões físicos; avaliar Watch App se interação manual explícita for obrigatória. | P0 — decisão de produto | Limitação documentada e alternativa especificada. |

P0 = obrigatório; P1 = desejável no MVP; P2 = evolução.

---

## 5. Requisitos não funcionais (RNF)

- **Segurança:** app de visualização secundária; não substitui leitor/app/alarme médico e não recomenda decisões terapêuticas.
- **Integridade dos dados:** validar origem, timestamp, unidade, intervalo plausível, ordem de chegada e duplicados. Não inventar leituras.
- **Atualidade:** política de *stale data* parametrizada em função do sensor. Por omissão no protótipo, destacar claramente qualquer leitura sem atualização no intervalo esperado; o valor-limite definitivo exige avaliação e testes. Mostrar `SEM LEITURA` quando não houver timestamp válido.
- **Privacidade:** minimizar recolha, não enviar glicose para servidores na arquitetura direta e não incluir dados reais em logs; proteger e limitar retenção de qualquer identificador/credencial.
- **Usabilidade:** leitura rápida em movimento, elevado contraste em MIP, informação redundante (texto/ícone, não apenas cor), tamanhos adequados e estados de falha evidentes.
- **Desempenho:** não bloquear callbacks de desenho/`compute()` com operações de descoberta, parsing pesado ou espera; monitorizar memória e gasto de bateria.
- **Resiliência:** tratamento de desconexão, reconexão, falha de emparelhamento e saída da página; libertar recursos BLE.
- **Compatibilidade:** compilar e validar precisamente para `fenix6xpro`; não anunciar outros modelos não testados.
- **Licenciamento:** confirmar licenças de bibliotecas, protocolos, imagens e código externo. Repositório público não implica permissão para uso comercial.
- **Localização:** interface inicialmente em português, com inglês como evolução; números e unidades sem ambiguidade.

---

## 6. Modelo de dados (contrato entre fonte e UI)

Exemplo **fictício**, sem dados clínicos reais:

```json
{
  "value_mgdl": 112,
  "trend": "stable",
  "measured_at_unix": 1797339600,
  "received_at_unix": 1797339611,
  "source": "mock",
  "sensor_id_hash": null,
  "status": "ok"
}
```

**Campos obrigatórios:** valor, unidade canónica, `measured_at`, estado de validade.  
**Tendência:** enum `rising_fast`, `rising`, `stable`, `falling`, `falling_fast`, `unknown` — mapear **apenas** segundo documentação/protocolo de cada sensor; não inferir tendências clínicas de duas amostras sem validação.  
**Idade da leitura:** `agora - measured_at`, nunca `agora - received_at`; rejeitar timestamps futuros/incoerentes.  
**Histórico:** buffer circular limitado (por exemplo, últimas 12–24 amostras), sem criar amostras falsas.

---

## 7. Fluxo BLE a implementar — apenas após identificação do sensor

1. Confirmar **modelo exato**, geração, firmware, região, idade/ativação do sensor e se já está associado a outro recetor.
2. Verificar documentação do fabricante e **permissão de acesso ao protocolo**. Não assumir que protocolos protegidos podem ser contornados.
3. Confirmar se o Garmin pode descobrir o sensor e quais os **serviços/UUIDs GATT** publicamente documentados/autorizados.
4. Adicionar ao manifesto a permissão Connect IQ `BluetoothLowEnergy`.
5. Criar uma implementação de `BluetoothLowEnergy.BleDelegate` para receber eventos assíncronos.
6. Usar as funções compatíveis com API 3.1, conforme apropriado: `setDelegate`, `registerProfile`, `setScanState`, `pairDevice` e operações GATT através das classes do módulo. Confirmar as assinaturas exatas no SDK instalado.
7. Definir máquina de estados: `IDLE → SCANNING → CONNECTING → DISCOVERING → SUBSCRIBED → RECEIVING`; transições para `ERROR/RETRY/STOPPED`.
8. Implementar descoberta e reconexão com *backoff* (sem loops agressivos) e tratamento de sensor ausente.
9. Validar pacotes recebidos **apenas com especificação autorizada**: integridade, unidade, timestamp e tendência.
10. Atualizar o modelo de dados e comunicar ao desenho do campo sem bloquear a interface.
11. Encerrar ligação e libertar recursos quando o campo/atividade deixar de estar ativo, segundo o ciclo de vida aplicável.
12. Testar interferências, distância, bateria, encerramento/reabertura de atividade, sensor expirado e sensor trocado.

**Não incluir no MVP:** extração de segredos/chaves de apps de terceiros, bypass de autenticação ou desativação de proteções do sensor. Se for necessária autorização de fabricante, documentá-la como dependência externa.

---

## 8. Interface gráfica

### Layouts a suportar
- **Campo completo:** glicose grande, unidade, tendência, idade, estado de ligação e, opcionalmente, mini-gráfico.
- **Meio campo:** valor, seta e idade numa linha/duas linhas.
- **Campo pequeno:** valor grande + unidade abreviada; estado `ANTIGO`/`SEM DADOS` claramente visível.

As áreas utilizáveis dependem do número e posicionamento dos campos na atividade e dos **obscurity flags** do dispositivo; não desenhar apenas para o círculo completo de 280 × 280. Usar dimensões do `Graphics.Dc` e testar múltiplos layouts reais.

### Regras de visualização
- Nunca converter `SEM DADOS` para `0`.
- Nunca manter o verde de uma leitura antiga; apresentar `DADOS ANTIGOS` ou `--` e idade.
- A tendência `unknown` mostra `--`, não seta horizontal por defeito.
- Evitar ícones/imagens pesados; priorizar fontes e primitivas gráficas.
- Não depender exclusivamente de verde/vermelho por causa de contraste e acessibilidade.
- Diferenciar claramente dados simulados: `DEMO`.

### Configurações do utilizador
Inicialmente: `unidade`, `estilo compacto`, `mostrar idade`, `mostrar tendência`, `modo demo`.  
Posteriormente: escolha de fonte/sensor, esquema de cores e opções de histórico.  
Não permitir que modo demo seja confundido com monitorização real.

---

## 9. Estrutura sugerida do repositório

O nome é provisório. Criar **repositório independente** do projeto Watch Face existente.

```text
garmin-cgm-direct/
├── README.md
├── REQUIREMENTS.md
├── CHANGELOG.md
├── LICENSE
├── .gitignore
├── manifest.xml
├── monkey.jungle
├── source/
│   ├── CgmApp.mc
│   ├── CgmDataField.mc
│   ├── model/
│   │   ├── GlucoseReading.mc
│   │   └── GlucoseState.mc
│   ├── sources/
│   │   ├── MockGlucoseSource.mc
│   │   └── BleGlucoseSource.mc
│   ├── ble/
│   │   ├── BleManager.mc
│   │   └── BleDelegate.mc
│   └── ui/
│       └── CgmRenderer.mc
├── resources/
│   ├── strings/
│   │   └── strings.xml
│   ├── drawables/
│   │   └── drawables.xml
│   └── settings/                 # apenas se configurado no projeto
├── docs/
│   ├── architecture.md
│   ├── protocol-feasibility.md
│   ├── setup-and-simulator.md
│   ├── hardware-test-plan.md
│   ├── privacy-and-safety.md
│   └── publishing.md
└── tests/
    └── test-cases.md
```

**Nota:** esta é uma proposta de organização, não ficheiros compilados. Nomes de recursos e configuração devem ser ajustados ao gerador oficial e às regras do SDK. Os testes podem ser automatizados com as ferramentas do Connect IQ quando possível; caso contrário, documentar testes manuais reproduzíveis.

---

## 10. Ambiente e ferramentas

**Obrigatórias**
1. Visual Studio Code.
2. Extensão oficial **Monkey C**.
3. Garmin Connect IQ SDK + SDK Manager.
4. Java na versão requerida pelo SDK/extensão em uso.
5. Chave de desenvolvimento para compilação/assinatura.
6. Simulador Garmin Connect IQ com alvo `fenix6xpro`.
7. Garmin fēnix 6X Pro físico, com firmware atualizado, para validar BLE real.
8. Um sensor CGM **escolhido posteriormente**, com disponibilidade e acesso legítimo aos dados.

**Recomendadas**
- Git e repositório privado durante POC.
- Registo de testes, *screenshots* e medições de bateria.
- Periférico BLE de desenvolvimento com GATT de teste, por exemplo Nordic nRF52, para validar o pipeline Garmin BLE antes do sensor real.
- Ferramenta BLE de diagnóstico para um dispositivo/periférico de **teste próprio**.

**Simulador BLE:** o simulador Connect IQ pode necessitar de um *dongle*/kit Nordic compatível e configuração de porta, conforme a documentação oficial. **Não assumir** que o simulador comunica com um CGM real apenas por ter Bluetooth no computador.

---

## 11. Plano de execução — fases e portas de decisão

### Fase 0 — Revisão técnica e escolha de sensor (obrigatória)
- [ ] Confirmar API máxima/versão de firmware do fēnix 6X Pro em uso.
- [ ] Inspecionar compatibilidade de `BluetoothLowEnergy` para `Data Field` na referência Garmin.
- [ ] Comparar **FreeStyle Libre 3/3 Plus**, **Dexcom G7** e outros sensores segundo acesso BLE, autorizações, vínculo a recetor, dependência de ativação e disponibilidade regional.
- [ ] Investigar **Libre 3 Kerfstok** como prova de possibilidade **em Watch App**. Verificar dispositivos compatíveis listados, documentação do autor e fonte da **edição direta**, sem presumir que o repositório Kerfstok genérico a contém.
- [ ] Solicitar/documentar protocolos oficiais e regras de licenciamento.
- [ ] Registar matriz de compatibilidade e recomendar **um** modelo para POC, com evidência.

**Saída:** `docs/protocol-feasibility.md` contendo `viável / não demonstrado / bloqueado` e fontes.  
**Gate G0:** só avançar para BLE CGM real se houver acesso legítimo e uma hipótese técnica verificável.

### Fase 1 — Data Field com simulação
- [ ] Criar projeto `datafield` para `fenix6xpro`.
- [ ] Implementar `MockGlucoseSource`, dados e estados.
- [ ] Implementar campos visuais (valor, unidade, tendência, idade, erros).
- [ ] Criar três configurações de layout.
- [ ] Executar no simulador e guardar capturas.
- [ ] Medir memória usada no Data Field.

**Saída:** código-fonte, `.prg` se compilado, *screenshots*, instruções e resultados.  
**Gate G1:** interface e estado de erro funcionam sem sensor real.

### Fase 2 — Prova de conceito BLE com periférico de desenvolvimento
- [ ] Montar periférico BLE de teste com dados **fictícios**, através de GATT documentado.
- [ ] Implementar `BleManager` e `BleDelegate`.
- [ ] Testar descoberta, ligação, notificações, perda de sinal e reconexão.
- [ ] Verificar funcionamento dentro da corrida nativa no relógio físico.
- [ ] Medir o tempo entre abrir a página do campo e receber uma leitura válida do periférico BLE de teste; testar com e sem ligação prévia.
- [ ] Testar reconexão por aproximação após afastamento, sem assumir que proximidade inicia leituras como numa operação NFC.
- [ ] Medir estabilidade e consumo.

**Gate G2:** o Data Field recebe valores de um periférico BLE de teste, sem telemóvel durante a atividade.

### Fase 3 — Um sensor CGM real, se autorizado
- [ ] Selecionar sensor exato e preparar ativação/pareamento autorizado.
- [ ] Implementar adaptador de protocolo documentado.
- [ ] Confirmar se suporta comunicação sem telemóvel após configuração inicial.
- [ ] Validar leitura, tempo de atualização, timestamps, tendências e reconexão.
- [ ] Testar **consulta pontual sem telemóvel** ao abrir a página: procurar, conectar, aguardar/ler valor suportado pelo CGM e registar o tempo até à primeira leitura.
- [ ] Confirmar se o CGM suporta `requestRead()` ou apenas notificações BLE periódicas; não apresentar «medição instantânea» caso não exista.
- [ ] Confirmar o comportamento quando o sensor já está ligado ao equipamento oficial.
- [ ] Comparar os valores e timestamps com a fonte de referência **apenas para verificação técnica** e com consentimento; não alterar decisões terapêuticas com base no protótipo.

**Gate G3:** demonstrar leituras reais no fēnix 6X Pro durante atividade nativa, sem telemóvel.  
**Se falhar:** não declarar o Data Field funcional com CGM. Documentar causa e avaliar, **se aprovado**, Watch App separada.

### Fase 4 — Endurecimento do MVP
- [ ] Tratar falta de dados, dados antigos e sensor substituído.
- [ ] Validar configurações, tradução e acessibilidade.
- [ ] Verificar memória, *crashes* e bateria em treinos representativos.
- [ ] Fazer revisão de código, tratamento de exceções e privacidade.
- [ ] Testar instalação por `.prg` no relógio e adicionar campo à atividade.
- [ ] Elaborar guia para o utilizador.

**Gate G4:** comportamento estável e seguro dentro do âmbito declarado.

### Fase 5 — Preparação para Connect IQ Store
- [ ] Confirmar se o uso previsto exige enquadramento/registo/regulação de dispositivo médico e aconselhamento jurídico especializado antes de publicar.
- [ ] Verificar termos e autorizações do fabricante do CGM.
- [ ] Preparar política de privacidade, descrição fiel e limitações.
- [ ] Gerar `.iq` com `Monkey C: Export Project`.
- [ ] Preparar ícone, capturas reais, nome, idiomas, lista exata de dispositivos e contactos.
- [ ] Submeter no portal Garmin, acompanhar revisão e corrigir eventuais observações.
- [ ] Não prometer aprovação.

**Gate G5:** requisitos técnicos, de direitos e regulatórios cumpridos, pronto para análise da Garmin.

---

## 12. Matriz de testes obrigatórios

| Teste | Resultado esperado |
|---|---|
| Instalação no fēnix 6X Pro | Data Field aparece na lista de campos. |
| Ecrã com 1/2/4/6 campos | Valor e estado legíveis sem cortes. |
| Sem sensor | Mostra `SEM DADOS`, nunca glicose fictícia sem selo `DEMO`. |
| Sensor encontrado mas sem dados | Mostra `A LIGAR` / `A AGUARDAR` conforme estado. |
| Dados válidos | Valor, unidade, tendência validada e idade coerentes. |
| Dados antigos | Estado visível `DADOS ANTIGOS` e ausência de aparência de normalidade. |
| Timestamp inválido/futuro | Amostra rejeitada; estado adequado. |
| Duplicados/falhas de amostras | Não cria pontos nem tendências artificiais. |
| Troca de unidades | Conversão e arredondamento testados. |
| Afastar sensor | Atualiza estado; tenta reconectar com *backoff*. |
| Retomar atividade após pausa | Interface consistente; reconectar se necessário. |
| Desligar/religar relógio | Estado persistente seguro, sem reutilizar dado como atual. |
| Correr com telemóvel desligado/ausente | O Garmin mantém a leitura **se** a integração direta estiver validada. |
| Abrir página de glicose quando o sensor está próximo | Inicia ligação BLE automática e apresenta última leitura quando recebida; regista latência até à primeira leitura. |
| Aproximar relógio após período sem sinal | Tenta reconectar por BLE; não afirma realizar scan NFC. |
| Campo conectado, mas sem novo valor | Mostra `A AGUARDAR LEITURA` ou `DADOS ANTIGOS`, com idade correta; nunca inventa medição. |
| 30–60 min de atividade de teste | Sem crash; medir estabilidade, bateria, latência e perdas. |
| Bloqueio de autorização/protocolo | Falha explícita, sem contornar mecanismos de segurança. |

O valor **30–60 minutos** é apenas um ensaio inicial de estabilidade, não prova de segurança clínica ou fiabilidade em treino prolongado. Definir posteriormente testes mais extensos.

---

## 13. Critérios de aceitação de uma versão utilizável

Um MVP só pode ser anunciado como **campo de glicose sem telemóvel para o fēnix 6X Pro** se:

- [ ] A aplicação for realmente **Data Field**, e não apenas Watch App.
- [ ] Correr dentro da atividade Garmin nativa.
- [ ] Receber leituras de **sensor exato e testado diretamente por BLE**.
- [ ] Permitir **consulta pontual** ao ativar/abrir o campo: ligação ou reconexão e visualização da última leitura disponibilizada pelo sensor, com latência e timestamp testados/documentados.
- [ ] Manter-se funcional durante a atividade **sem telemóvel por perto**.
- [ ] Indicar claramente leituras desatualizadas e falhas.
- [ ] Documentar modelo/firmware do sensor, processo de configuração e limitações.
- [ ] Passar testes de memória, estabilidade, bateria e privacidade.
- [ ] Ter avaliação de direitos de integração, segurança e enquadramento regulatório.

**Prova de conceito simulada ≠ integração CGM real.**  
**App publicada de terceiros ≠ garantia de compatibilidade com este relógio ou com o tipo `datafield`.**

---

## 14. Segurança do utilizador, privacidade e responsabilidade

1. A glicose CGM é normalmente medida no fluido intersticial, podendo divergir do valor sanguíneo e apresentar atraso, sobretudo com mudanças rápidas durante exercício.
2. Esta aplicação deve ser especificada como **visualização suplementar**, sem substituir a solução oficial, alarmes médicos, indicações clínicas ou confirmação por método recomendado pelo fabricante.
3. A primeira versão não deve emitir recomendações sobre dose de insulina, alimentação, suspensão/retoma de exercício ou tratamento.
4. Nunca transformar ausência de ligação em indicação de valor normal.
5. Assegurar cumprimento de políticas Garmin, termos dos fornecedores e legislação de dados de saúde aplicável (incluindo RGPD na UE, se aplicável).
6. Antes de disponibilização pública, pedir análise jurídica/regulatória adequada ao **uso previsto**; um aviso de responsabilidade não elimina automaticamente requisitos regulatórios.
7. Não guardar identificadores de sensor, chaves ou valores de glicose em logs públicos, Git, screenshots partilhadas ou relatórios sem anonimização e fundamento adequado.
8. O desenho e as mensagens de estado devem facilitar distinguir "sem leitura" de "valor medido".

---

## 15. Entregáveis do programador/agente

**Entrega 1 — primeira iteração, independente do sensor**
- Código Monkey C e recursos do Data Field.
- Projeto completo e reproduzível no VS Code.
- Modo demo claramente assinalado.
- *Screenshots* do simulador para layouts distintos.
- README com instalação, execução, teste e eventual `.prg`.
- Lista de APIs usadas e respetiva compatibilidade.
- Relatório do que foi **efetivamente compilado/testado** versus o que não foi.

**Entrega 2 — BLE de teste**
- Fonte BLE para periférico GATT controlado.
- Logs **sem dados pessoais** e resultados de testes no Garmin físico.
- Relatório de latência, reconexão e utilização de recursos.

**Entrega 3 — CGM real (condicional)**
- Adaptador para **um** modelo concreto.
- Instruções legítimas de configuração inicial.
- Evidência de leitura direta sem telemóvel durante a corrida.
- Matriz de compatibilidade e limitações documentadas.

**Entrega 4 — publicação (condicional)**
- Artefacto `.iq` para dispositivos efetivamente suportados.
- Texto da ficha da Connect IQ Store, capturas, política de privacidade e documentação de revisão.
- Checklist técnica/regulatória sem prometer aprovação.

---

## 16. Instruções práticas para o próximo agente ChatGPT

1. **Começar pela auditoria de viabilidade**, não pelo desenho de um protocolo CGM especulativo.
2. Se já existir um repositório partilhado, analisá-lo antes de criar código novo; preservar o histórico. Este projeto pode ser independente do Watch Face anterior.
3. Criar o **Data Field simulado** imediatamente, com separação entre modelo, fonte e UI.
4. Usar **apenas APIs Garmin suportadas** e referenciar versão/métodos na documentação.
5. Não inventar UUIDs, chaves, características BLE, processo de ativação de sensor nem dados reais.
6. Antes de prometer leitura direta Libre 3, confirmar se o código e a compatibilidade da **edição direta** Kerfstok são acessíveis e aplicáveis ao `fenix6xpro`.
7. Não implementar bypass de autenticação; privilegiar APIs/protocolos documentados e permissões do fabricante.
8. Demonstrar compilação/simulador com outputs verificáveis; se não tiver SDK ou relógio físico, assinalar claramente a limitação.
9. Produzir um resumo a cada fase: **feito**, **testado**, **pendente**, **bloqueado**, **próxima decisão**.
10. Pedir ao utilizador apenas inputs indispensáveis à fase seguinte, como o modelo do sensor ou acesso a hardware; não bloquear o protótipo com dados simulados enquanto isso está por decidir.

---

## 17. Referências verificadas em 15/12/2026

**Garmin (fontes primárias):**
- Device Reference — fēnix 6X Pro: https://developer.garmin.com/connect-iq/device-reference/fenix6xpro/
- BLE API: https://developer.garmin.com/connect-iq/api-docs/Toybox/BluetoothLowEnergy.html
- Guia BLE + simulador: https://developer.garmin.com/connect-iq/articles/core-topics/Bluetooth_Low_Energy.html
- `WatchUi.DataField`: https://developer.garmin.com/connect-iq/api-docs/Toybox/WatchUi/DataField.html
- Data Fields — limitações de interação: https://developer.garmin.com/connect-iq/articles/user-experience-guidelines/Data_Fields.html
- Native Controls — apenas toque quando suportado: https://developer.garmin.com/connect-iq/articles/core-topics/Native_Controls.html
- BLE Characteristic (`requestRead`): https://developer.garmin.com/connect-iq/api-docs/Toybox/BluetoothLowEnergy/Characteristic.html
- Abbott — Libre 3 não exige scan NFC para mostrar leitura: https://www.freestyle.abbott/en-us/support/faq/system/glucose-readings-without-scanning-on-freestyle-libre-3.html
- Manifest/permissions: https://developer.garmin.com/connect-iq/articles/core-topics/Manifest_and_Permissions.html
- Regras de revisão: https://developer.garmin.com/connect-iq/articles/app-review-guidelines/Overview.html
- Submissão e exportação `.iq`: https://developer.garmin.com/connect-iq/submit-an-app

**Referências comunitárias; não substituem validação:**
- Libre 3 Kerfstok (Watch App direta): https://apps.garmin.com/en-US/apps/44d1b2ed-bb3d-4b14-a6cf-e52544207f6c
- Repositório Kerfstok genérico: https://github.com/j-kaltes/Kerfstok
- Descrição Kerfstok/Juggluco: https://www.juggluco.nl/Kerfstok/index.html
- Informação de reutilização do projeto genérico: https://www.juggluco.nl/Kerfstok/Kerfstok-source.html

**Nota de rigor:** as páginas de terceiros podem mudar. A edição direta Libre 3 e o projeto Kerfstok genérico **não devem ser tratados como o mesmo código** sem inspeção do material publicado. É preciso confirmar compatibilidade do `fenix6xpro`, permissões, disponibilidade regional do sensor e condições de utilização antes da integração real.

---

## 18. Primeira tarefa concreta a executar

> Cria um repositório de projeto Connect IQ do tipo **Data Field** para `fenix6xpro`, com UI adaptável, dados CGM simulados e estrutura de fontes para futura ligação BLE direta. Valida a compilação, o simulador e os estados de ausência/desatualização, entrega capturas e guia de instalação. Em paralelo, produz uma matriz de viabilidade para integração **direta** de CGM, usando documentação Garmin e fontes de cada fabricante. **Não substituas** o requisito de correr sem telemóvel por uma solução indireta. Dá prioridade à **consulta pontual por BLE** quando o atleta entra na página do campo: tentar ligação, mostrar a última leitura disponível, idade real e estado. Não prometer NFC ou medição nova instantânea; documentar limitação de botões em Data Field e eventual Watch App alternativa. Não declares compatibilidade com um CGM físico sem a respetiva prova de conceito.
