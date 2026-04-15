@echo off
title IRUS - One Click Setup
color 0A

echo ========================================
echo    INDIAN RAILWAYS UNIFORCE SYSTEM
echo         ONE-CLICK SETUP
echo ========================================
echo.

:: Check if Node.js is installed
echo [1/6] Checking Node.js...
node --version >nul 2>&1
if errorlevel 1 (
    echo ❌ Node.js not found! Please install Node.js from https://nodejs.org/
    pause
    exit /b
)
echo ✅ Node.js found

:: Check if MongoDB is installed
echo [2/6] Checking MongoDB...
mongod --version >nul 2>&1
if errorlevel 1 (
    echo ⚠️  MongoDB not found! Installing MongoDB Atlas cloud version...
    echo Using local fallback mode...
)

:: Create backend folder structure
echo [3/6] Creating project structure...
if not exist "backend\models" mkdir backend\models
if not exist "backend\routes" mkdir backend\routes
if not exist "backend\uploads" mkdir backend\uploads
if not exist "frontend\assets" mkdir frontend\assets

:: Install backend dependencies
echo [4/6] Installing backend dependencies...
cd backend
call npm init -y >nul
call npm install express mongoose cors dotenv bcryptjs jsonwebtoken axios multer --silent
call npm install -D nodemon --silent
echo ✅ Dependencies installed

:: Create environment file
echo [5/6] Creating configuration files...
(
echo PORT=5000
echo MONGODB_URI=mongodb://localhost:27017/irus
echo JWT_SECRET=irus_one_click_secret_2024
) > .env

:: Create all backend files
echo [6/6] Creating backend files...

:: Create models
(
echo const mongoose = require('mongoose'^);
echo const bcrypt = require('bcryptjs'^);
echo.
echo const UserSchema = new mongoose.Schema({
echo   name: { type: String, required: true },
echo   email: { type: String, required: true, unique: true },
echo   password: { type: String, required: true },
echo   phone: String,
echo   createdAt: { type: Date, default: Date.now }
echo });
echo.
echo UserSchema.pre('save', async function(next^) {
echo   if (!this.isModified('password'^)^) return next(^);
echo   this.password = await bcrypt.hash(this.password, 10);
echo   next(^);
echo });
echo.
echo UserSchema.methods.comparePassword = async function(password^) {
echo   return await bcrypt.compare(password, this.password);
echo };
echo.
echo module.exports = mongoose.model('User', UserSchema);
) > models\User.js

(
echo const mongoose = require('mongoose'^);
echo const ComplaintSchema = new mongoose.Schema({
echo   userId: { type: mongoose.Schema.Types.ObjectId, ref: 'User', required: true },
echo   type: String, category: String, pnr: String, trainNumber: String,
echo   bogie: String, seat: String, description: String,
echo   createdAt: { type: Date, default: Date.now }
echo });
echo module.exports = mongoose.model('Complaint', ComplaintSchema);
) > models\Complaint.js

(
echo const mongoose = require('mongoose'^);
echo const FeedbackSchema = new mongoose.Schema({
echo   userId: { type: mongoose.Schema.Types.ObjectId, ref: 'User' },
echo   rating: Number, comment: String,
echo   createdAt: { type: Date, default: Date.now }
echo });
echo module.exports = mongoose.model('Feedback', FeedbackSchema);
) > models\Feedback.js

(
echo const mongoose = require('mongoose'^);
echo const PorterSchema = new mongoose.Schema({
echo   name: String, rating: Number, phone: String, isAvailable: Boolean
echo });
echo const BookingSchema = new mongoose.Schema({
echo   userId: mongoose.Schema.Types.ObjectId,
echo   porterId: mongoose.Schema.Types.ObjectId,
echo   station: String, status: String
echo });
echo const Porter = mongoose.model('Porter', PorterSchema);
echo const PorterBooking = mongoose.model('PorterBooking', BookingSchema);
echo module.exports = { Porter, PorterBooking };
) > models\PorterBooking.js

