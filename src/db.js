require('./env');
const fs = require('node:fs');
const mysql = require('mysql2/promise');

function options(url = process.env.DATABASE_URL, ssl = process.env.DB_SSL === 'true') {
  if (!url) throw new Error('Не задана переменная DATABASE_URL (см. .env.example)');
  const u = new URL(url);
  const opts = {
    host: u.hostname,
    port: Number(u.port || 3306),
    user: decodeURIComponent(u.username),
    password: decodeURIComponent(u.password),
    database: decodeURIComponent(u.pathname.slice(1)),
    charset: 'utf8mb4',
    dateStrings: true, // даты строкой YYYY-MM-DD, без сдвига часовых поясов
  };
  if (ssl) {
    opts.ssl = { rejectUnauthorized: true };
    if (process.env.DB_SSL_CA) opts.ssl.ca = fs.readFileSync(process.env.DB_SSL_CA, 'utf8');
  }
  return opts;
}

module.exports = { mysql, options };
