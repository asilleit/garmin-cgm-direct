# Configuração e simulador

1. Instalar Garmin Connect IQ SDK Manager e Java 17.
2. Gerar uma chave de desenvolvimento no VS Code com Monkey C.
3. Copiar a chave para `tools\developer_key` ou confirmar a chave existente.
4. Executar `build.cmd`.
5. Abrir o simulador `fenix6xpro`.
6. Carregar `bin\Garmin-CGM-Direct-fenix6xpro.prg`.

Capturas devem ser guardadas sem dados reais e identificadas como DEMO.

O simulador mostra valores fictícios que mudam de forma determinística a cada
30 segundos, mas não confirma BLE real.
