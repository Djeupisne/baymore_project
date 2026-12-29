import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:socket_io_client/socket_io_client.dart' as io_client;
import '../config/api_config.dart';

/// Connexion Socket.io unique — le staff rejoint la room "staff" pour
/// recevoir en direct les nouvelles commandes et les mises à jour, sans
/// avoir à rafraîchir manuellement l'écran Commandes.
class SocketService {
  static final SocketService _instance = SocketService._internal();
  factory SocketService() => _instance;
  SocketService._internal();

  io_client.Socket? _socket;

  io_client.Socket get socket {
    // Sur Web (Render free plan) : les WebSockets sont bloqués (503).
    // On utilise le polling HTTP, qui fonctionne sur tous les plans.
    final transports = kIsWeb ? ['polling'] : ['websocket', 'polling'];

    _socket ??= io_client.io(
      ApiConfig.socketUrl,
      <String, dynamic>{
        'transports': transports,
        'autoConnect': true,
        'reconnection': true,
        'reconnectionDelay': 2000,
        'reconnectionDelayMax': 8000,
        'reconnectionAttempts': 10,
      },
    );
    return _socket!;
  }

  void joinStaffRoom() => socket.emit('staff:join');
  void watchOrder(String orderId) => socket.emit('order:watch', orderId);
  void unwatchOrder(String orderId) => socket.emit('order:unwatch', orderId);
}