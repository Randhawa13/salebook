import 'dart:async';
import 'dart:developer';
import 'dart:io';
import 'dart:typed_data';

import 'package:shared_preferences/shared_preferences.dart';

/// Saved network printer endpoint.
class NetworkPrinterEndpoint {
  final String host;
  final int port;
  final String? label;

  const NetworkPrinterEndpoint({
    required this.host,
    required this.port,
    this.label,
  });

  Map<String, dynamic> toJson() => {
        'host': host,
        'port': port,
        'label': label,
      };

  factory NetworkPrinterEndpoint.fromJson(Map<String, dynamic> json) =>
      NetworkPrinterEndpoint(
        host: json['host'] as String,
        port: json['port'] as int,
        label: json['label'] as String?,
      );

  String get displayName =>
      label?.isNotEmpty == true ? '$label ($host:$port)' : '$host:$port';
}

/// Prints raw ESC/POS bytes to a thermal printer over TCP.
///
/// Many 58mm / 80mm thermal printers sold for retail use (Epson, Star,
/// generic Chinese brands) accept ESC/POS over a raw TCP socket on port 9100.
/// This is the most common "desktop" thermal printer setup.
class NetworkEscPosPrinter {
  static const _prefsKey = 'network_printer_endpoint';

  Socket? _socket;
  NetworkPrinterEndpoint? _endpoint;
  bool _isConnected = false;

  bool get isConnected => _isConnected;
  NetworkPrinterEndpoint? get endpoint => _endpoint;

  Future<NetworkPrinterEndpoint?> loadSavedEndpoint() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_prefsKey);
    if (raw == null) return null;
    try {
      // Stored as semicolon-joined fields: host|port|label
      final parts = raw.split('|');
      if (parts.length < 2) return null;
      final ep = NetworkPrinterEndpoint(
        host: parts[0],
        port: int.tryParse(parts[1]) ?? 9100,
        label: parts.length > 2 && parts[2].isNotEmpty ? parts[2] : null,
      );
      _endpoint = ep;
      return ep;
    } catch (e) {
      log('NetworkEscPosPrinter.loadSavedEndpoint error: $e');
      return null;
    }
  }

  Future<void> _saveEndpoint(NetworkPrinterEndpoint ep) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = [ep.host, ep.port.toString(), ep.label ?? ''].join('|');
    await prefs.setString(_prefsKey, raw);
  }

  Future<bool> connect(NetworkPrinterEndpoint ep) async {
    try {
      await disconnect();
      _socket = await Socket.connect(
        ep.host,
        ep.port,
        timeout: const Duration(seconds: 5),
      );
      _socket!.setOption(SocketOption.tcpNoDelay, true);
      _endpoint = ep;
      _isConnected = true;
      await _saveEndpoint(ep);
      log('NetworkEscPosPrinter connected to ${ep.displayName}');
      return true;
    } catch (e) {
      log('NetworkEscPosPrinter connect error: $e');
      _isConnected = false;
      _socket = null;
      return false;
    }
  }

  Future<void> disconnect() async {
    try {
      _socket?.destroy();
    } catch (_) {}
    _socket = null;
    _isConnected = false;
  }

  Future<bool> writeBytes(List<int> bytes) async {
    final s = _socket;
    if (s == null) return false;
    try {
      s.add(Uint8List.fromList(bytes));
      await s.flush();
      return true;
    } catch (e) {
      log('NetworkEscPosPrinter writeBytes error: $e');
      _isConnected = false;
      return false;
    }
  }

  Future<bool> writeAndCut(List<int> bytes) async {
    final ok = await writeBytes(bytes);
    // ESC/POS: GS V 0 — full cut
    const cut = [0x1D, 0x56, 0x00];
    await writeBytes(cut);
    return ok;
  }
}
