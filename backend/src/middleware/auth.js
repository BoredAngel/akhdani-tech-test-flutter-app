const jwt = require('jsonwebtoken');

function authenticate(req, res, next) {
  const authorization = req.headers.authorization || '';
  const [scheme, token] = authorization.split(' ');

  if (scheme !== 'Bearer' || !token) {
    return res.status(401).json({
      error: {
        code: 'UNAUTHENTICATED',
        message: 'Bearer token is required',
      },
    });
  }

  try {
    req.user = jwt.verify(token, process.env.JWT_SECRET || 'secret123');
    return next();
  } catch (_error) {
    return res.status(401).json({
      error: {
        code: 'INVALID_TOKEN',
        message: 'Token is invalid or expired',
      },
    });
  }
}

module.exports = { authenticate };