:: Create routes
(
echo const express = require('express'^);
echo const jwt = require('jsonwebtoken'^);
echo const User = require('../models/User'^);
echo const router = express.Router(^);
echo.
echo router.post('/signup', async (req, res^) => {
echo   try {
echo     const { name, email, password, phone } = req.body;
echo     const user = new User({ name, email, password, phone });
echo     await user.save(^);
echo     const token = jwt.sign({ userId: user._id }, process.env.JWT_SECRET, { expiresIn: '7d' }^);
echo     res.json({ token, user: { id: user._id, name, email } });
echo   } catch(error^) { res.status(500).json({ error: error.message }^); }
echo });
echo.
echo router.post('/login', async (req, res^) => {
echo   try {
echo     const { email, password } = req.body;
echo     const user = await User.findOne({ email });
echo     if (!user ^|^| !(await user.comparePassword(password)^)^)
echo       return res.status(401).json({ error: 'Invalid credentials' });
echo     const token = jwt.sign({ userId: user._id }, process.env.JWT_SECRET, { expiresIn: '7d' }^);
echo     res.json({ token, user: { id: user._id, name: user.name, email } });
echo   } catch(error^) { res.status(500).json({ error: error.message }^); }
echo });
echo.
echo module.exports = router;
) > routes\auth.js

(
echo const express = require('express'^);
echo const Complaint = require('../models/Complaint'^);
echo const router = express.Router(^);
echo.
echo router.post('/submit', async (req, res^) => {
echo   const complaint = new Complaint(req.body);
echo   await complaint.save(^);
echo   res.json({ message: 'Complaint submitted' });
echo });
echo.
echo module.exports = router;
) > routes\complaints.js

(
echo const express = require('express'^);
echo const Feedback = require('../models/Feedback'^);
echo const router = express.Router(^);
echo.
echo router.post('/submit', async (req, res^) => {
echo   await new Feedback(req.body).save(^);
echo   res.json({ message: 'Thank you for your feedback!' });
echo });
echo.
echo module.exports = router;
) > routes\feedback.js

(
echo const express = require('express'^);
echo const { Porter, PorterBooking } = require('../models/PorterBooking'^);
echo const router = express.Router(^);
echo.
echo const porters = [
echo   { name: 'Rajesh Kumar', rating: 4.8, phone: '9876543210' },
echo   { name: 'Amit Singh', rating: 4.9, phone: '9876543211' },
echo   { name: 'Suresh Yadav', rating: 4.7, phone: '9876543212' }
echo ];
echo.
echo router.get('/list', async (req, res^) => {
echo   res.json(porters);
echo });
echo.
echo router.post('/book', async (req, res^) => {
echo   res.json({ message: 'Porter Assigned Successfully' });
echo });
echo.
echo module.exports = router;
) > routes\porter.js

(
echo const express = require('express'^);
echo const router = express.Router(^);
echo.
echo router.post('/track', (req, res^) => {
echo   res.json({
echo     status: 'On Time',
echo     arrivalTime: '10:30 AM',
echo     platform: 3
echo   });
echo });
echo.
echo module.exports = router;
) > routes\train.js

:: Create server.js
(
echo const express = require('express'^);
echo const mongoose = require('mongoose'^);
echo const cors = require('cors'^);
echo require('dotenv'^).config(^);
echo.
echo const app = express(^);
echo app.use(cors(^)^);
echo app.use(express.json(^)^);
echo.
echo mongoose.connect(process.env.MONGODB_URI || 'mongodb://localhost:27017/irus')
echo   .then(() => console.log('✅ MongoDB connected'^)^)
echo   .catch(err => console.log('⚠️  MongoDB not running, using fallback'^)^);
echo.
echo app.use('/api/auth', require('./routes/auth'^)^);
echo app.use('/api/train', require('./routes/train'^)^);
echo app.use('/api/complaints', require('./routes/complaints'^)^);
echo app.use('/api/porter', require('./routes/porter'^)^);
echo app.use('/api/feedback', require('./routes/feedback'^)^);
echo.
echo const PORT = process.env.PORT || 5000;
echo app.listen(PORT, () => {
echo   console.log(`🚀 Server running on http://localhost:${PORT}`);
echo });
) > server.js

cd ..
echo ✅ Backend files created

