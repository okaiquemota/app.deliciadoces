/**
 * Delícia Doces — DEMONSTRAÇÃO OFFLINE.
 *
 * Sobe o sistema inteiro no próprio computador, sem internet:
 *   - banco PostgreSQL embutido (PGlite, roda dentro do Node, em memória);
 *   - os dados fictícios da apresentação (dados/demo.sql);
 *   - a API do backend e as telas do frontend já compiladas (web/).
 *
 * SEGURANÇA: este modo nunca fala com a produção. A conexão do banco é
 * montada aqui mesmo, apontando para 127.0.0.1, e qualquer DATABASE_URL
 * que exista no ambiente é ignorada. O banco vive só na memória: ao
 * fechar a janela, tudo o que foi feito na demonstração some, e cada
 * início volta aos mesmos dados.
 *
 * Rodar no repositório:  npm run demo:offline   (compila o frontend e sobe)
 * Rodar no pacote zip:   node iniciar.mjs  (ou dois cliques no atalho)
 * Montar o pacote zip:   bash demo-offline/montar-pacote.sh
 */
import { readFile } from 'node:fs/promises';
import { existsSync } from 'node:fs';
import { createServer } from 'node:net';
import path from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';
import { spawn } from 'node:child_process';

const AQUI = path.dirname(fileURLToPath(import.meta.url));
/** O primeiro caminho que existir: no pacote zip ou no repositório. */
const achar = (...opcoes) => opcoes.map((o) => path.join(AQUI, o)).find((o) => existsSync(o));
const ARQ_SQL = achar('dados/demo.sql', 'demo.sql');
const ARQ_API = achar('backend/src/app.js', '../backend/src/app.js');
const PASTA_WEB = achar('web', '../frontend/dist');
if (!ARQ_SQL || !ARQ_API || !PASTA_WEB) {
  console.error('\n  Faltam arquivos da demonstração. No repositório, rode antes: npm run build\n');
  process.exit(1);
}
const PORTA_WEB = Number(process.env.DEMO_PORTA || 4173);

/** Acha uma porta livre a partir de `inicio` (evita brigar com outro programa). */
function portaLivre(inicio) {
  return new Promise((ok) => {
    const s = createServer();
    s.once('error', () => ok(portaLivre(inicio + 1)));
    s.listen(inicio, '127.0.0.1', () => s.close(() => ok(inicio)));
  });
}

console.log('\n  Delícia Doces — demonstração offline');
console.log('  Preparando o banco de demonstração...');

const { PGlite } = await import('@electric-sql/pglite');
const { PGLiteSocketServer } = await import('@electric-sql/pglite-socket');

const db = await PGlite.create(); // só em memória: nada fica gravado
const sql = await readFile(ARQ_SQL, 'utf8');
// Linhas de configuração do pg_dump que o PGlite não precisa.
await db.exec(sql.replace(/^\\.*$/gm, '').replace(/^SET transaction_timeout = .*$/m, ''));
await db.exec('SET search_path TO public');

const portaBanco = await portaLivre(54329);
const servidorBanco = new PGLiteSocketServer({
  db,
  port: portaBanco,
  host: '127.0.0.1',
  maxConnections: 10,
});
await servidorBanco.start();

// Ambiente do backend, montado aqui. Sobrescreve o que vier de fora.
process.env.DATABASE_URL = `postgresql://postgres@127.0.0.1:${portaBanco}/postgres?sslmode=disable`;
process.env.DIRECT_DATABASE_URL = process.env.DATABASE_URL;
process.env.JWT_SECRET = 'demo-offline-somente-local';
process.env.NODE_ENV = 'development';
process.env.CORS_ORIGIN = `http://localhost:${PORTA_WEB}`;

const { default: express } = await import('express');
const { default: api } = await import(pathToFileURL(ARQ_API).href);

const web = PASTA_WEB;
const app = express();
app.use(express.static(web));
// Rotas do React (/dashboard, /caixa, ...) devolvem o index.html.
app.use((req, res, next) => {
  if (
    req.method === 'GET' &&
    !req.path.startsWith('/api') &&
    existsSync(path.join(web, 'index.html'))
  ) {
    return res.sendFile(path.join(web, 'index.html'));
  }
  return next();
});
app.use(api);

const porta = await portaLivre(PORTA_WEB);
app.listen(porta, '127.0.0.1', () => {
  const url = `http://localhost:${porta}`;
  console.log('\n  Pronto! Abra no navegador:  ' + url);
  console.log('\n  Administradora:  dalila@deliciadoces.com.br  /  deliciadoces123');
  console.log('  Funcionária:     ana  /  funcionaria123');
  console.log('\n  Dados fictícios. Tudo o que for feito aqui some ao fechar esta janela.');
  console.log('  Para encerrar: feche esta janela (ou Ctrl+C).\n');
  if (!process.env.DEMO_SEM_NAVEGADOR) abrirNavegador(url);
});

function abrirNavegador(url) {
  const [cmd, args] =
    process.platform === 'win32'
      ? ['cmd', ['/c', 'start', '', url]]
      : process.platform === 'darwin'
        ? ['open', [url]]
        : ['xdg-open', [url]];
  try {
    spawn(cmd, args, { stdio: 'ignore', detached: true })
      .on('error', () => {})
      .unref();
  } catch {
    /* sem navegador automático: o endereço está escrito acima */
  }
}
