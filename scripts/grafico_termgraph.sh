#!/bin/bash
PORTA_LOG=$(grep -oE 'porta [0-9]+' ~/Agendamento-de-servicos/api.log 2>/dev/null | awk '{print $2}' | tail -n1)
export PORT="${PORT:-${PORTA_LOG:-3016}}"
export PATH="$HOME/.local/bin:$PATH"

# [FLUXO] Consome o endpoint /api/v1/dashboard (porta 3016 ou PORT)
API_PORT="${PORT:-3016}"
DASH_JSON=$(curl -s "http://localhost:${API_PORT}/api/v1/dashboard")

# [ERRO] Valida se a API respondeu com JSON válido
if ! echo "$DASH_JSON" | jq -e '.totais' >/dev/null 2>&1; then
  echo -e "\e[1;31m[ERRO] Falha ao ler /api/v1/dashboard na porta ${API_PORT}.\e[0m"
  exit 1
fi

# [ERRO] Verifica se o termgraph está instalado no Python
CMD_TG="termgraph"
command -v termgraph >/dev/null 2>&1 || CMD_TG="python3 -m termgraph"

# [TRANSF] Monta matriz .dat para colorir cada status (Amarelo, Ciano, Verde, Vermelho)
TMP_DAT="/tmp/dashboard_tg_${USER}.dat"
P=$(echo "$DASH_JSON" | jq '.por_status.pendente')
C=$(echo "$DASH_JSON" | jq '.por_status.confirmado')
O=$(echo "$DASH_JSON" | jq '.por_status.concluido')
X=$(echo "$DASH_JSON" | jq '.por_status.cancelado')
printf "Pendentes %s 0 0 0\nConfirmados 0 %s 0 0\nConcluidos 0 0 %s 0\nCancelados 0 0 0 %s\n" "$P" "$C" "$O" "$X" > "$TMP_DAT"

echo -e "\e[1;36m=== DASHBOARD BIG DATA — PYTHON TERMGRAPH (PORTA $API_PORT) ===\e[0m"
$CMD_TG "$TMP_DAT" --width 30 --stacked --color yellow cyan green red
rm -f "$TMP_DAT"
