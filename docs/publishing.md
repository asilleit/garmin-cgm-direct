# Preparação de publicação

A publicação fica bloqueada até existir:

1. Sensor real identificado, autorizado e testado.
2. Demonstração física no fēnix 6X Pro sem telemóvel.
3. Evidência de estabilidade, bateria e privacidade.
4. Política de privacidade e descrição factual das limitações.
5. Revisão dos termos do fabricante e enquadramento regulatório.
6. `.iq` gerado para o dispositivo efetivamente suportado.

Não prometer aprovação da Garmin ou compatibilidade clínica.

## Checklist de submissão

- [x] Aplicação identificada como `datafield`.
- [x] Compilação para `fenix6xpro`.
- [x] Manifesto inclui API mínima 3.1 e permissão BLE.
- [x] Artefacto `.prg` gerado.
- [x] Artefacto `.iq` gerado.
- [ ] Teste do `.prg` no relógio físico.
- [ ] Capturas reais do campo completo, meio campo e campo pequeno.
- [ ] Evidência sem telemóvel com CGM autorizado.
- [ ] Recolha de latência, reconexão e bateria.
- [ ] Política de privacidade publicada.
- [ ] Nome, descrição e limitações aprovados.
- [ ] Revisão jurídica/regulatória concluída.
- [ ] Termos do CGM e autorização de integração confirmados.

## Exportar

Executar `build.cmd`. O build gera os artefactos em `bin/`.
Submeter apenas a versão `.iq` e selecionar precisamente os dispositivos testados.
