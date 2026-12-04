const express = require('express');
const fs = require('fs');
const path = require('path');

const app = express();
const PORT = process.env.PORT || 3016;

app.use((req, res, next) => { res.header('Access-Control-Allow-Origin', '*'); res.header('Access-Control-Allow-Methods', 'GET,POST,PATCH,DELETE,OPTIONS'); res.header('Access-Control-Allow-Headers', 'Content-Type'); if (req.method === 'OPTIONS') return res.sendStatus(200); next(); });
app.use(express.json());
app.use(express.static(path.join(__dirname, 'public')));

function getDbPath() {
  return ['./src/data/database.json', './src/database.json', './database.json'].find(fs.existsSync) || './src/data/database.json';
}

function lerBanco() {
  const p = getDbPath();
  if (!fs.existsSync(p)) {
    fs.mkdirSync(path.dirname(p), { recursive: true });
    fs.writeFileSync(p, JSON.stringify({ clientes: [], agendamentos: [], cancelamentos: [] }, null, 2));
  }
  return JSON.parse(fs.readFileSync(p, 'utf8'));
}

function salvarBanco(db) {
  fs.writeFileSync(getDbPath(), JSON.stringify(db, null, 2));
}

app.get('/clientes', (req, res) => {
  res.json(lerBanco().clientes || []);
});

app.post('/clientes', (req, res) => {
  const db = lerBanco();
  db.clientes = db.clientes || [];
  const novo = { id: db.clientes.length ? Math.max(...db.clientes.map(c => Number(c.id))) + 1 : 1, ...req.body };
  db.clientes.push(novo);
  salvarBanco(db);
  res.status(201).json(novo);
});

app.delete('/clientes/:id', (req, res) => {
  const db = lerBanco();
  const id = Number(req.params.id);
  const idx = (db.clientes || []).findIndex(c => Number(c.id) === id);
  if (idx === -1) return res.status(404).json({ erro: 'Cliente não encontrado.' });
  const removido = db.clientes.splice(idx, 1)[0];
  salvarBanco(db);
  res.json({ mensagem: 'Cliente removido.', cliente: removido });
});

app.get('/agendamentos', (req, res) => {
  res.json(lerBanco().agendamentos || []);
});

app.post('/agendamentos', (req, res) => {
  const db = lerBanco();
  db.agendamentos = db.agendamentos || [];
  const novo = {
    id: db.agendamentos.length ? Math.max(...db.agendamentos.map(a => Number(a.id))) + 1 : 1,
    status: 'pendente',
    ...req.body
  };
  db.agendamentos.push(novo);
  salvarBanco(db);
  res.status(201).json(novo);
});

app.patch('/agendamentos/:id', (req, res) => {
  const db = lerBanco();
  const id = Number(req.params.id);
  const ag = (db.agendamentos || []).find(a => Number(a.id) === id);
  if (!ag) return res.status(404).json({ erro: 'Agendamento não encontrado.' });
  if (req.body.status) ag.status = req.body.status;
  if (req.body.motivoCancelamento) ag.motivoCancelamento = req.body.motivoCancelamento;
  if (req.body.status && req.body.status !== 'cancelado') delete ag.motivoCancelamento;
  salvarBanco(db);
  res.json(ag);
});

app.delete('/agendamentos/:id', (req, res) => {
  const db = lerBanco();
  const id = Number(req.params.id);
  const idx = (db.agendamentos || []).findIndex(a => Number(a.id) === id);
  if (idx === -1) return res.status(404).json({ erro: 'Agendamento não encontrado.' });
  const removido = db.agendamentos.splice(idx, 1)[0];
  salvarBanco(db);
  res.json({ mensagem: 'Agendamento removido.', agendamento: removido });
});

app.get('/cancelamentos', (req, res) => {
  res.json(lerBanco().cancelamentos || []);
});

app.post('/cancelamentos', (req, res) => {
  const db = lerBanco();
  db.cancelamentos = db.cancelamentos || [];
  const motivo = req.body.motivo || req.body.explicacao || 'Cancelado pelo cliente';
  const novo = {
    id: db.cancelamentos.length ? Math.max(...db.cancelamentos.map(c => Number(c.id))) + 1 : 1,
    agendamentoId: req.body.agendamentoId || null,
    cliente: req.body.cliente || '-',
    servico: req.body.servico || 'Serviço',
    data: req.body.data || new Date().toISOString().slice(0, 10),
    motivo,
    explicacao: motivo
  };
  db.cancelamentos.push(novo);
  salvarBanco(db);
  res.status(201).json(novo);
});

app.get('/api/v1/dashboard', (req, res) => {
  const db = lerBanco();
  const ags = db.agendamentos || [];
  const por_status = { pendente: 0, confirmado: 0, concluido: 0, cancelado: 0 };
  ags.forEach(a => {
    if (por_status[a.status] !== undefined) por_status[a.status]++;
  });
  res.json({
    totais: { clientes: (db.clientes || []).length, agendamentos: ags.length },
    por_status
  });
});

app.use((req, res) => {
  res.status(404).json({ erro: 'Rota não encontrada' });
});

app.listen(PORT, '0.0.0.0', () => {
  console.log(`Servidor rodando na porta ${PORT}`);
});
