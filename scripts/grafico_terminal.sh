#!/bin/bash
PORTA_LOG=$(grep -oE 'porta [0-9]+' ~/Agendamento-de-servicos/api.log 2>/dev/null | awk '{print $2}' | tail -n1)
export PORT="${PORT:-${PORTA_LOG:-3016}}"

# [FLUXO] Consome o endpoint /api/v1/dashboard (porta padrão 3016 ou variável PORT)
API_PORT="${PORT:-3016}"
DASH_JSON=$(curl -s "http://localhost:${API_PORT}/api/v1/dashboard")

# [ERRO] Valida se o endpoint respondeu corretamente
if ! echo "$DASH_JSON" | jq -e '.totais' >/dev/null 2>&1; then
  echo "[ERRO] Não foi possível ler /api/v1/dashboard na porta ${API_PORT}."
  exit 1
fi

# [TRANSF] Extrai contadores do JSON e contabiliza falhas no log
TOTAL=$(echo "$DASH_JSON" | jq '.totais.agendamentos')
CLI=$(echo "$DASH_JSON" | jq '.totais.clientes')
PEND=$(echo "$DASH_JSON" | jq '.por_status.pendente')
CONF=$(echo "$DASH_JSON" | jq '.por_status.confirmado')
CONC=$(echo "$DASH_JSON" | jq '.por_status.concluido')
CANC=$(echo "$DASH_JSON" | jq '.por_status.cancelado')
ERROS_LOG=$(grep -Ei "400|404|erro" resultado_execucao.log 2>/dev/null | wc -l)

desenhar_barra() {
  local label="$1" valor="$2" max="$3" largura=25 cheio=0 barra="" i
  [ "$max" -gt 0 ] && cheio=$(( valor * largura / max ))
  for ((i=0; i<cheio; i++)); do barra+="█"; done
  for ((i=cheio; i<largura; i++)); do barra+="░"; done
  printf "%-13s | %s (%d/%d)\n" "$label" "$barra" "$valor" "$max"
}

echo "============================================================"
echo "   DASHBOARD BIG DATA & OBSERVABILIDADE (BASH PURO)"
echo "============================================================"
echo "Clientes Ativos: $CLI  |  Total Agendamentos: $TOTAL  |  Falhas no Log: $ERROS_LOG"
echo "------------------------------------------------------------"
desenhar_barra "PENDENTES"   "$PEND" "$TOTAL"
desenhar_barra "CONFIRMADOS" "$CONF" "$TOTAL"
desenhar_barra "CONCLUIDOS"  "$CONC" "$TOTAL"
desenhar_barra "CANCELADOS"  "$CANC" "$TOTAL"
echo "============================================================"
