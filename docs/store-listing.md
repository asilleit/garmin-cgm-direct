# Texto preparatório da Connect IQ Store

## Nome

Garmin CGM Direct

## Resumo curto

Campo de glicose para atividade Garmin, com visualização suplementar de leituras
simuladas ou, após validação autorizada, leituras recebidas diretamente por BLE.

## Descrição

Garmin CGM Direct é um Data Field para atividades nativas do Garmin. Pode mostrar
glicose em mg/dL ou mmol/L, tendência validada, idade da medição e estado da
ligação. A versão atual utiliza dados DEMO e não comunica com um CGM real.

O NFC não é utilizado. Qualquer integração BLE futura só será suportada depois
de identificar um modelo autorizado, validar o protocolo e testar o dispositivo
físico. O valor mostrado pode ser uma leitura armazenada pelo sensor e não é
garantidamente uma medição instantânea.

Esta aplicação não substitui a aplicação oficial do CGM, alarmes certificados,
consentimento terapêutico ou confirmação pelo método recomendado pelo
fabricante. Não calcula insulina, dose, alimentação ou recomendações clínicas.

## Dispositivos

Inicialmente apenas fēnix 6X Pro (`fenix6xpro`), até validação de outros
modelos.

## Privacidade

O protótipo não envia dados para internet ou cloud. Valores reais ou
identificadores não devem ser incluídos em logs, screenshots ou relatórios
públicos.
