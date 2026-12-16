const crypto = require('node:crypto');

const hash = (s) => crypto.createHash('sha256').update(s).digest();

// HTTP Basic: браузер сам покажет окно входа
module.exports = function basicAuth(user, password) {
  const expected = hash(`${user}:${password}`);
  return (req, res, next) => {
    const [scheme, encoded = ''] = (req.headers.authorization || '').split(' ');
    const given = hash(Buffer.from(encoded, 'base64').toString('utf8'));
    if (scheme === 'Basic' && crypto.timingSafeEqual(given, expected)) return next();
    res.set('WWW-Authenticate', 'Basic realm="KASKAD", charset="UTF-8"').status(401).send('Требуется вход');
  };
};
