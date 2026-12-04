#!/bin/bash
cd ~/Agendamento-de-servicos || exit 1
PORTA_ATIVA=$(grep -oE 'porta [0-9]+' api.log 2>/dev/null | awk '{print $2}' | tail -n1)

if [ -z "$PORTA_ATIVA" ] || ! curl -sI "http://localhost:${PORTA_ATIVA}/" | grep -q "text/html"; then
  pkill -9 -u "$USER" -f "[n]ode.*server.js" 2>/dev/null || true
  PORTA_ATIVA=$(python3 -c 'import socket; s=socket.socket(); s.bind(("",0)); print(s.getsockname()[1]); s.close()')
  PORT=$PORTA_ATIVA nohup node server.js > api.log 2>&1 &
  sleep 2
fi

IP_SRV=$(hostname -I | awk '{print $1}')
echo "============================================================"
echo "  AGENDAPRO WEB — FRONT-END ONLINE (PORTA ${PORTA_ATIVA})"
echo "============================================================"
echo "  Site Agendamento   : http://${IP_SRV}:${PORTA_ATIVA}"
echo "  Site Gráficos/Admin: http://${IP_SRV}:${PORTA_ATIVA}/painel.html"
echo "============================================================"
