import 'dart:async';
import 'package:flutter/material.dart';
import '../../../core/constants/app_radius.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bluetooth_print/bluetooth_print_model.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../domain/providers/bill_language_provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/extensions/theme_extensions.dart';
import '../../../core/utils/thermal_printer_service.dart';
import '../../../data/models/company_model.dart';
import '../../../data/models/invoice_model.dart';
import '../../../generated/app_localizations.dart';

class BluetoothPrinterScreen extends ConsumerStatefulWidget {
  final InvoiceModel? invoice;
  final CompanyModel company;

  const BluetoothPrinterScreen({
    super.key,
    this.invoice,
    required this.company,
  });

  @override
  ConsumerState<BluetoothPrinterScreen> createState() =>
      _BluetoothPrinterScreenState();
}

class _BluetoothPrinterScreenState
    extends ConsumerState<BluetoothPrinterScreen> {
  final _printerService = ThermalPrinterService();
  List<BluetoothDevice> _devices = [];
  bool _isScanning = false;
  bool _isConnecting = false;
  bool _isPrinting = false;
  BluetoothDevice? _connectedDevice;
  bool _isConnected = false;
  Timer? _connectionTimer;
  int _paperWidth = 58; // 58 or 80

  static const _paperWidthKey = 'thermal_paper_width';

  @override
  void initState() {
    super.initState();
    _loadPaperWidth();
    _requestPermissionsAndScan();
    _checkConnection();
    _connectionTimer = Timer.periodic(
      const Duration(seconds: 3),
      (_) => _checkConnection(),
    );
  }

  Future<void> _loadPaperWidth() async {
    final prefs = await SharedPreferences.getInstance();
    final width = prefs.getInt(_paperWidthKey) ?? 58;
    if (mounted) {
      setState(() => _paperWidth = width);
    }
  }

  Future<void> _savePaperWidth(int width) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_paperWidthKey, width);
    setState(() => _paperWidth = width);
  }

  Future<void> _checkConnection() async {
    final connected = await _printerService.isConnected;
    if (mounted) {
      setState(() => _isConnected = connected ?? false);
    }
  }

  @override
  void dispose() {
    _connectionTimer?.cancel();
    super.dispose();
  }

  Future<void> _requestPermissionsAndScan() async {
    final granted = await _printerService.requestPermissions();
    if (!granted) {
      if (mounted) {
        final l10n = AppLocalizations.of(context)!;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.bluetoothPermissionRequired)),
        );
      }
      return;
    }
    _startScan();
  }

  Future<void> _startScan() async {
    setState(() {
      _isScanning = true;
      _devices = [];
    });

    await _printerService.startScan();

    _printerService.scanResults.listen((devices) {
      if (mounted) {
        setState(() => _devices = devices);
      }
    });

    await Future.delayed(const Duration(seconds: 5));

    if (mounted) {
      setState(() => _isScanning = false);
    }
  }

  Future<void> _connect(BluetoothDevice device) async {
    setState(() => _isConnecting = true);
    final success = await _printerService.connect(device);
    setState(() {
      _isConnecting = false;
      _connectedDevice = success ? device : null;
    });

    if (mounted) {
      final l10n = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            success ? '${l10n.connected} ${device.name}' : l10n.failedToConnect,
          ),
          backgroundColor: success ? AppColors.success : AppColors.danger,
        ),
      );
    }
  }

  Future<void> _disconnect() async {
    await _printerService.disconnect();
    setState(() => _connectedDevice = null);
  }

  Future<void> _printTest() async {
    setState(() => _isPrinting = true);
    final success = await _printerService.printTest();
    setState(() => _isPrinting = false);

    if (mounted) {
      final l10n = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(success ? l10n.testPagePrinted : l10n.printFailed),
          backgroundColor: success ? AppColors.success : AppColors.danger,
        ),
      );
    }
  }

  Future<void> _printInvoice() async {
    if (widget.invoice == null) return;

    setState(() => _isPrinting = true);
    final success = await _printerService.printInvoice(
      widget.invoice!,
      widget.company,
      billLocalizations(ref),
      paperWidth: _paperWidth,
    );
    setState(() => _isPrinting = false);

    if (mounted) {
      final l10n = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(success ? l10n.invoicePrinted : l10n.printFailed),
          backgroundColor: success ? AppColors.success : AppColors.danger,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.thermalPrinter)),
      body: Column(
        children: [
          // Status Card
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _isConnected
                  ? AppColors.success.withValues(alpha: 0.1)
                  : AppColors.warning.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(
                color: _isConnected ? AppColors.success : AppColors.warning,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  _isConnected
                      ? Icons.bluetooth_connected_rounded
                      : Icons.bluetooth_disabled_rounded,
                  color: _isConnected ? AppColors.success : AppColors.warning,
                  size: 28,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _isConnected ? l10n.connected : l10n.notConnected,
                        style: Theme.of(context).textTheme.titleSmall!.copyWith(
                          fontWeight: FontWeight.bold,
                          color: _isConnected
                              ? AppColors.success
                              : AppColors.warning,
                        ),
                      ),
                      if (_connectedDevice != null)
                        Text(
                          _connectedDevice!.name ?? 'Unknown Device',
                          style: theme.textTheme.bodySmall,
                        ),
                    ],
                  ),
                ),
                if (_isConnected)
                  TextButton(
                    onPressed: _disconnect,
                    child: Text(l10n.disconnect),
                  ),
              ],
            ),
          ),

          // Actions
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _isScanning ? null : _startScan,
                    icon: _isScanning
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.search_rounded),
                    label: Text(_isScanning ? l10n.scanning : l10n.scanDevices),
                  ),
                ),
                if (_isConnected) ...[
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _isPrinting ? null : _printTest,
                      icon: const Icon(Icons.print_rounded),
                      label: Text(l10n.testPrint),
                    ),
                  ),
                ],
              ],
            ),
          ),

          // Paper Width Selector
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Row(
              children: [
                Icon(Icons.straighten_rounded, size: 18, color: context.cTextSecondary),
                const SizedBox(width: 8),
                Text(
                  l10n.paperSizeLabel,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium!.copyWith(fontWeight: FontWeight.w500),
                ),
                const SizedBox(width: 12),
                SegmentedButton<int>(
                  segments: const [
                    ButtonSegment(value: 58, label: Text('58mm')),
                    ButtonSegment(value: 80, label: Text('80mm')),
                  ],
                  selected: <int>{_paperWidth},
                  onSelectionChanged: (Set<int> newSelection) {
                    _savePaperWidth(newSelection.first);
                  },
                ),
              ],
            ),
          ),

          if (widget.invoice != null && _isConnected) ...[
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _isPrinting ? null : _printInvoice,
                  icon: _isPrinting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.receipt_long_rounded),
                  label: Text(
                    'Print ${widget.invoice!.invoiceNumber} (${_paperWidth}mm)',
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
            ),
          ],

          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                l10n.availableDevices,
                style: Theme.of(
                  context,
                ).textTheme.titleSmall!.copyWith(fontWeight: FontWeight.bold),
              ),
            ),
          ),

          // Device List
          Expanded(
            child: _devices.isEmpty && !_isScanning
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.bluetooth_searching_rounded,
                          size: 48,
                          color: context.cTextMuted,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          l10n.noDevicesFound,
                          style: Theme.of(context).textTheme.bodyMedium!,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          l10n.makeSurePrinterOn,
                          style: Theme.of(context).textTheme.bodySmall!,
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    itemCount: _devices.length,
                    itemBuilder: (context, index) {
                      final device = _devices[index];
                      final isThisConnected =
                          _connectedDevice?.address == device.address;

                      return ListTile(
                        leading: Icon(
                          Icons.print_rounded,
                          color: isThisConnected
                              ? AppColors.success
                              : context.cTextMuted,
                        ),
                        title: Text(device.name ?? 'Unknown Printer'),
                        subtitle: Text(device.address ?? ''),
                        trailing: isThisConnected
                            ? const Icon(
                                Icons.check_circle_rounded,
                                color: AppColors.success,
                              )
                            : _isConnecting
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : TextButton(
                                onPressed: () => _connect(device),
                                child: Text(l10n.connect),
                              ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
