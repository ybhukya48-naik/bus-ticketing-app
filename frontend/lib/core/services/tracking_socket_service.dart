import 'package:socket_io_client/socket_io_client.dart' as io;

class TrackingSocketService {
  io.Socket? _socket;

  void connect({required String busId, required void Function(Map<String, dynamic>) onUpdate}) {
    _socket = io.io('http://localhost:5000', <String, dynamic>{
      'transports': ['websocket'],
      'autoConnect': false,
    });

    _socket?.connect();
    _socket?.onConnect((_) {
      _socket?.emit('join_bus_tracking', busId);
    });

    _socket?.on('tracking_update', (data) {
      onUpdate(Map<String, dynamic>.from(data as Map));
    });
  }

  void disconnect() {
    _socket?.disconnect();
    _socket?.dispose();
  }
}
