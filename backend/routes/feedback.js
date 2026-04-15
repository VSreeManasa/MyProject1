const express = require('express');
const Feedback = require('../models/Feedback');
const router = express.Router();

router.post('/submit', async (req, res) => {
  try {
    const { userId, rating, comment } = req.body;
    const feedback = new Feedback({ userId, rating, comment });
    await feedback.save();
    res.json({ message: 'Thank you for your feedback!' });
  } catch (error) {
    console.error('Error submitting feedback:', error);
    res.status(500).json({ error: error.message });
  }
});

module.exports = router;