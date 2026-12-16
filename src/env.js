// Читает .env, если он есть. На хостинге переменные задаются в панели управления.
try {
  process.loadEnvFile(require('node:path').join(__dirname, '..', '.env'));
} catch (e) {
  if (e.code !== 'ENOENT') throw e;
}
