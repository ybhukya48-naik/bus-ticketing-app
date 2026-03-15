const express = require('express');
const cors = require('cors');
const helmet = require('helmet');
const morgan = require('morgan');
const routes = require('../routes');
const { notFoundHandler, errorHandler } = require('../middlewares/errorMiddleware');

const app = express();

app.use(cors());
app.use(helmet());
app.use(morgan('dev'));

// Razorpay webhook requires raw body for signature verification.
app.use('/api/payments/webhook', express.raw({ type: 'application/json' }));
app.use(express.json());

app.get('/health', (_req, res) => {
  res.json({ status: 'ok', service: 'bussapp-backend' });
});

app.get('/api/health', (_req, res) => {
  res.json({ status: 'ok', service: 'bussapp-backend' });
});

// Root route: helpful status for browsers and load balancers
app.get('/', (_req, res) => {
  res.json({ status: 'ok', service: 'bussapp-backend', message: 'TSRTC backend running' });
});
app.use('/api', routes);
// Backward compatibility for clients still calling non-/api endpoints.
app.use(routes);
app.use(notFoundHandler);
app.use(errorHandler);

module.exports = app;
