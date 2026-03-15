const { Server } = require('socket.io');

let io;

function initSocket(server) {
  io = new Server(server, {
    cors: {
      origin: '*',
      methods: ['GET', 'POST']
    }
  });

  io.on('connection', (socket) => {
    socket.on('join_bus_tracking', (busId) => {
      socket.join(`bus_tracking_${busId}`);
      socket.join(`bus_${busId}`);
    });

    socket.on('disconnect', () => {
      // No-op for now.
    });
  });

  return io;
}

function broadcastTrackingUpdate(busId, payload) {
  if (!io) {
    return;
  }

  io.to(`bus_tracking_${busId}`).emit('tracking_update', payload);
  io.to(`bus_${busId}`).emit('tracking_update', payload);
}

module.exports = { initSocket, broadcastTrackingUpdate };
