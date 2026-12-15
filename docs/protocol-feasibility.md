# Matriz de viabilidade do protocolo

**Estado geral:** sensor pretendido identificado como Abbott FreeStyle Libre 3 Plus.
Ligação na nossa app não implementada nem testada. Sensor e relógio não disponíveis
para validação física.

| Elemento | Estado | Evidência necessária |
|---|---|---|
| API BLE em Data Field no fenix6xpro | Confirmada na especificação, não validada em hardware | Compilação, teste no relógio e documentação Garmin |
| Serviço/UUID GATT autorizado | Bloqueado | Documentação do fabricante para o modelo exato |
| Emparelhamento sem telemóvel | Bloqueado | Manual de configuração e teste físico |
| `requestRead()` vs notificações | Não determinado | Especificação do protocolo autorizado |
| NFC público no Connect IQ | Não disponível | Fora do âmbito |
| Libre 3 Kerfstok Watch App | Referência comunitária | A edição direta não foi verificada como Data Field |
| Dexcom G7 | Não demonstrado | Documentação oficial e autorização |
| Outro periférico de teste | Planeado | GATT próprio com dados fictícios |

## Estado Libre 3

### Verificação Libre 3 Plus em 15/12/2026

- A [documentação do autor](https://www.juggluco.nl/Jugglucohelp/kerfstok.html?lang=en)
  declara explicitamente que **Libre 3 Kerfstok** comunica diretamente com Libre 3
  e Libre 3 Plus. Após configuração no Juggluco, selecionar a ligação do sensor
  pelo relógio permite dispensar o telemóvel durante a utilização.
- A [edição direta na loja](https://apps.garmin.com/apps/44d1b2ed-bb3d-4b14-a6cf-e52544207f6c)
  é uma Watch App, não um Data Field. A compatibilidade dessa edição com
  `fenix6xpro` foi confirmada na lista de dispositivos da loja em 15/12/2026.
- A [página de código do autor](https://www.juggluco.nl/Kerfstok/Kerfstok-source.html)
  permite modificar o código e aponta para
  [j-kaltes/Kerfstok](https://github.com/j-kaltes/Kerfstok).
  Na verificação, o repositório tinha apenas a branch `primary`, commit
  `fce9af3992c6ef507260ab7d1e764db09229c022`, atualizado em 04/07/2026.
  O README descreve sensor -> Juggluco -> relógio; a árvore pública não apresenta
  uma implementação identificável da edição direta lançada em setembro.
  A permissão de modificar essa versão não demonstra acesso ao código direto.
- Não foi localizado um protocolo oficial público ou código da edição direta
  suficiente para implementar o adaptador Libre 3 Plus. O perfil SIG `0x181F`
  existente na nossa app é de teste e **não prova compatibilidade com Libre**.

Próximo requisito concreto: obter do autor o código/documentação da edição direta
e as condições de reutilização/distribuição; em alternativa obter documentação da Abbott. Não foram enviados
contactos nem pedidos em nome do utilizador.

### Alternativa existente confirmada na loja

Em 15/12/2026 foi consultada a descrição completa e o separador
**Compatible Devices** da edição direta na Connect IQ Store:

- A lista inclui explicitamente fēnix 6X Pro, 6X Sapphire e 6X Pro Solar.
- A secção **Getting started** menciona Libre 3 e Libre 3 PLUS.
- É necessária configuração inicial com Juggluco: receber primeiro leituras do
  sensor no telemóvel, estabelecer comunicação com Libre 3 Kerfstok no relógio
  e selecionar **watch** em **Direct sensor connection (Libre3)**.
- Depois de autenticada a ligação, a app anuncia receção direta sensor -> relógio,
  sem levar o telemóvel durante a atividade.
- A Watch App dispõe de gravação de atividades própria. Não é um campo de dados
  instalado numa atividade nativa Garmin.
- A app declara armazenamento de cerca de 12 horas de leituras por minuto no
  relógio e sincronização posterior com Juggluco; não lê o histórico do sensor.
- Uma mudança de recetor pode afetar a receção na app oficial e os alarmes.
  Antes de testar, seguir as instruções do autor e manter a monitorização
  recomendada pelo fabricante/profissional de saúde.

Isto confirma uma alternativa de terceiros para testar, não aprovação da Abbott,
validação física por este projeto ou disponibilidade do código direto para a
nossa app. Não foi instalado software nem alterada a configuração de sensores.
As instruções completas estão na
[página oficial da loja](https://apps.garmin.com/apps/44d1b2ed-bb3d-4b14-a6cf-e52544207f6c).

### Utilização pretendida

- Durante uma atividade: receber notificações BLE continuamente, apresentar a
  última leitura e registar o tempo de atividade de receção.
- Consulta quando desejada: abrir o ecrã para ver a última leitura e a sua idade;
  isto não ordena ao sensor uma nova medição instantânea.
- Consulta fora das atividades ou botão de ligação/desligação no relógio:
  requer uma Watch App adicional e avaliação do ciclo de vida. O Data Field atual
  não oferece funcionamento contínuo 24 horas nem um botão de leitura.
- Antes de qualquer teste direto, confirmar se a troca de recetor interfere com
  a app oficial e com os alarmes. Não substituir monitorização clínica.

(Atualização 2026-12-15) A Abbott não publica API pública nem portal de programadores.
O acesso a dados Libre faz-se por acordo direto com a Abbott, parceiros nomeados
(ex.: integrações AID autorizadas) ou LibreView/aggregators. Via autorizada: contactar a
Abbott e pedir documentação/licença para ligação BLE direta. Entretanto o teste real usa
o perfil padrão CGM 0x181F (ver `real-ble-test.md`).

Não foi encontrada uma API BLE pública oficial do fabricante neste âmbito.
A edição direta comunitária documenta uma solução independente, mas não fornece
automaticamente o seu código, condições de reutilização ou garantia de uso no
`fenix6xpro`. Qualquer integração de terceiros exige verificar a implementação,
as condições de utilização e a segurança, sem copiar chaves nem contornar
controlos de acesso.

## Critério de recomendação

Só um CGM com documentação autorizada, ligação sem telemóvel após configuração
e teste físico no `fenix6xpro` deve avançar para implementação comercial.
O periférico BLE próprio valida o pipeline técnico, mas não valida autorização,
protocolo ou mecanismo de um sensor médico real.

## Consulta pontual

A entrada ou retoma do campo poderá solicitar ligação/reconexão BLE. Não é
garantida uma medição instantânea: o valor pode ser a última medição armazenada
no sensor. O tempo até à primeira leitura só deve ser anunciado após ensaio
físico. O utilizador não recebe um botão dentro do Data Field; uma ação física
explícita exigiria uma Watch App separada.
