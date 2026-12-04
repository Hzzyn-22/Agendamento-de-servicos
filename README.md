# 📅 Sistema de Agendamento de Serviços — API RESTful, Portal Web & CLI

![Node.js](https://img.shields.io/badge/Node.js-18%2B-339933?style=for-the-badge&logo=node.js&logoColor=white)
![Express](https://img.shields.io/badge/Express-5.x-000000?style=for-the-badge&logo=express&logoColor=white)
![Front-End](https://img.shields.io/badge/Web%20Portal-HTML5%20%7C%20Chart.js-2563EB?style=for-the-badge&logo=html5&logoColor=white)
![Persistência](https://img.shields.io/badge/Persistência-JSON%20Storage-F7DF1E?style=for-the-badge&logo=json&logoColor=black)
![Shell Script](https://img.shields.io/badge/CLI%20%26%20TUI-Bash%20%7C%20whiptail%20%7C%20jq-4EAA25?style=for-the-badge&logo=gnubash&logoColor=white)
![Instituição](https://img.shields.io/badge/SENAI%20Mauá-Jairo%20Cândido-E30613?style=for-the-badge)

Sistema completo para o gerenciamento integrado de **clientes**, **agendamentos de serviços** e **histórico de cancelamentos**, composto por uma **API RESTful em Node.js + Express**, um **Portal Web com Painel Analytics em tempo real**, um **Painel Interativo TUI no terminal (`whiptail`)** e uma **suíte automatizada de testes e validação HTTP em Shell Script**.

Projeto Integrador desenvolvido para a disciplina de **Programação Back-End 1** do curso Técnico em Desenvolvimento de Sistemas — **SENAI Mauá - Jairo Cândido**.

---

## 📑 Sumário

- [Visão Geral](#-visão-geral)
- [Evoluções Implementadas (Além do Anteprojeto ABNT)](#-evoluções-implementadas-além-do-anteprojeto-abnt)
- [Recursos Principais](#-recursos-principais)
- [Tecnologias Utilizadas](#-tecnologias-utilizadas)
- [Estrutura do Projeto](#-estrutura-do-projeto)
- [Instalação e Execução](#-instalação-e-execução)
- [Interfaces Web, Painel Interativo e Testes](#-interfaces-web-painel-interativo-e-testes)
  - [1. Inicialização Unificada (Web + Terminal TUI)](#1-inicialização-unificada-web--terminal-tui)
  - [2. Portal Web e Painel Analytics (`/painel.html`)](#2-portal-web-e-painel-analytics-painelhtml)
  - [3. Painel Interativo no Terminal (`iniciar` / `painel_terminal.sh`)](#3-painel-interativo-no-terminal-iniciar--painel_terminalsh)
  - [4. Menu de Validação de Status e Erros HTTP (`erros`)](#4-menu-de-validação-de-status-e-erros-http-erros)
  - [5. Suíte de Testes Automatizados e Auditoria](#5-suíte-de-testes-automatizados-e-auditoria)
  - [6. Configuração dos Atalhos `iniciar` e `erros`](#6-como-ativar-os-atalhos-iniciar-e-erros-no-terminal)
- [Documentação da API](#-documentação-da-api)
  - [Endpoints de Clientes (`/clientes`)](#endpoints-de-clientes-clientes)
  - [Endpoints de Agendamentos (`/agendamentos`)](#endpoints-de-agendamentos-agendamentos)
  - [Endpoints de Cancelamentos (`/cancelamentos`)](#endpoints-de-cancelamentos-cancelamentos)
  - [Endpoint de Métricas (`/api/v1/dashboard`)](#endpoint-de-métricas-apiv1dashboard)
  - [Filtros por Query Parameters](#filtros-por-query-parameters)
  - [Códigos de Status HTTP](#códigos-de-status-http)
- [Gerenciamento de Processos no Linux](#-gerenciamento-de-processos-no-linux)
- [Autores e Créditos](#-autores-e-créditos)

---

## 🎯 Visão Geral

O sistema oferece uma solução ponta a ponta para cadastro de clientes, controle de agendamentos, alteração dinâmica de status, justificativas de cancelamento e análise visual de indicadores. A aplicação segue os princípios da arquitetura **RESTful**, opera por padrão na porta `3016` (ou porta dinâmica configurada via variável `PORT` em ambientes compartilhados) e utiliza **persistência local em arquivo JSON** (`src/data/database.json`), garantindo que todos os registros permaneçam salvos entre reinicializações do servidor.

---

## 🚀 Evoluções Implementadas (Além do Anteprojeto ABNT)

Partindo da especificação base planejada para a disciplina, a versão final do projeto incorporou melhorias estruturais e funcionais:

- **Persistência Física em JSON (`database.json`):** Substituição do armazenamento volátil em memória por leitura e escrita persistente em disco.
- **Entidade e Rotas de Cancelamentos (`/cancelamentos`):** Registro histórico de cancelamentos com justificativas pré-selecionadas, sincronizado tanto no agendamento (`motivoCancelamento`) quanto na coleção dedicada de cancelamentos.
- **Portal Web Completo (`public/`):** Interface de agendamento para clientes (`index.html`) e dashboard administrativo (`painel.html`) com KPIs, gráficos dinâmicos e modal interativo para registro de motivos de cancelamento.
- **Painel TUI no Terminal (`whiptail`):** Interface gráfica em modo texto (`scripts/painel_terminal.sh`) sincronizada com a API para gerenciar clientes, agendamentos, tabela de cancelamentos e auditoria sem digitar comandos `cURL`.

---

## ✨ Recursos Principais

- **CRUD Completo (`GET`, `POST`, `PUT`, `PATCH`, `DELETE`):** Operações completas e parciais para `Clientes`, `Agendamentos` e `Cancelamentos`.
- **Persistência em Arquivo JSON:** Leitura e gravação automática em `src/data/database.json` via módulo nativo `fs`.
- **Dashboard Web Analytics (`/painel.html`):**
  - Cartões de KPIs em tempo real (Total de Clientes, Agendamentos, Pendentes, Confirmados, Concluídos e Cancelados).
  - Gráficos interativos de distribuição por status, volume por serviço e **Ranking de Motivos de Cancelamento**.
  - Tabela interativa de agendamentos com troca rápida de status e modal de motivos pré-selecionados ao cancelar.
- **Validação Rigorosa e Integridade Referencial:**
  - Obrigatoriedade e formato válido de e-mail, além de bloqueio de e-mails duplicados.
  - Validação de datas no padrão `AAAA-MM-DD` e horários no formato `HH:mm` (24h).
  - Bloqueio de agendamentos para clientes inexistentes e impedimento de exclusão de clientes que possuam agendamentos ativos.
  - Controle de status permitidos: `pendente`, `confirmado`, `concluido` e `cancelado`.
- **Filtros Dinâmicos via Query Parameters:** Consultas combinadas ou individuais por `nome`, `email`, `status`, `data` e `clienteId`.
- **Painel Interativo TUI/CLI (`iniciar`):** Menu interativo no terminal com tabelas formatadas (incluindo `TABELA CANCELAMENTO`).
- **Menu de Testes de Status e Erros HTTP (`erros`):** Ferramenta interativa para demonstrar respostas `200 OK`, `201 Created`, `400 Bad Request` e `404 Not Found` em tempo real.

---

## 🛠 Tecnologias Utilizadas

- **Back-End & Servidor:** Node.js (v18+), Express (`^5.x`), CORS nativo
- **Front-End Web:** HTML5, CSS3, JavaScript (Fetch API) e Chart.js
- **Persistência de Dados:** Arquivo JSON local (`fs` / `src/data/database.json`)
- **Automação, TUI/CLI e Testes:** Shell Script (Bash), `whiptail`, `cURL` e `jq`
- **Ambiente Operacional de Referência:** Linux Debian
- **Controle de Versão:** Git & GitHub

---

## 📂 Estrutura do Projeto

```plaintext
Agendamento-de-servicos/
├── public/
│   ├── index.html                  # Portal web público para realização de agendamentos
│   └── painel.html                 # Painel administrativo web com KPIs, gráficos e modal de cancelamento
├── scripts/
│   ├── abrir_site.sh               # Inicia o servidor Node em segundo plano e exibe os links ativos
│   ├── painel_terminal.sh          # Painel interativo TUI (whiptail) sincronizado com a API
│   ├── automacao.sh                # Controle da API em segundo plano (start | stop | status)
│   ├── consultar_agendamentos.sh   # Relatório formatado de agendamentos no terminal
│   ├── painel.sh                   # Painel interativo numérico em CLI
│   ├── testar-menu.sh              # Menu interativo de códigos HTTP e erros (atalho: erros)
│   ├── testes.sh                   # Script de testes de integração
│   └── testes_automacao.sh         # Suíte completa de testes (inclui PUT e PATCH) com log
├── src/
│   ├── controllers/
│   │   ├── agendamentosController.js  # Regras de negócio e validações de Agendamentos
│   │   └── clientesController.js      # Regras de negócio e validações de Clientes
│   ├── data/
│   │   ├── database.js                # Módulo de leitura e escrita no arquivo JSON
│   │   └── database.json              # Banco de dados local persistente
│   └── routes/
│       ├── agendamentos.js            # Rotas REST de /agendamentos
│       └── clientes.js                # Rotas REST de /clientes
├── .gitignore
├── api.log                            # Log de saída do servidor em segundo plano
├── api.pid                            # PID do processo ativo da API
├── package.json
├── package-lock.json
├── README.md
├── resultado_execucao.log             # Relatório de auditoria gerado pelos testes
└── server.js                          # Servidor Express, middlewares, rotas REST e arquivos estáticos
```

---

## 🚀 Instalação e Execução

### Pré-requisitos

- **Node.js** (versão 18.x ou superior) e **NPM**
- **Bash Terminal** (Linux, macOS ou Git Bash)
- **`curl`, `jq` e `whiptail`** (necessários para os painéis interativos e scripts de teste)

Para instalar `curl`, `jq` e `whiptail` no Linux Debian/Ubuntu:
```bash
sudo apt update && sudo apt install -y curl jq whiptail
```

### Passo a Passo

1. **Clonar o repositório:**
   ```bash
   git clone [https://github.com/Hzzyn-22/Agendamento-de-servicos.git](https://github.com/Hzzyn-22/Agendamento-de-servicos.git)
   cd Agendamento-de-servicos
   ```

2. **Instalar as dependências:**
   ```bash
   npm install
   ```

3. **Conceder permissão de execução aos scripts:**
   ```bash
   chmod +x scripts/*.sh
   ```

4. **Iniciar o sistema completo (Servidor Web + Painel Terminal):**
   ```bash
   ./scripts/abrir_site.sh && ./scripts/painel_terminal.sh
   ```
   *(Ou para rodar apenas o servidor na porta padrão `3016`: `npm start`)*

---

## 🧪 Interfaces Web, Painel Interativo e Testes

### 1. Inicialização Unificada (Web + Terminal TUI)

Para subir o servidor em segundo plano na porta disponível, exibir as URLs de acesso no navegador e abrir imediatamente o painel administrativo no terminal:

```bash
cd ~/Agendamento-de-servicos && ./scripts/abrir_site.sh && ./scripts/painel_terminal.sh
```

---

### 2. Portal Web e Painel Analytics (`/painel.html`)

Ao executar `./scripts/abrir_site.sh`, o terminal exibirá os endereços ativos da sessão:
- **Site de Agendamento:** `http://<IP_OU_LOCALHOST>:<PORTA>/`
- **Painel Administrativo & Gráficos:** `http://<IP_OU_LOCALHOST>:<PORTA>/painel.html`

No **Painel Administrativo**, o operador pode:
- Acompanhar indicadores (KPIs) e gráficos atualizados automaticamente.
- Alterar o status de qualquer agendamento para **Pendente**, **Confirmado**, **Concluído** ou **Cancelar**.
- Ao clicar em **Cancelar**, selecionar um motivo pré-definido no modal, que atualiza simultaneamente o agendamento (`PATCH /agendamentos/:id`), grava o histórico (`POST /cancelamentos`), atualiza o gráfico **Ranking de Motivos de Cancelamento** e alimenta a tabela de cancelamentos no terminal.

---

### 3. Painel Interativo no Terminal (`iniciar` / `painel_terminal.sh`)

Interface visual em modo texto (`whiptail`) que consome a API via `cURL` e `jq` em tempo real:

```bash
# Executando pelo atalho configurado
iniciar

# Ou executando diretamente pelo script
./scripts/painel_terminal.sh
```

Permite cadastrar clientes, criar agendamentos, alterar status, visualizar tabelas formatadas (incluindo a **`TABELA CANCELAMENTO`** com os motivos registrados via web ou terminal) e rodar auditorias.

---

### 4. Menu de Validação de Status e Erros HTTP (`erros`)

Executa um menu interativo (`scripts/testar-menu.sh`) projetado para testar individualmente ou em lote os principais retornos de sucesso e erro da API (`201 Created`, `200 OK`, `400 Bad Request` e `404 Not Found`), exibindo o comando `cURL`, o cabeçalho HTTP e o JSON formatado:

```bash
# Executando pelo atalho configurado
erros

# Ou executando diretamente pelo script
./scripts/testar-menu.sh
```

```text
====================================================
       TESTE DOS REQUISITOS DO ITEM 1 (API)
====================================================
 1) [201 Created]     Cadastrar (POST)
 2) [200 OK]          Query Params (?status=pendente)
 3) [200 OK]          Atualizar e Excluir (PATCH/DELETE)
 4) [400 Bad Request] Erro de validação de payload
 5) [404 Not Found]   Erro de ID não encontrado
 6) [TODOS]           Executar os 5 testes acima
 0) Sair
====================================================
```

---

### 5. Suíte de Testes Automatizados e Auditoria

Roda todos os fluxos de CRUD, filtros e validações de erro de ponta a ponta, salvando o relatório detalhado (`APROVADO` / `REPROVADO`) em `resultado_execucao.log`:

```bash
./scripts/testes_automacao.sh
cat resultado_execucao.log
```

---

### 6. Como ativar os atalhos `iniciar` e `erros` no terminal

Para utilizar os comandos curtos `iniciar` e `erros` de qualquer diretório no Linux, adicione os aliases ao seu `~/.bashrc`:

```bash
echo "alias iniciar='cd $(pwd) && ./scripts/abrir_site.sh && ./scripts/painel_terminal.sh'" >> ~/.bashrc
echo "alias erros='$(pwd)/scripts/testar-menu.sh'" >> ~/.bashrc
source ~/.bashrc
```

---

## 📡 Documentação da API

### Endpoints de Clientes (`/clientes`)

| Método | Endpoint | Descrição | Resposta HTTP |
| :--- | :--- | :--- | :--- |
| `GET` | `/clientes` | Lista todos os clientes (suporta `?nome=` e `?email=`) | `200 OK` |
| `GET` | `/clientes/:id` | Busca um cliente específico pelo ID | `200 OK` / `404 Not Found` |
| `POST` | `/clientes` | Cadastra um novo cliente (valida e-mail único) | `201 Created` / `400 Bad Request` |
| `PUT` | `/clientes/:id` | Atualiza todos os dados de um cliente | `200 OK` / `400` / `404` |
| `PATCH` | `/clientes/:id` | Atualiza parcialmente os dados de um cliente | `200 OK` / `400` / `404` |
| `DELETE` | `/clientes/:id` | Remove um cliente (bloqueado se houver agendamentos) | `200 OK` / `400` / `404` |

#### Exemplo de Payload — Cadastro de Cliente (`POST /clientes`)
```json
{
  "nome": "João Silva",
  "email": "joao.silva@email.com",
  "telefone": "(11) 98765-4321"
}
```

---

### Endpoints de Agendamentos (`/agendamentos`)

| Método | Endpoint | Descrição | Resposta HTTP |
| :--- | :--- | :--- | :--- |
| `GET` | `/agendamentos` | Lista agendamentos (suporta filtros por query params) | `200 OK` / `400 Bad Request` |
| `GET` | `/agendamentos/:id` | Busca um agendamento específico pelo ID | `200 OK` / `404 Not Found` |
| `POST` | `/agendamentos` | Cria um novo agendamento (status inicial: `pendente`) | `201 Created` / `400 Bad Request` |
| `PUT` | `/agendamentos/:id` | Atualiza os dados ou status de um agendamento | `200 OK` / `400` / `404` |
| `PATCH` | `/agendamentos/:id` | Atualiza parcialmente status, horário ou `motivoCancelamento` | `200 OK` / `400` / `404` |
| `DELETE` | `/agendamentos/:id` | Exclui um agendamento do sistema | `200 OK` / `404 Not Found` |

#### Exemplo de Payload — Cadastro de Agendamento (`POST /agendamentos`)
```json
{
  "clienteId": 1,
  "servico": "Corte de cabelo",
  "data": "2026-11-10",
  "horario": "14:30"
}
```

#### Exemplo de Payload — Cancelamento com Justificativa (`PATCH /agendamentos/:id`)
```json
{
  "status": "cancelado",
  "motivoCancelamento": "Imprevisto pessoal / conflito de horário"
}
```

---

### Endpoints de Cancelamentos (`/cancelamentos`)

| Método | Endpoint | Descrição | Resposta HTTP |
| :--- | :--- | :--- | :--- |
| `GET` | `/cancelamentos` | Lista o histórico completo de cancelamentos e motivos | `200 OK` |
| `POST` | `/cancelamentos` | Registra um cancelamento com justificativa pré-selecionada | `201 Created` |

#### Exemplo de Payload — Registro de Cancelamento (`POST /cancelamentos`)
```json
{
  "agendamentoId": 5,
  "cliente": "Maria Oliveira",
  "servico": "Manutenção Preventiva",
  "data": "2026-12-04",
  "motivo": "Imprevisto pessoal / conflito de horário"
}
```

---

### Endpoint de Métricas (`/api/v1/dashboard`)

| Método | Endpoint | Descrição | Resposta HTTP |
| :--- | :--- | :--- | :--- |
| `GET` | `/api/v1/dashboard` | Retorna totais de clientes, agendamentos e contagem agrupada por status | `200 OK` |

---

### Filtros por Query Parameters

- **Clientes por Nome:** `GET /clientes?nome=Luis`
- **Clientes por E-mail:** `GET /clientes?email=luis.teste@email.com`
- **Agendamentos por Status:** `GET /agendamentos?status=pendente`
- **Agendamentos por Data:** `GET /agendamentos?data=2026-11-10`
- **Agendamentos por Cliente:** `GET /agendamentos?clienteId=1`
- **Filtro Combinado:** `GET /agendamentos?status=pendente&data=2026-11-10`

---

### Códigos de Status HTTP

| Código | Status | Significado na API |
| :--- | :--- | :--- |
| `200` | **OK** | Consulta, atualização (`PUT`/`PATCH`) ou exclusão (`DELETE`) concluída com sucesso |
| `201` | **Created** | Novo cliente, agendamento ou registro de cancelamento criado com sucesso (`POST`) |
| `204` | **No Content** | Requisição processada com sucesso sem corpo de resposta (padrão REST) |
| `400` | **Bad Request** | Campos obrigatórios ausentes, formato inválido, JSON malformado, e-mail duplicado ou cliente com agendamentos vinculados |
| `404` | **Not Found** | Cliente, agendamento ou rota não encontrada |
| `500` | **Internal Server Error** | Falha inesperada no servidor |

---

## ⚙️ Gerenciamento de Processos no Linux

O projeto possui scripts dedicados para controlar a execução da API em segundo plano no Linux Debian, gerenciando automaticamente os arquivos `api.pid` e `api.log`:

- **Iniciar a API web e exibir links ativos:**
  ```bash
  ./scripts/abrir_site.sh
  ```

- **Iniciar / Verificar / Parar via daemon (`automacao.sh`):**
  ```bash
  ./scripts/automacao.sh start
  ./scripts/automacao.sh status
  ./scripts/automacao.sh stop
  ```

- **Comandos manuais alternativos:**
  ```bash
  ps aux | grep node   # Localizar o PID manualmente
  kill <PID>           # Encerramento gracioso
  kill -9 <PID>        # Encerramento forçado
  ```

---

## 👥 Autores e Créditos

Desenvolvido por:
- **Henzo Marcos Caetano Lopes**
- **Jean Lucas Martins Silva**
- **Luis Henrique de Souza Torres**

**Orientador:** Prof. Irineu Moura Caldeira  
**Instituição:** SENAI Mauá - Jairo Cândido  
**Curso:** Técnico em Desenvolvimento de Sistemas — Programação Back-End 1  
**Ano:** 2026
