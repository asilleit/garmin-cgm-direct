# Plano de teste físico

## Preparação

- fēnix 6X Pro atualizado.
- Periférico BLE próprio para dados fictícios.
- Sensor real apenas com autorização do fabricante.
- Actividade Garmin nativa com campo CGM.

## Ensaios

1. Inserir o Data Field numa página de 1, 2, 4 e 6 campos.
2. Registar latência até à primeira amostra disponível.
3. Afastar e aproximar o relógio do periférico, repetindo reconexão.
4. Pausar, retomar e fechar/reabrir a atividade.
5. Exercer 30–60 minutos e medir crashes, perdas e bateria.
6. Forçar timestamp futuro, duplicado, antigo e inválido.
7. Executar sem telemóvel presente apenas depois de validar BLE direto.

## Periférico BLE próprio

Configure o periférico de teste com nome publicitário começando por `CGMTEST`.
Ative `BLE teste` nas definições do Data Field. O campo deve mostrar
`A PROCURAR SENSOR`, `A LIGAR`, `LIGADO` ou `DESLIGADO` conforme os callbacks.
Este ensaio valida apenas o transporte BLE Garmin; não valida o protocolo de
qualquer CGM real.

Nenhum ensaio clínico ou terapêutico está definido neste plano.
