// Подготовка локальной базы. Существующие данные не изменяются и не удаляются.
const fs = require('node:fs');
const path = require('node:path');
const { mysql, options } = require('../src/db');
const tables = require('../src/tables');

const read = (file) => fs.readFileSync(path.join(__dirname, file), 'utf8');

async function main() {
  const { database, ...server } = options();
  const db = await mysql.createConnection({ ...server, multipleStatements: true });
  try {
    await db.query('CREATE DATABASE IF NOT EXISTS ?? CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci', [database]);
    await db.changeUser({ database });
    await db.query(read('schema.sql'));

    for (const name of Object.keys(tables)) {
      const [rows] = await db.query(`SELECT 1 FROM \`${name}\` LIMIT 1`);
      if (rows.length) return console.log('База уже содержит данные, они сохранены.');
    }
    await db.beginTransaction();
    await db.query(read('seed.sql'));
    await db.commit();
    console.log('База создана, тестовые данные загружены.');
  } finally {
    await db.end();
  }
}

main().catch((e) => {
  if (e.code === 'ECONNREFUSED') console.error('MySQL не запущен. Запустите MySQL (в XAMPP кнопка Start) и повторите.');
  else if (e.code === 'ER_ACCESS_DENIED_ERROR') console.error('Неверный логин или пароль MySQL. Исправьте DATABASE_URL в файле .env.');
  else console.error(e.message);
  process.exit(1);
});
