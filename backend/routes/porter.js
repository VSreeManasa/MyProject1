const express = require('express');
const { Porter, PorterBooking } = require('../models/PorterBooking');
const router = express.Router();

// Initialize 10+ porters
const initializePorters = async () => {
  try {
    const count = await Porter.countDocuments();
    if (count === 0) {
      const porters = [
        { name: 'Rajesh Kumar', rating: 4.8, phone: '+91-9876543210', experience: 12, isAvailable: true },
        { name: 'Amit Singh', rating: 4.9, phone: '+91-9876543211', experience: 15, isAvailable: true },
        { name: 'Suresh Yadav', rating: 4.7, phone: '+91-9876543212', experience: 8, isAvailable: true },
        { name: 'Ramesh Gupta', rating: 4.6, phone: '+91-9876543213', experience: 10, isAvailable: true },
        { name: 'Pawan Sharma', rating: 4.9, phone: '+91-9876543214', experience: 14, isAvailable: true },
        { name: 'Vijay Verma', rating: 4.5, phone: '+91-9876543215', experience: 6, isAvailable: true },
        { name: 'Sanjay Mishra', rating: 4.8, phone: '+91-9876543216', experience: 11, isAvailable: true },
        { name: 'Manoj Tiwari', rating: 4.7, phone: '+91-9876543217', experience: 9, isAvailable: true },
        { name: 'Ravi Shankar', rating: 4.9, phone: '+91-9876543218', experience: 13, isAvailable: true },
        { name: 'Deepak Patel', rating: 4.6, phone: '+91-9876543219', experience: 7, isAvailable: true },
        { name: 'Ankur Singh', rating: 4.8, phone: '+91-9876543220', experience: 10, isAvailable: true },
      ];
      await Porter.insertMany(porters);
      console.log('Porters initialized successfully');
    }
  } catch (error) {
    console.error('Error initializing porters:', error);
  }
};

// Call initialization but don't wait for it
initializePorters();

router.get('/list', async (req, res) => {
  try {
    const { highRated } = req.query;
    let query = {};
    if (highRated === 'true') {
      query.rating = { $gte: 4.7 };
    }
    const porters = await Porter.find(query);
    res.json(porters);
  } catch (error) {
    console.error('Error fetching porters:', error);
    res.status(500).json({ error: error.message });
  }
});

router.post('/book', async (req, res) => {
  try {
    const { userId, porterId, station } = req.body;
    
    const booking = new PorterBooking({ userId, porterId, station, status: 'confirmed' });
    await booking.save();
    
    res.json({ message: 'Porter Assigned Successfully', bookingId: booking._id });
  } catch (error) {
    console.error('Error booking porter:', error);
    res.status(500).json({ error: error.message });
  }
});

module.exports = router;