const bcrypt = require('bcryptjs');
const express = require('express');
const jwt = require('jsonwebtoken');
const { z } = require('zod');

const { get, run } = require('../db');
const { validate } = require('../middleware/validate');

const router = express.Router();

const credentialsSchema = z.object({
  username: z.string().trim().min(3).max(50),
  password: z.string().min(6).max(100),
});

function publicUser(user) {
  return {
    id: user.id,
    username: user.username,
    role: user.role,
  };
}

router.post('/register', validate(credentialsSchema), async (req, res, next) => {
  try {
    const { username, password } = req.body;
    const existingUser = await get('SELECT id FROM users WHERE username = ?', [username]);

    if (existingUser) {
      return res.status(409).json({
        error: {
          code: 'USERNAME_TAKEN',
          message: 'Username is already registered',
        },
      });
    }

    const passwordHash = await bcrypt.hash(password, 12);
    const created = await run(
      'INSERT INTO users (username, password_hash, role, created_at) VALUES (?, ?, ?, ?)',
      [username, passwordHash, 'employee', new Date().toISOString()],
    );
    const user = await get('SELECT id, username, role FROM users WHERE id = ?', [created.id]);

    return res.status(201).json({
      message: 'User registered successfully',
      user: publicUser(user),
    });
  } catch (error) {
    return next(error);
  }
});

router.post('/login', validate(credentialsSchema), async (req, res, next) => {
  try {
    const { username, password } = req.body;
    const user = await get('SELECT id, username, password_hash, role FROM users WHERE username = ?', [username]);

    if (!user || !(await bcrypt.compare(password, user.password_hash))) {
      return res.status(401).json({
        error: {
          code: 'INVALID_CREDENTIALS',
          message: 'Username or password is incorrect',
        },
      });
    }

    const token = jwt.sign(publicUser(user), process.env.JWT_SECRET || 'dev-secret-change-me', {
      expiresIn: process.env.JWT_EXPIRES_IN || '1d',
    });

    return res.json({
      token,
      user: publicUser(user),
    });
  } catch (error) {
    return next(error);
  }
});

module.exports = router;
