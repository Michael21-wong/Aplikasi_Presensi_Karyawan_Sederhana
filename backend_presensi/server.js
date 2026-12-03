require('dotenv').config();

const express = require('express');
const cors = require('cors');

const app = express();

// Middleware
app.use(cors());
app.use(express.json());

// Menggunakan route presensi
const presensiRoutes = require('./routes/presensiRoutes');

app.use('/api/presensi', presensiRoutes);

// Endpoint untuk mengecek server
app.get('/', (req, res) => {
    res.json({
        message: 'Backend Aplikasi Presensi Berjalan'
    });
});

// Menjalankan server
const PORT = process.env.PORT || 3000;

app.listen(PORT, () => {
    console.log(`Server berjalan pada port ${PORT}`);
});
