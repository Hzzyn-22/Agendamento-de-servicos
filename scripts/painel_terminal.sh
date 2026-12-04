#!/bin/bash
PORTA_LOG=$(grep -oE 'porta [0-9]+' ~/Agendamento-de-servicos/api.log 2>/dev/null | awk '{print $2}' | tail -n1)
export PORT="${PORT:-${PORTA_LOG:-3016}}"
API="http://localhost:${PORT}"
export NEWT_COLORS="root=,blue
window=,lightgray
border=black,lightgray
shadow=,black
title=blue,lightgray
textbox=black,lightgray
button=white,blue
actbutton=white,cyan
listbox=black,lightgray
actlistbox=white,blue
entry=white,blue
label=black,lightgray"

cd ~/Agendamento-de-servicos || exit 1
curl -sI "$API/" >/dev/null 2>&1 || ./scripts/abrir_site.sh >/dev/null 2>&1
command -v whiptail >/dev/null 2>&1 && command -v jq >/dev/null 2>&1 || { echo "[ERRO] Instale whiptail e jq."; exit 1; }
msg() { whiptail --title "$1" --scrolltext --msgbox "$2" 20 78; }
while true; do
  CLI_JSON=$(curl -s "$API/clientes")
  AG_JSON=$(curl -s "$API/agendamentos")
  echo "$CLI_JSON" | jq -e . >/dev/null 2>&1 || CLI_JSON="[]"
  echo "$AG_JSON" | jq -e . >/dev/null 2>&1 || AG_JSON="[]"

  T_CLI=$(echo "$CLI_JSON" | jq 'length')
  T_AG=$(echo "$AG_JSON" | jq 'length')
  N_PEND=$(echo "$AG_JSON" | jq '[.[] | select(.status=="pendente")] | length')
  N_CONF=$(echo "$AG_JSON" | jq '[.[] | select(.status=="confirmado")] | length')
  N_CONC=$(echo "$AG_JSON" | jq '[.[] | select(.status=="concluido")] | length')

  RESUMO="Clientes: $T_CLI  |  Agendamentos: $T_AG (Pend: $N_PEND | Conf: $N_CONF | Conc: $N_CONC)\n\nUse [↑/↓], [Tab] e [Enter]:"
  OP=$(whiptail --title "AGENDAPRO TUI — API REST (PORTA ${PORT:-3016})" --cancel-button "Sair" --menu "$RESUMO" 25 78 14 \
    "1" "Listar Clientes cadastrados (GET /clientes)" \
    "2" "Cadastrar Novo Cliente (POST /clientes)" \
    "3" "Listar Agendamentos (GET /agendamentos)" \
    "4" "Novo Agendamento (POST /agendamentos)" \
    "5" "Alterar Status (PATCH /agendamentos/:id)" \
    "6" "Excluir Agendamento (DELETE /agendamentos/:id)" \
    "7" "Executar Pipeline ETL -> Gerar CSV Analítico" \
    "8" "Rodar Testes Automatizados (testes.sh)" \
    "9" "Dashboard Big Data (Gráfico Bash + Logs)" \
    "10" "Resetar / Popular Banco (criar_database)" \
    "11" "Dashboard Big Data: Grafico Python (termgraph)" \
    "12" "Dashboard Big Data: /api/v1/dashboard (JSON)" \
    "13" "Tabela Cancelamento (Explicação do Cancelamento)" \
    "14" "Excluir Cliente (DELETE /clientes/:id)" \
    "0" "Encerrar painel" 3>&1 1>&2 2>&3)
  [ $? -ne 0 ] || [ "$OP" = "0" ] && clear && exit 0
  case $OP in
    1)
      TABELA=$(echo "$CLI_JSON" | jq -r '(["ID","NOME","E-MAIL","TELEFONE"] | @tsv), (.[] | [.id, .nome, .email, (.telefone // "-")] | @tsv)' | column -t -s $'\t')
      [ "$T_CLI" -eq 0 ] && TABELA="Nenhum cliente cadastrado no momento."
      msg "CLIENTES CADASTRADOS ($T_CLI)" "$TABELA"
      ;;
    3)
      TABELA=$(echo "$AG_JSON" | jq -r --argjson clis "$CLI_JSON" '($clis | map({(.id|tostring):(.nome|split(" ")[0])}) | add // {}) as $m | (["ID","CLIENTE","SERVICO","DATA","HORA","STATUS"] | @tsv), (.[] | [.id, ($m[.clienteId|tostring] // "#\(.clienteId)"), .servico, .data, .horario, .status] | @tsv)' | column -t -s $'\t')
      [ "$T_AG" -eq 0 ] && TABELA="Nenhum agendamento registrado."
      msg "AGENDAMENTOS ($T_AG)" "$TABELA"
      ;;
    2)
      N=$(whiptail --inputbox "Nome completo:" 10 60 3>&1 1>&2 2>&3) || continue
      E=$(whiptail --inputbox "E-mail:" 10 60 3>&1 1>&2 2>&3) || continue
      T=$(whiptail --inputbox "Telefone:" 10 60 3>&1 1>&2 2>&3) || continue
      R=$(curl -s -w "\n%{http_code}" -X POST "$API/clientes" -H "Content-Type: application/json" -d "$(jq -n --arg n "$N" --arg e "$E" --arg t "$T" '{nome:$n,email:$e,telefone:$t}')")
      C=$(echo "$R" | tail -n1); B=$(echo "$R" | sed '$d')
      [ "$C" -eq 201 ] || [ "$C" -eq 200 ] && msg "Sucesso ($C)" "$B" || msg "[ERRO] ($C)" "$B"
      ;;
    4)
      [ "$T_CLI" -eq 0 ] && msg "[ERRO]" "Cadastre um cliente primeiro." && continue
      ITENS=(); while IFS=$'\t' read -r i n e; do ITENS+=("$i" "$n ($e)"); done < <(echo "$CLI_JSON" | jq -r '.[]|[.id,.nome,.email]|@tsv')
      CID=$(whiptail --menu "Cliente:" 18 70 8 "${ITENS[@]}" 3>&1 1>&2 2>&3) || continue
      S=$(whiptail --inputbox "Serviço:" 10 60 3>&1 1>&2 2>&3) || continue
      D=$(whiptail --inputbox "Data:" 10 60 "$(date +%F)" 3>&1 1>&2 2>&3) || continue
      H=$(whiptail --inputbox "Hora:" 10 60 "10:00" 3>&1 1>&2 2>&3) || continue
      R=$(curl -s -w "\n%{http_code}" -X POST "$API/agendamentos" -H "Content-Type: application/json" -d "$(jq -n --arg c "$CID" --arg s "$S" --arg d "$D" --arg h "$H" '{clienteId:($c|tonumber),servico:$s,data:$d,horario:$h}')")
      C=$(echo "$R" | tail -n1); B=$(echo "$R" | sed '$d')
      [ "$C" -eq 201 ] || [ "$C" -eq 200 ] && msg "Sucesso ($C)" "$B" || msg "[ERRO] ($C)" "$B"
      ;;
    5)
      [ "$T_AG" -eq 0 ] && msg "[ERRO]" "Lista vazia." && continue
      ITENS=(); while IFS=$'\t' read -r i s d h st; do ITENS+=("$i" "$s ($d $h) [$st]"); done < <(echo "$AG_JSON" | jq -r '.[]|[.id,.servico,.data,.horario,.status]|@tsv')
      AID=$(whiptail --menu "Agendamento:" 18 70 8 "${ITENS[@]}" 3>&1 1>&2 2>&3) || continue
      ST=$(whiptail --menu "Novo status:" 15 55 4 "pendente" "Pendente" "confirmado" "Confirmado" "concluido" "Concluído" "cancelado" "Cancelado" 3>&1 1>&2 2>&3) || continue
      if [ "$ST" = "cancelado" ]; then
        MOTIVO=$(whiptail --title "Tabela Cancelamento" --inputbox "Explicação do cancelamento:" 10 65 "Cliente solicitou o cancelamento do corte" 3>&1 1>&2 2>&3) || continue
        SERV_C=$(echo "$AG_JSON" | jq -r --arg id "$AID" '.[]|select(.id==($id|tonumber))|.servico')
        DATA_C=$(echo "$AG_JSON" | jq -r --arg id "$AID" '.[]|select(.id==($id|tonumber))|.data')
        CID_C=$(echo "$AG_JSON" | jq -r --arg id "$AID" '.[]|select(.id==($id|tonumber))|.clienteId')
        CLI_C=$(echo "$CLI_JSON" | jq -r --arg cid "$CID_C" '.[]|select(.id==($cid|tonumber))|.nome // "Cliente"')
        curl -s -X POST "$API/cancelamentos" -H "Content-Type: application/json" -d "$(jq -n --arg a "$AID" --arg c "$CLI_C" --arg s "$SERV_C" --arg d "$DATA_C" --arg m "$MOTIVO" '{agendamentoId:($a|tonumber),cliente:$c,servico:$s,data:$d,motivo:$m}')" >/dev/null
      fi
      R=$(curl -s -w "\n%{http_code}" -X PATCH "$API/agendamentos/$AID" -H "Content-Type: application/json" -d "$(jq -n --arg s "$ST" '{status:$s}')")
      C=$(echo "$R" | tail -n1); B=$(echo "$R" | sed '$d')
      [ "$C" -eq 200 ] && msg "Atualizado ($C)" "$B" || msg "[ERRO] ($C)" "$B"
      ;;
    6)
      [ "$T_AG" -eq 0 ] && msg "[ERRO]" "Lista vazia." && continue
      ITENS=(); while IFS=$'\t' read -r i s d h st; do ITENS+=("$i" "$s ($d $h) [$st]"); done < <(echo "$AG_JSON" | jq -r '.[]|[.id,.servico,.data,.horario,.status]|@tsv')
      AID=$(whiptail --menu "Excluir qual?" 18 70 8 "${ITENS[@]}" 3>&1 1>&2 2>&3) || continue
      whiptail --yesno "Excluir #$AID?" 10 45 && R=$(curl -s -w "\n%{http_code}" -X DELETE "$API/agendamentos/$AID") && msg "Removido" "$(echo "$R" | sed '$d')"
      ;;
    7) msg "PIPELINE ETL" "$(./scripts/exportar_dataset.sh 2>&1)" ;;
    8) msg "TESTES" "$(./scripts/testes.sh 2>&1 | sed 's/\x1b\[[0-9;]*m//g')" ;;
    9) msg "GRÁFICO BASH & LOGS" "$(./scripts/grafico_terminal.sh 2>&1)" ;;
    10)
      OUT=$(node -e 'const fs=require("fs"),p=["./src/data/database.json","./src/database.json","./database.json"].find(fs.existsSync)||"./src/data/database.json";fs.mkdirSync(require("path").dirname(p),{recursive:true});fs.writeFileSync(p,JSON.stringify({clientes:[{id:1,nome:"Ana Silva",email:"ana@email.com",telefone:"11999991111"},{id:2,nome:"Bruno Costa",email:"bruno@email.com",telefone:"11999992222"},{id:3,nome:"Carla Mendes",email:"carla@email.com",telefone:"11999993333"}],agendamentos:[{id:1,clienteId:1,servico:"Corte",data:"2026-12-10",horario:"09:00",status:"confirmado"},{id:2,clienteId:2,servico:"Barba",data:"2026-12-10",horario:"10:30",status:"pendente"},{id:3,clienteId:3,servico:"Hidratacao",data:"2026-12-11",horario:"14:00",status:"concluido"},{id:4,clienteId:1,servico:"Corte",data:"2026-12-12",horario:"16:00",status:"cancelado"}],cancelamentos:[{id:1,agendamentoId:4,cliente:"Ana Silva",servico:"Corte",data:"2026-12-12",motivo:"Cliente teve imprevisto pessoal e solicitou o cancelamento do corte"}]},null,2));console.log("Banco populado em: "+p);' 2>&1)
      ./scripts/automacao.sh stop >/dev/null 2>&1; ./scripts/automacao.sh start >/dev/null 2>&1
      msg "BANCO REINICIALIZADO" "$OUT"
      ;;
    11) clear; ./scripts/grafico_termgraph.sh; echo ""; read -rp "Pressione [ENTER] para voltar..." ;;
    12) msg "ENDPOINT /api/v1/dashboard" "$(curl -s "$API/api/v1/dashboard" | jq . 2>&1)" ;;
    13)
      # [TRANSF] Exibe a tabela cancelamento com a explicação de cada cancelamento
      CANC_JSON=$(curl -s "$API/cancelamentos")
      echo "$CANC_JSON" | jq -e . >/dev/null 2>&1 || CANC_JSON="[]"
      T_CANC=$(echo "$CANC_JSON" | jq 'length')
      TABELA=$(echo "$CANC_JSON" | jq -r '(["ID","CLIENTE","SERVICO","DATA","EXPLICACAO DO CANCELAMENTO"] | @tsv), (.[] | [.id, .cliente, .servico, .data, .motivo] | @tsv)' | column -t -s $'\t')
      [ "$T_CANC" -eq 0 ] && TABELA="Nenhum cancelamento registrado na tabela."
      msg "TABELA CANCELAMENTO ($T_CANC)" "$TABELA"
      ;;
    14)
      # [FLUXO] Lista clientes dinamicamente e remove o selecionado via DELETE
      [ "$T_CLI" -eq 0 ] && msg "[ERRO]" "Nenhum cliente cadastrado." && continue
      ITENS=(); while IFS=$'\t' read -r i n e; do ITENS+=("$i" "$n ($e)"); done < <(echo "$CLI_JSON" | jq -r '.[]|[.id,.nome,.email]|@tsv')
      CID=$(whiptail --title "Excluir Cliente" --menu "Selecione o cliente para remover:" 18 74 8 "${ITENS[@]}" 3>&1 1>&2 2>&3) || continue
      if whiptail --title "Confirmar Exclusão" --yesno "Deseja realmente excluir o cliente #$CID?" 10 55; then
        R=$(curl -s -w "\n%{http_code}" -X DELETE "$API/clientes/$CID")
        C=$(echo "$R" | tail -n1); B=$(echo "$R" | sed '$d')
        [ "$C" -eq 200 ] && msg "Cliente Excluído (HTTP $C)" "$B" || msg "[ERRO] Falha ao Excluir (HTTP $C)" "$B"
      fi
      ;;
  esac
done
