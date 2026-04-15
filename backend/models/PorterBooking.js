
const mongoose = require('mongoose');

const PorterSchema = new mongoose.Schema({
  name: {
    type: String,
    required: true,
  },
  rating: {
    type: Number,
    min: 1,
    max: 5,
    default: 4,
  },
  phone: {
    type: String,
    required: true,
  },
  experience: Number,
  isAvailable: {
    type: Boolean,
    default: true,
  },
});

const BookingSchema = new mongoose.Schema({
  userId: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'User',
    required: true,
  },
  porterId: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'Porter',
    required: true,
  },
  station: String,
  date: {
    type: Date,
    default: Date.now,
  },
  status: {
    type: String,
    enum: ['pending', 'confirmed', 'completed', 'cancelled'],
    default: 'pending',
  },
});

const Porter = mongoose.model('Porter', PorterSchema);
const PorterBooking = mongoose.model('PorterBooking', BookingSchema);

module.exports = { Porter, PorterBooking };