# Casos de teste

| ID | Caso | Resultado esperado | Estado |
|---|---|---|---|
| TC-01 | Compilar fenix6xpro | Build bem sucedido | Passou |
| TC-02 | Dados demo válidos | Valor, unidade, tendência e idade visíveis com selo DEMO | Manual pendente |
| TC-03 | Sem leitura | `SEM DADOS` e `SEM LEITURA`, nunca 0 | Manual pendente |
| TC-04 | Timestamp futuro | Amostra rejeitada | Automação pendente |
| TC-05 | Leitura com mais de 15 min | `DADOS ANTIGOS` sem aparência verde | Manual pendente |
| TC-06 | 112 mg/dL | 112 mg/dL ou 6.2 mmol/L arredondado | Unitário pendente |
| TC-07 | 180 mg/dL | 180 mg/dL ou 10.0 mmol/L | Unitário pendente |
| TC-08 | 1/2/4/6 campos | Sem truncagem | Hardware pendente |
| TC-09 | Ligação BLE real | Não testado | Bloqueado |
| TC-10 | Consulta pontual sem telemóvel | Não testada | Bloqueado |
| TC-11 | Reconexão após afastamento | Não testada | Bloqueado |
| TC-12 | NFC por encosto | Não implementado | Fora do âmbito |
| TC-13 | 112 mg/dL convertido | 6.2 mmol/L com uma casa decimal | Unitário pendente |
| TC-14 | 180 mg/dL convertido | 10.0 mmol/L com uma casa decimal | Unitário pendente |
| TC-15 | Dado antigo > 15 min | Valor oculto como `--`, estado `DADOS ANTIGOS` e idade visível | Implementado |
| TC-16 | Estado `A PROCURAR SENSOR` | Texto legível e sem valor fictício | Implementado |
| TC-17 | Estado `A AGUARDAR LEITURA` | Texto legível e sem medição instantânea fictícia | Implementado |
| TC-18 | Pipeline BLE API 3.1 | Compila, delegate registado e estados assíncronos disponíveis | Passou |
| TC-19 | Periférico `CGMTEST*` | Ligação e reconexão no relógio físico | Hardware pendente |
| TC-20 | Periférico sem dados | Estado `LIGADO` mas sem leitura nunca vira 0 | Implementar periférico pendente |
| TC-21 | Libre 3 real | Sem API pública oficial/autorização demonstrada | Bloqueado |
| TC-22 | `compute()` repetido enquanto aguarda primeira notificação | Não reinicia scan nem emparelha novamente | Compilação verificada; hardware pendente |
| TC-23 | Desativar fonte BLE de teste | Para scan, desemparelha dispositivo e apaga leitura em memória | Hardware pendente |
| TC-24 | Scan termina sem sensor | Permite nova tentativa após 5 segundos | Hardware pendente |
| TC-25 | Libre 3 Plus direto na nossa app | Requer adaptador específico; perfil SIG não basta | Bloqueado por implementação/documentação e hardware |
| TC-26 | Pacote release 0.3.1 para 13 produtos fēnix 6/7 | Todos os targets compilam | Passou: 33/33 variantes SDK |
| TC-27 | Programa para ecrã pequeno `fenix6spro` | Compila sem avisos | Passou; layout e BLE físicos pendentes |
