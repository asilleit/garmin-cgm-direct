import Toybox.Lang;

class GlucoseState {
    enum {
        SEM_DADOS,
        A_PROCURAR,
        A_LIGAR,
        LIGADO,
        DESLIGADO,
        DADOS_ANTIGOS,
        ERRO,
        A_PROCURAR_SENSOR,
        A_AGUARDAR_LEITURA
    }

    static function label(state as Number) as String {
        if (state == SEM_DADOS) { return "SEM DADOS"; }
        if (state == A_PROCURAR) { return "A PROCURAR"; }
        if (state == A_LIGAR) { return "A LIGAR"; }
        if (state == LIGADO) { return "LIGADO"; }
        if (state == DESLIGADO) { return "DESLIGADO"; }
        if (state == DADOS_ANTIGOS) { return "DADOS ANTIGOS"; }
        if (state == A_PROCURAR_SENSOR) { return "A PROCURAR SENSOR"; }
        if (state == A_AGUARDAR_LEITURA) { return "A AGUARDAR LEITURA"; }
        return "ERRO";
    }
}
