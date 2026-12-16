const express = require('express');
const tables = require('./tables');

class HttpError extends Error {
  constructor(status, message) {
    super(message);
    this.status = status;
  }
}

const selectAll = (name) => `SELECT * FROM \`${name}\` ORDER BY \`${tables[name].pk}\` DESC`;

function getMeta(name) {
  if (!Object.hasOwn(tables, name)) throw new HttpError(404, 'Неизвестный раздел');
  return tables[name];
}

function cleanData(meta, data) {
  const clean = {};
  for (const [key, value] of Object.entries(data ?? {})) {
    const column = meta.aliases && Object.hasOwn(meta.aliases, key) ? meta.aliases[key] : key;
    if (!meta.cols.includes(column)) continue;
    if (value !== null && !['string', 'number'].includes(typeof value)) {
      throw new HttpError(400, `Недопустимое значение поля ${key}`);
    }
    clean[column] = value === '' ? null : value;
  }
  return clean;
}

// Расходы объекта = сумма стоимости его работ
async function recalc(db, projectId) {
  await db.execute(
    'UPDATE projects SET spent = (SELECT COALESCE(SUM(cost), 0) FROM work WHERE projects_id = ?) WHERE projects_id = ?',
    [projectId, projectId],
  );
}

// Изменение записи и пересчёт расходов выполняются целиком или не выполняются вовсе
async function transaction(pool, fn) {
  const db = await pool.getConnection();
  try {
    await db.beginTransaction();
    const result = await fn(db);
    await db.commit();
    return result;
  } catch (e) {
    await db.rollback();
    throw e;
  } finally {
    db.release();
  }
}

async function findRow(db, name, id) {
  const [rows] = await db.execute(`SELECT * FROM \`${name}\` WHERE \`${tables[name].pk}\` = ? FOR UPDATE`, [id]);
  if (!rows.length) throw new HttpError(404, 'Запись не найдена');
  return rows[0];
}

async function save(db, name, id, data) {
  const meta = getMeta(name);
  const clean = cleanData(meta, data);
  if (name === 'projects') delete clean.spent; // рассчитывается по выполненным работам

  const old = id ? await findRow(db, name, id) : null;
  const columns = Object.keys(clean);

  if (id) {
    if (!columns.length) return id;
    const sets = columns.map((c) => `\`${c}\` = ?`).join(', ');
    await db.execute(`UPDATE \`${name}\` SET ${sets} WHERE \`${meta.pk}\` = ?`, [...Object.values(clean), id]);
  } else {
    if (!columns.length) throw new HttpError(400, 'Нет данных для сохранения');
    const quoted = columns.map((c) => `\`${c}\``).join(', ');
    const marks = columns.map(() => '?').join(', ');
    const [result] = await db.execute(`INSERT INTO \`${name}\` (${quoted}) VALUES (${marks})`, Object.values(clean));
    id = result.insertId;
  }

  if (name === 'work') {
    const affected = new Set([old?.projects_id, Number(clean.projects_id)].filter(Boolean));
    for (const projectId of affected) await recalc(db, projectId);
  }
  return id;
}

async function remove(db, name, id) {
  const meta = getMeta(name);
  const old = await findRow(db, name, id);
  await db.execute(`DELETE FROM \`${name}\` WHERE \`${meta.pk}\` = ?`, [id]);
  if (name === 'work' && old.projects_id) await recalc(db, old.projects_id);
}

module.exports = function createApi(pool) {
  const router = express.Router();
  router.use(express.json({ limit: '100kb' }));

  router.get('/', async (req, res) => {
    const { action, table } = req.query;

    if (action === 'dashboard') {
      const stats = {};
      for (const name of Object.keys(tables)) {
        const [[row]] = await pool.query(`SELECT COUNT(*) AS n FROM \`${name}\``);
        stats[name] = Number(row.n);
      }
      const [[sums]] = await pool.query('SELECT COALESCE(SUM(budget), 0) AS budget, COALESCE(SUM(spent), 0) AS spent FROM projects');
      stats.budget = Number(sums.budget);
      stats.spent = Number(sums.spent);
      return res.json({ stats });
    }

    if (table !== undefined) {
      getMeta(table);
      const [rows] = await pool.query(selectAll(table));
      return res.json({ data: rows });
    }

    const data = {};
    for (const name of Object.keys(tables)) [data[name]] = await pool.query(selectAll(name));
    res.json({ data });
  });

  router.post('/', async (req, res) => {
    // Только JSON: чужой сайт не сможет отправить такой запрос обычной формой
    if (!req.is('application/json')) throw new HttpError(415, 'Ожидается JSON');
    const { action, table, data } = req.body ?? {};
    getMeta(table);
    const id = Number(req.body.id ?? 0);
    if (!Number.isSafeInteger(id) || id < 0) throw new HttpError(400, 'Некорректный идентификатор');

    if (action === 'save') {
      const savedId = await transaction(pool, (db) => save(db, table, id, data));
      return res.json({ ok: true, id: savedId });
    }
    if (action === 'delete') {
      await transaction(pool, (db) => remove(db, table, id));
      return res.json({ ok: true });
    }
    throw new HttpError(400, 'Неизвестное действие');
  });

  router.all('/', () => {
    throw new HttpError(405, 'Метод не поддерживается');
  });

  router.use((err, req, res, next) => {
    let status = err.status || 500;
    let message = err.message;

    if (err.type === 'entity.parse.failed') {
      message = 'Некорректный JSON';
    } else if (err.errno === 1451) {
      status = 409;
      message = 'Нельзя удалить запись: на неё ссылаются другие записи. Сначала измените связанные данные.';
    } else if (err.errno === 1452) {
      status = 400;
      message = 'Выбранная связанная запись не существует. Обновите страницу.';
    } else if ([1264, 1292, 1366, 1406].includes(err.errno)) {
      status = 400;
      message = 'Проверьте значения полей: слишком длинный текст, неверное число или дата.';
    } else if (status >= 500) {
      console.error(err);
      message = 'Ошибка сервера или базы данных';
    }
    res.status(status).json({ error: message });
  });

  return router;
};
