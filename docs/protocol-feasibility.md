# Matriz de viabilidade do protocolo

**Estado geral:** não demonstrado. Não há CGM real identificado e testado.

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

(Atualização 2026-12-15) A Abbott não publica API pública nem portal de programadores.
O acesso a dados Libre faz-se por acordo direto com a Abbott, parceiros nomeados
(ex.: integrações AID autorizadas) ou LibreView/aggregators. Via autorizada: contactar a
Abbott e pedir documentação/licença para ligação BLE direta. Entretanto o teste real usa
o perfil padrão CGM 0x181F (ver `real-ble-test.md`).

O FreeStyle Libre 3 não possui atualmente uma API BLE pública oficial para
terceiros documentada pelo fabricante neste âmbito. A edição direta comunitária
do Kerfstok prova que existe um caso independente, mas não fornece autorização,
licença ou garantia automática de uso no `fenix6xpro`. Implementações públicas
de terceiros dependem de reversão de protocolo e autenticação sensível; não serão
copiadas para este repositório sem autorização e especificação formal.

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
