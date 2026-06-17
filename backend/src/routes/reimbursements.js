const express = require('express');
const { z } = require('zod');

const { all, get, run } = require('../db');
const { authenticate } = require('../middleware/auth');
const { validate } = require('../middleware/validate');

const router = express.Router();

const reimbursementSchema = z.object({
  date: z.string().refine((value) => !Number.isNaN(Date.parse(value)), 'Date must be valid'),
  placeName: z.string().trim().min(2).max(100),
  totalCost: z.number().int().positive(),
  notes: z.string().trim().max(500).optional().nullable(),
});

function mapReimbursement(row) {
  return {
    id: row.id,
    userId: row.user_id,
    username: row.username,
    date: row.reimbursement_date,
    placeName: row.place_name,
    totalCost: row.total_cost,
    notes: row.notes,
    createdAt: row.created_at,
    status: 'synced',
  };
}

router.use(authenticate);

router.get('/', async (req, res, next) => {
  try {
    const params = [];
    let whereClause = '';

    if (req.user.role !== 'admin') {
      whereClause = 'WHERE reimbursements.user_id = ?';
      params.push(req.user.id);
    }

    const rows = await all(
      `SELECT reimbursements.*, users.username
       FROM reimbursements
       JOIN users ON users.id = reimbursements.user_id
       ${whereClause}
       ORDER BY reimbursements.created_at DESC`,
      params,
    );

    return res.json({ data: rows.map(mapReimbursement) });
  } catch (error) {
    return next(error);
  }
});

router.post('/', validate(reimbursementSchema), async (req, res, next) => {
  try {
    const { date, placeName, totalCost, notes } = req.body;
    const created = await run(
      `INSERT INTO reimbursements
       (user_id, reimbursement_date, place_name, total_cost, notes, created_at)
       VALUES (?, ?, ?, ?, ?, ?)`,
      [req.user.id, date, placeName, totalCost, notes || null, new Date().toISOString()],
    );
    const row = await get(
      `SELECT reimbursements.*, users.username
       FROM reimbursements
       JOIN users ON users.id = reimbursements.user_id
       WHERE reimbursements.id = ?`,
      [created.id],
    );

    return res.status(201).json({ reimbursement: mapReimbursement(row) });
  } catch (error) {
    return next(error);
  }
});

module.exports = router;
