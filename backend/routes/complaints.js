const express = require('express');
const multer = require('multer');
const Complaint = require('../models/Complaint');
const router = express.Router();

const storage = multer.diskStorage({
  destination: (req, file, cb) => cb(null, 'uploads/'),
  filename: (req, file, cb) => cb(null, Date.now() + '-' + file.originalname)
});
const upload = multer({ storage });

router.post('/submit', upload.single('media'), async (req, res) => {
  try {
    const { userId, type, category, pnr, trainNumber, bogie, seat, description, location } = req.body;
    
    const complaint = new Complaint({
      userId,
      type,
      category,
      pnr,
      trainNumber,
      bogie,
      seat,
      description,
      location: location ? JSON.parse(location) : null,
      mediaUrl: req.file ? req.file.path : null
    });
    
    await complaint.save();
    res.status(201).json({ message: 'Complaint submitted successfully', complaintId: complaint._id });
  } catch (error) {
    console.error('Error submitting complaint:', error);
    res.status(500).json({ error: error.message });
  }
});

router.get('/user/:userId', async (req, res) => {
  try {
    const complaints = await Complaint.find({ userId: req.params.userId }).sort({ createdAt: -1 });
    res.json(complaints);
  } catch (error) {
    console.error('Error fetching complaints:', error);
    res.status(500).json({ error: error.message });
  }
});

module.exports = router;