// Создаёт таблицы. С ключом --seed загружает тестовые данные в пустую базу.
const fs = require('node:fs');
const path = require('node:path');
const { mysql, options } = require('../src/db');
const tables = require('../src/tables');

const read = (file) => fs.readFileSync(path.join(__dirname, file), 'utf8');

async function main() {
  const db = await mysql.createConnection({ ...options(), multipleStatements: true });
  try {
    await db.query(read('schema.sql'));
    console.log('Таблицы готовы.');

    if (!process.argv.includes('--seed')) return;
    for (const name of Object.keys(tables)) {
      const [rows] = await db.query(`SELECT 1 FROM \`${name}\` LIMIT 1`);
      if (rows.length) throw new Error(`Таблица ${name} не пуста — тестовые данные не загружены.`);
    }
    await db.beginTransaction();
    await db.query(read('seed.sql'));
    await db.commit();
    console.log('Тестовые данные загружены.');
  } finally {
    await db.end();
  }
}

main().catch((e) => {
  console.error(e.message);
  process.exit(1);
});