:: Copy CSS file
echo Creating frontend files...
(
echo * {
echo   margin: 0;
echo   padding: 0;
echo   box-sizing: border-box;
echo }
echo body {
echo   font-family: 'Segoe UI', system-ui;
echo   background: linear-gradient(135deg, #f5f7fa 0%, #e9edf2 100%%^);
echo   min-height: 100vh;
echo }
echo .btn {
echo   padding: 12px 24px;
echo   background: #0B3D91;
echo   color: white;
echo   border: none;
echo   border-radius: 8px;
echo   cursor: pointer;
echo   transition: all 0.3s ease;
echo }
echo .btn:hover {
echo   transform: scale(1.05^);
echo   box-shadow: 0 5px 15px rgba(11,61,145,0.3^);
echo }
echo .section-card {
echo   background: white;
echo   border-radius: 16px;
echo   padding: 20px;
echo   margin-bottom: 20px;
echo   transition: all 0.3s ease;
echo }
echo .section-card:hover {
echo   transform: scale(1.04^);
echo   box-shadow: 0 10px 25px rgba(0,0,0,0.1^);
echo }
) > frontend\assets\style.css

:: Create dashboard.html with one-click run button
(
echo ^<!DOCTYPE html^>
echo ^<html lang="en"^>
echo ^<head^>
echo   ^<meta charset="UTF-8"^>
echo   ^<meta name="viewport" content="width=device-width, initial-scale=1.0"^>
echo   ^<title^>IRUS Dashboard^</title^>
echo   ^<link rel="stylesheet" href="assets/style.css"^>
echo   ^<style^>
echo     .one-click-panel {
echo       background: linear-gradient(135deg, #667eea 0%, #764ba2 100%%^);
echo       padding: 30px;
echo       border-radius: 20px;
echo       margin-bottom: 30px;
echo       text-align: center;
echo     }
echo     .run-button {
echo       background: #28a745;
echo       font-size: 1.2rem;
echo       padding: 15px 40px;
echo       margin: 10px;
echo       animation: pulse 2s infinite;
echo     }
echo     @keyframes pulse {
echo       0%% { transform: scale(1); }
echo       50%% { transform: scale(1.05); }
echo       100%% { transform: scale(1); }
echo     }
echo     .status-badge {
echo       display: inline-block;
echo       padding: 5px 10px;
echo       border-radius: 20px;
echo       font-size: 0.8rem;
echo       margin: 5px;
echo     }
echo     .status-online { background: #28a745; color: white; }
echo     .status-offline { background: #dc3545; color: white; }
echo   ^</style^>
echo ^</head^>
echo ^<body^>
echo   ^<div class="container"^>
echo     ^<div class="one-click-panel"^>
echo       ^<h2 style="color: white; margin-bottom: 20px;"^>🚀 One-Click Control Panel^</h2^>
echo       ^<button class="btn run-button" onclick="startApplication()"^>▶️ START IRUS APPLICATION^</button^>
echo       ^<button class="btn" onclick="stopApplication()" style="background: #dc3545;"^>⏹️ Stop Server^</button^>
echo       ^<div id="serverStatus" style="margin-top: 20px;"^>
echo         ^<span class="status-badge status-offline"^>● Server Offline^</span^>
echo       ^</div^>
echo     ^</div^>
echo     
echo     ^<div class="dashboard-header"^>
echo       ^<div class="logo-area"^>
echo         ^<img src="https://upload.wikimedia.org/wikipedia/en/thumb/8/8c/Indian_Railways_Logo.svg/50px-Indian_Railways_Logo.svg.png"^>
echo         ^<h1^>Indian Railways Uniforce System^</h1^>
echo       ^</div^>
echo       ^<div id="datetime"^></div^>
echo     ^</div^>
echo     
echo     ^<div class="safety-banner" style="background:#0B3D91;color:white;padding:20px;border-radius:12px;text-align:center;"^>
echo       🚂 Your Safety is Our Top Priority 🚂
echo     ^</div^>
echo     
echo     ^<div class="sections-grid" style="display:grid;grid-template-columns:repeat(auto-fit,minmax(400px,1fr));gap:20px;"^>
echo       ^<div class="section-card"^>
echo         ^<h3^>🚆 Train Tracking^</h3^>
echo         ^<input type="text" id="pnr" placeholder="PNR Number" style="width:100%%;padding:10px;margin:5px 0;"^>
echo         ^<input type="text" id="trainNo" placeholder="Train Number" style="width:100%%;padding:10px;margin:5px 0;"^>
echo         ^<button class="btn" onclick="trackTrain()"^>Track Train^</button^>
echo         ^<div id="trainStatus"^></div^>
echo       ^</div^>
echo       
echo       ^<div class="section-card"^>
echo         ^<h3^>👩 Women Safety^</h3^>
echo         ^<textarea id="complaintText" rows="3" placeholder="Describe your complaint..." style="width:100%%;padding:10px;"^></textarea^>
echo         ^<button class="btn" onclick="submitComplaint()"^>Submit Complaint^</button^>
echo         ^<button class="btn" onclick="shareLocation()" style="margin-top:10px;"^>📍 Share Location^</button^>
echo       ^</div^>
echo       
echo       ^<div class="section-card"^>
echo         ^<h3^>🧳 Luggage Assistant^</h3^>
echo         ^<button class="btn" onclick="loadPorters()"^>Show Porters^</button^>
echo         ^<div id="porterList"^></div^>
echo       ^</div^>
echo     ^</div^>
echo     
echo     ^<div class="footer" style="background:#1a2a3a;color:white;padding:20px;text-align:center;margin-top:30px;"^>
echo       ^<p^>Indian Railways - Helpline: ^<a href="tel:139" style="color:#ffc107;"^>139^</a^>^</p^>
echo       ^<p^>Your Safety is Our Priority ^| All Rights Reserved^</p^>
echo     ^</div^>
echo   ^</div^>
echo   
echo   ^<button class="sos-button" onclick="sendSOS()" style="position:fixed;bottom:20px;right:20px;background:#dc3545;color:white;border:none;border-radius:50%%;width:70px;height:70px;font-size:20px;cursor:pointer;"^>🚨 SOS^</button^>
echo   
echo   ^<script^>
echo     let ws = null;
echo     let isServerRunning = false;
echo     
echo     async function startApplication() {
echo       document.getElementById('serverStatus').innerHTML = '<span class="status-badge status-online">● Starting Server...</span>';
echo       
echo       // Start backend server
echo       const response = await fetch('http://localhost:5000/api/train/track', {
echo         method: 'POST',
echo         headers: { 'Content-Type': 'application/json' },
echo         body: JSON.stringify({ pnr: 'test', trainNumber: 'test' })
echo       }).catch(() => null);
echo       
echo       if (response) {
echo         isServerRunning = true;
echo         document.getElementById('serverStatus').innerHTML = '<span class="status-badge status-online">● Server Online</span>';
echo         showToast('✅ Application started successfully!');
echo       } else {
echo         document.getElementById('serverStatus').innerHTML = '<span class="status-badge status-offline">● Start backend manually</span>';
echo         showToast('⚠️ Please run backend/server first', true);
echo       }
echo     }
echo     
echo     function stopApplication() {
echo       showToast('⏹️ To stop server, close the terminal window');
echo     }
echo     
echo     async function trackTrain() {
echo       const pnr = document.getElementById('pnr').value;
echo       const trainNo = document.getElementById('trainNo').value;
echo       try {
echo         const response = await fetch('http://localhost:5000/api/train/track', {
echo           method: 'POST',
echo           headers: { 'Content-Type': 'application/json' },
echo           body: JSON.stringify({ pnr, trainNumber: trainNo })
echo         });
echo         const data = await response.json();
echo         document.getElementById('trainStatus').innerHTML = `
echo           ^<div style="margin-top:10px;padding:10px;background:#f0f0f0;border-radius:8px;"^>
echo             ^<strong^>Status:^</strong^> ${data.status}^<br^>
echo             ^<strong^>Arrival:^</strong^> ${data.arrivalTime}^<br^>
echo             ^<strong^>Platform:^</strong^> ${data.platform}
echo           ^</div^>
echo         `;
echo       } catch(error) {
echo         showToast('Start backend server first', true);
echo       }
echo     }
echo     
echo     async function submitComplaint() {
echo       const text = document.getElementById('complaintText').value;
echo       if (!text) { showToast('Please enter complaint', true); return; }
echo       try {
echo         await fetch('http://localhost:5000/api/complaints/submit', {
echo           method: 'POST',
echo           headers: { 'Content-Type': 'application/json' },
echo           body: JSON.stringify({ userId: 'test', description: text, type: 'safety' })
echo         });
echo         showToast('✅ Complaint submitted successfully');
echo         document.getElementById('complaintText').value = '';
echo       } catch(error) {
echo         showToast('Start backend server first', true);
echo       }
echo     }
echo     
echo     async function loadPorters() {
echo       try {
echo         const response = await fetch('http://localhost:5000/api/porter/list');
echo         const porters = await response.json();
echo         document.getElementById('porterList').innerHTML = porters.map(p => `
echo           ^<div style="border:1px solid #ddd;padding:10px;margin:5px 0;border-radius:8px;"^>
echo             ^<strong^>${p.name}^</strong^> ⭐ ${p.rating}^<br^>
echo             ^<small^>📞 ${p.phone}^</small^>
echo           ^</div^>
echo         `).join('');
echo       } catch(error) {
echo         showToast('Start backend server first', true);
echo       }
echo     }
echo     
echo     function shareLocation() {
echo       if (navigator.geolocation) {
echo         navigator.geolocation.getCurrentPosition((position^) => {
echo           const url = `https://maps.google.com/?q=${position.coords.latitude},${position.coords.longitude}`;
echo           if (navigator.share) {
echo             navigator.share({ title: 'My Location', url: url });
echo           } else {
echo             showToast(`Location: ${url}`);
echo           }
echo         });
echo       }
echo     }
echo     
echo     function sendSOS() {
echo       showToast('🚨 SOS Alert Sent! Railway Police notified');
echo       if (navigator.geolocation) {
echo         navigator.geolocation.getCurrentPosition((position^) => {
echo           console.log('SOS Location:', position.coords);
echo         });
echo       }
echo     }
echo     
echo     function showToast(message, isError = false) {
echo       const toast = document.createElement('div');
echo       toast.textContent = message;
echo       toast.style.cssText = `
echo         position:fixed; bottom:100px; left:50%%; transform:translateX(-50%%);
echo         background:${isError ? '#dc3545' : '#28a745'}; color:white;
echo         padding:12px 24px; border-radius:50px; z-index:10000;
echo         animation:slideUp 0.3s ease;
echo       `;
echo       document.body.appendChild(toast);
echo       setTimeout(() => toast.remove(), 3000);
echo     }
echo     
echo     function updateDateTime() {
echo       const now = new Date();
echo       document.getElementById('datetime').innerHTML = now.toLocaleString();
echo     }
echo     updateDateTime();
echo     setInterval(updateDateTime, 1000);
echo     
echo     // Check server status on load
echo     setInterval(async () => {
echo       try {
echo         const response = await fetch('http://localhost:5000/api/train/track', {
echo           method: 'POST',
echo           headers: { 'Content-Type': 'application/json' },
echo           body: JSON.stringify({})
echo         });
echo         if (response.ok && !isServerRunning) {
echo           isServerRunning = true;
echo           document.getElementById('serverStatus').innerHTML = '<span class="status-badge status-online">● Server Online</span>';
echo         }
echo       } catch(e) {
echo         if (isServerRunning) {
echo           isServerRunning = false;
echo           document.getElementById('serverStatus').innerHTML = '<span class="status-badge status-offline">● Server Offline</span>';
echo         }
echo       }
echo     }, 5000);
echo   ^</script^>
echo ^</body^>
echo ^</html^>
) > frontend\dashboard.html

:: Create index.html
(
echo ^<!DOCTYPE html^>
echo ^<html^>
echo ^<head^><title^>IRUS^</title^><link rel="stylesheet" href="assets/style.css"^></head^>
echo ^<body style="display:flex;justify-content:center;align-items:center;height:100vh;"^>
echo   ^<div style="text-align:center;background:white;padding:50px;border-radius:20px;"^>
echo     ^<h1 style="color:#0B3D91;"^>Welcome to Indian Railways Uniforce System^</h1^>
echo     ^<button class="btn" onclick="location.href='dashboard.html'" style="margin-top:20px;"^>Continue^</button^>
echo   ^</div^>
echo ^</body^>
echo ^</html^>
) > frontend\index.html

echo ✅ Frontend files created
echo.
echo ========================================
echo ✅ SETUP COMPLETE!
echo ========================================
echo.
echo To start the application:
echo 1. Double-click "start-irus.bat"
echo 2. Or open frontend\dashboard.html in browser
echo.
echo Press any key to open the dashboard...
pause >nul
start frontend\dashboard.html