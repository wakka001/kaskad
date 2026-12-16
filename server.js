require('./src/env');
const os = require('node:os');
const path = require('node:path');
const express = require('express');
const { mysql, options } = require('./src/db');
const createApi = require('./src/api');
const basicAuth = require('./src/auth');

const { APP_USER = 'admin', APP_PASSWORD, NODE_ENV, PORT = 3000 } = process.env;

if (!APP_PASSWORD && NODE_ENV === 'production') {
  console.error('Задайте APP_PASSWORD: без него любой в интернете сможет читать и удалять данные.');
  process.exit(1);
}

const pool = mysql.createPool({ ...options(), connectionLimit: 5 });
const app = express();
app.disable('x-powered-by');
app.use((req, res, next) => {
  res.set('X-Content-Type-Options', 'nosniff');
  next();
});

// Проверка для хостинга: без пароля и без данных
app.get('/health', async (req, res) => {
  try {
    await pool.query('SELECT 1');
    res.json({ ok: true });
  } catch (e) {
    console.error(e);
    res.status(503).json({ ok: false });
  }
});

if (APP_PASSWORD) app.use(basicAuth(APP_USER, APP_PASSWORD));
else console.warn('Внимание: APP_PASSWORD не задан, вход без пароля.');

app.use('/api', createApi(pool));
app.use(express.static(path.join(__dirname, 'public')));

app.listen(PORT, (err) => {
  if (err) {
    console.error(err.code === 'EADDRINUSE' ? `Порт ${PORT} занят: сайт уже запущен или укажите другой PORT в .env` : err.message);
    process.exit(1);
  }
  console.log(`\nКАСКАД запущен.\nНа этом компьютере:  http://localhost:${PORT}`);
  for (const net of Object.values(os.networkInterfaces()).flat()) {
    if (net.family === 'IPv4' && !net.internal) console.log(`Из локальной сети:   http://${net.address}:${PORT}`);
  }
  console.log('Чтобы остановить сайт, закройте это окно.');
});
