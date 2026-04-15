
const mongoose = require('mongoose');
const ComplaintSchema = new mongoose.Schema({
  userId: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'User',
    required: true,
  },
  type: {
    type: String,
    enum: ['safety', 'public', 'service'],
    required: true,
  },
  category: {
    type: String,
    required: true,
  },
  pnr: String,
  trainNumber: String,
  bogie: String,
  seat: String,
  description: {
    type: String,
    required: true,
  },
  mediaUrl: String,
  location: {
    lat: Number,
    lng: Number,
  },
  status: {
    type: String,
    enum: ['pending', 'in-progress', 'resolved'],
    default: 'pending',
  },
  createdAt: {
    type: Date,
    default: Date.now,
  },
});

module.exports = mongoose.model('Complaint', ComplaintSchema);