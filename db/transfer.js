// Переносит все данные из старой базы (SOURCE_DATABASE_URL) в новую (DATABASE_URL)
// с сохранением идентификаторов. Старая база только читается.
const fs = require('node:fs');
const path = require('node:path');
const { mysql, options } = require('../src/db');
const tables = require('../src/tables');

async function main() {
  if (!process.env.SOURCE_DATABASE_URL) throw new Error('Не задана SOURCE_DATABASE_URL');
  const source = await mysql.createConnection(options(process.env.SOURCE_DATABASE_URL, false));
  const target = await mysql.createConnection({ ...options(), multipleStatements: true });
  try {
    await target.query(fs.readFileSync(path.join(__dirname, 'schema.sql'), 'utf8'));
    for (const name of Object.keys(tables)) {
      const [rows] = await target.query(`SELECT 1 FROM \`${name}\` LIMIT 1`);
      if (rows.length) throw new Error(`В новой базе таблица ${name} не пуста — перенос отменён.`);
    }

    await source.query('START TRANSACTION WITH CONSISTENT SNAPSHOT');
    await target.beginTransaction();
    for (const [name, { pk, cols }] of Object.entries(tables)) {
      const columns = [pk, ...cols];
      const list = columns.map((c) => `\`${c}\``).join(', ');
      const [rows] = await source.query(`SELECT ${list} FROM \`${name}\``);
      if (rows.length) {
        await target.query(`INSERT INTO \`${name}\` (${list}) VALUES ?`, [rows.map((r) => columns.map((c) => r[c]))]);
      }
      console.log(`${name}: ${rows.length}`);
    }
    await target.commit();
    console.log('Перенос завершён.');
  } finally {
    await source.end();
    await target.end(); // незавершённая транзакция откатывается
  }
}

main().catch((e) => {
  console.error(e.message);
  process.exit(1);
});
