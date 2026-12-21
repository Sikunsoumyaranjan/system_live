const express = require('express');
const router = express.Router();

const { getHome } = require('../controllers/home_controller');

router.get('/', getHome);

module.exports = router;