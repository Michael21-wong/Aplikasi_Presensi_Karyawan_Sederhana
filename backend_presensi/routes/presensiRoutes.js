    const express = require('express');
const router = express.Router();

const db = require('../config/database');

// 1. Menampilkan daftar karyawan
router.get('/karyawan', (req, res) => {
    const sql = 'SELECT * FROM karyawan ORDER BY nama ASC';

    db.query(sql, (err, result) => {
        if (err) {
            return res.status(500).json({
                message: 'Gagal mengambil data karyawan'
            });
        }

        res.json(result);
    });
});

// 2. Menampilkan seluruh data presensi
router.get('/', (req, res) => {
    const sql = `
        SELECT
            presensi.id,
            karyawan.id AS karyawan_id,
            karyawan.nama,
            karyawan.jabatan,
            DATE_FORMAT(presensi.tanggal, '%Y-%m-%d') AS tanggal,
            presensi.jam_masuk,
            presensi.jam_pulang
        FROM presensi
        JOIN karyawan
        ON presensi.karyawan_id = karyawan.id
        ORDER BY presensi.tanggal DESC, presensi.id DESC
    `;

    db.query(sql, (err, result) => {
        if (err) {
            return res.status(500).json({
                message: 'Gagal mengambil data presensi'
            });
        }

        res.json(result);
    });
});

// 3. Presensi masuk
router.post('/masuk', (req, res) => {
    const { karyawan_id } = req.body;

    if (!karyawan_id) {
        return res.status(400).json({
            message: 'Karyawan harus dipilih'
        });
    }

    const sql = `
        INSERT INTO presensi
        (karyawan_id, tanggal, jam_masuk)
        VALUES (?, CURDATE(), CURTIME())
    `;

    db.query(sql, [karyawan_id], (err, result) => {
        if (err) {
            if (err.code === 'ER_DUP_ENTRY') {
                return res.status(409).json({
                    message: 'Karyawan sudah melakukan presensi masuk hari ini'
                });
            }

            return res.status(500).json({
                message: 'Gagal melakukan presensi masuk'
            });
        }

        res.status(201).json({
            message: 'Presensi masuk berhasil dicatat',
            id: result.insertId
        });
    });
});

// 4. Presensi pulang
router.put('/pulang/:id', (req, res) => {
    const { id } = req.params;

    const sql = `
        UPDATE presensi
        SET jam_pulang = CURTIME()
        WHERE id = ?
        AND tanggal = CURDATE()
        AND jam_pulang IS NULL
    `;

    db.query(sql, [id], (err, result) => {
        if (err) {
            return res.status(500).json({
                message: 'Gagal melakukan presensi pulang'
            });
        }

        if (result.affectedRows === 0) {
            return res.status(400).json({
                message: 'Data presensi tidak ditemukan atau sudah presensi pulang'
            });
        }

        res.json({
            message: 'Presensi pulang berhasil dicatat'
        });
    });
});

module.exports = router;
