const http = require('http');
const dotenv = require('dotenv');

dotenv.config();

const app = require('./src/app');
const { initSocket } = require('./sockets/trackingSocket');
const { startTrackingSimulator } = require('./services/trackingSimulatorService');

const port = process.env.PORT || 5000;
const server = http.createServer(app);
initSocket(server);

server.listen(port, () => {
  console.log(`Backend running on port ${port}`);
  startTrackingSimulator();
});

server.on('error', (error) => {
  if (error && error.code === 'EADDRINUSE') {
    console.error(`Port ${port} is already in use. Stop the existing backend process before starting a new one.`);
    process.exit(1);
  }
  throw error;
});
