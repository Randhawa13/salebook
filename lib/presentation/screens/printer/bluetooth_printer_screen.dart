import 'dart:async';

import 'package:bluetooth_print/bluetooth_print_model.dart' as bt;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_radius.dart';
import '../../../core/extensions/theme_extensions.dart';
import '../../../core/utils/network_escpos_printer.dart';
import '../../../core/utils/platform_info.dart';
import '../../../core/utils/thermal_printer_service.dart';
import '../../../data/models/company_model.dart';
import '../../../data/models/invoice_model.dart';
import '../../../domain/providers/bill_language_provider.dart';
import '../../../generated/app_localizations.dart';

/// Unified thermal printer setup screen.
///
/// Mobile (Android/iOS): scans and connects to Bluetooth thermal
/// printers via the `bluetooth_print` plugin.
/// Desktop (Windows/macOS/Linux): connects to a network thermal
/// printer reachable on the LAN over raw TCP (default port 9100).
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

  // Bluetooth state (mobile)
  List<bt.BluetoothDevice> _devices = const [];
  bool _isScanning = false;
  bool _isConnecting = false;
  bt.BluetoothDevice? _connectedBluetoothDevice;
  bool _isBluetoothConnected = false;
  Timer? _bluetoothConnectionTimer;
  StreamSubscription<List<bt.BluetoothDevice>>? _scanSubscription;

  // Network state (desktop)
  NetworkPrinterEndpoint? _savedEndpoint;
  bool _isNetworkConnecting = false;
  final _hostController = TextEditingController();
  final _portController = TextEditingController(text: '9100');
  final _labelController = TextEditingController();

  bool _isPrinting = false;
  int _paperWidth = 58;

  static const _paperWidthKey = 'thermal_paper_width';

  bool get _isMobile => PlatformInfo.isMobile;

  @override
  void initState() {
    super.initState();
    _loadPaperWidth();
    if (_isMobile) {
      _initBluetooth();
    } else {
      _initNetwork();
    }
  }

  @override
  void dispose() {
    _bluetoothConnectionTimer?.cancel();
    _scanSubscription?.cancel();
    _hostController.dispose();
    _portController.dispose();
    _labelController.dispose();
    super.dispose();
  }

  // ----- Shared prefs -----

  Future<void> _loadPaperWidth() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() => _paperWidth = prefs.getInt(_paperWidthKey) ?? 58);
  }

  Future<void> _savePaperWidth(int width) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_paperWidthKey, width);
    if (mounted) setState(() => _paperWidth = width);
  }

  // ----- Bluetooth (mobile) -----

  Future<void> _initBluetooth() async {
    await _checkBluetoothConnection();
    _bluetoothConnectionTimer = Timer.periodic(
      const Duration(seconds: 3),
      (_) => _checkBluetoothConnection(),
    );
    final granted = await _printerService.requestBluetoothPermissions();
    if (granted) {
      await _startBluetoothScan();
    } else if (mounted) {
      final l10n = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.bluetoothPermissionRequired)),
      );
    }
  }

  Future<void> _checkBluetoothConnection() async {
    final connected = await _printerService.isBluetoothConnected;
    if (mounted) {
      setState(() => _isBluetoothConnected = connected ?? false);
    }
  }

  Future<void> _startBluetoothScan() async {
    setState(() {
      _isScanning = true;
      _devices = const [];
    });
    await _printerService.startBluetoothScan();
    _scanSubscription?.cancel();
    _scanSubscription = _printerService.scanResults.listen((devices) {
      if (mounted) setState(() => _devices = devices);
    });
    await Future.delayed(const Duration(seconds: 5));
    if (mounted) setState(() => _isScanning = false);
  }

  Future<void> _connectBluetooth(bt.BluetoothDevice device) async {
    setState(() => _isConnecting = true);
    final success = await _printerService.connectBluetooth(device);
    if (!mounted) return;
    setState(() {
      _isConnecting = false;
      _connectedBluetoothDevice = success ? device : null;
      _isBluetoothConnected = success;
    });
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

  Future<void> _disconnectBluetooth() async {
    await _printerService.disconnectBluetooth();
    if (mounted) {
      setState(() {
        _connectedBluetoothDevice = null;
        _isBluetoothConnected = false;
      });
    }
  }

  // ----- Network (desktop) -----

  Future<void> _initNetwork() async {
    final saved = await _printerService.loadSavedNetworkEndpoint();
    if (!mounted) return;
    if (saved != null) {
      _savedEndpoint = saved;
      _hostController.text = saved.host;
      _portController.text = saved.port.toString();
      _labelController.text = saved.label ?? '';
    }
  }

  Future<void> _connectNetwork() async {
    final host = _hostController.text.trim();
    final port = int.tryParse(_portController.text.trim()) ?? 9100;
    if (host.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter the printer IP address or hostname.')),
      );
      return;
    }
    setState(() => _isNetworkConnecting = true);
    final ep = NetworkPrinterEndpoint(
      host: host,
      port: port,
      label: _labelController.text.trim().isEmpty
          ? null
          : _labelController.text.trim(),
    );
    final success = await _printerService.connectNetwork(ep);
    if (!mounted) return;
    setState(() {
      _isNetworkConnecting = false;
      if (success) _savedEndpoint = ep;
    });
    final l10n = AppLocalizations.of(context)!;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(success ? '${l10n.connected} ${ep.displayName}' : l10n.failedToConnect),
        backgroundColor: success ? AppColors.success : AppColors.danger,
      ),
    );
  }

  Future<void> _disconnectNetwork() async {
    await _printerService.disconnectNetwork();
    if (mounted) setState(() => _savedEndpoint = null);
  }

  // ----- Print -----

  Future<void> _printTest() async {
    setState(() => _isPrinting = true);
    final success = await _printerService.printTest();
    if (!mounted) return;
    setState(() => _isPrinting = false);
    final l10n = AppLocalizations.of(context)!;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(success ? l10n.testPagePrinted : l10n.printFailed),
        backgroundColor: success ? AppColors.success : AppColors.danger,
      ),
    );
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
    if (!mounted) return;
    setState(() => _isPrinting = false);
    final l10n = AppLocalizations.of(context)!;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(success ? l10n.invoicePrinted : l10n.printFailed),
        backgroundColor: success ? AppColors.success : AppColors.danger,
      ),
    );
  }

  // ----- Build -----

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.thermalPrinter)),
      body: _isMobile ? _buildMobileLayout(theme, l10n) : _buildDesktopLayout(theme, l10n),
    );
  }

  Widget _buildMobileLayout(ThemeData theme, AppLocalizations l10n) =>
      _buildConnectedBanner(
        icon: _isBluetoothConnected
            ? Icons.bluetooth_connected_rounded
            : Icons.bluetooth_disabled_rounded,
        label: _isBluetoothConnected
            ? (_connectedBluetoothDevice?.name ?? l10n.connected)
            : l10n.notConnected,
        isConnected: _isBluetoothConnected,
        onDisconnect: _isBluetoothConnected ? _disconnectBluetooth : null,
        child: Column(
          children: [
            _buildPaperWidthRow(),
            _buildPrimaryActions(
              l10n: l10n,
              primaryLabel: _isScanning ? l10n.scanning : l10n.scanDevices,
              onPrimary: _isScanning ? null : _startBluetoothScan,
              primaryIsLoading: _isScanning,
              showTestButton: _isBluetoothConnected,
            ),
            if (widget.invoice != null && _isBluetoothConnected)
              _buildPrintInvoiceButton(l10n),
            const SizedBox(height: 16),
            _buildDeviceListHeader(l10n),
            Expanded(child: _buildBluetoothDeviceList(l10n, theme)),
          ],
        ),
      );

  Widget _buildDesktopLayout(ThemeData theme, AppLocalizations l10n) {
    final connected = _savedEndpoint != null && _printerService.networkPrinter.isConnected;
    return _buildConnectedBanner(
      icon: connected
          ? Icons.print_rounded
          : Icons.print_disabled_rounded,
      label: connected
          ? (_savedEndpoint?.displayName ?? l10n.connected)
          : l10n.notConnected,
      isConnected: connected,
      onDisconnect: connected ? _disconnectNetwork : null,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildPaperWidthRow(),
            const SizedBox(height: 8),
            _buildNetworkForm(l10n),
            const SizedBox(height: 12),
            _buildPrimaryActions(
              l10n: l10n,
              primaryLabel: connected ? l10n.disconnect : l10n.connect,
              onPrimary: connected ? _disconnectNetwork : _connectNetwork,
              primaryIsLoading: _isNetworkConnecting,
              showTestButton: connected,
            ),
            if (widget.invoice != null && connected) ...[
              const SizedBox(height: 12),
              _buildPrintInvoiceButton(l10n),
            ],
            const SizedBox(height: 24),
            _buildDesktopHelpCard(l10n),
          ],
        ),
      ),
    );
  }

  Widget _buildNetworkForm(AppLocalizations l10n) {
    return Card(
      elevation: 0,
      color: AppColors.primary.withValues(alpha: 0.04),
      shape: RoundedRectangleBorder(
        side: BorderSide(color: AppColors.primary.withValues(alpha: 0.18)),
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.router_rounded, size: 18),
                const SizedBox(width: 8),
                Text(
                  l10n.networkPrinter,
                  style: Theme.of(context).textTheme.titleSmall!.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _hostController,
              decoration: InputDecoration(
                labelText: l10n.printerHost,
                hintText: '192.168.1.200',
                border: const OutlineInputBorder(),
                isDense: true,
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _portController,
                    decoration: InputDecoration(
                      labelText: l10n.printerPort,
                      border: const OutlineInputBorder(),
                      isDense: true,
                    ),
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: TextField(
                    controller: _labelController,
                    decoration: InputDecoration(
                      labelText: l10n.printerLabel,
                      border: const OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDesktopHelpCard(AppLocalizations l10n) {
    return Card(
      elevation: 0,
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.info_outline_rounded, size: 18),
                const SizedBox(width: 8),
                Text(
                  l10n.desktopPrinterHelpTitle,
                  style: Theme.of(context).textTheme.titleSmall!.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              l10n.desktopPrinterHelpBody,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildConnectedBanner({
    required IconData icon,
    required String label,
    required bool isConnected,
    required VoidCallback? onDisconnect,
    required Widget child,
  }) {
    final color = isConnected ? AppColors.success : AppColors.warning;
    return Column(
      children: [
        Container(
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: color),
          ),
          child: Row(
            children: [
              Icon(icon, color: color, size: 28),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.titleSmall!.copyWith(
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (onDisconnect != null)
                TextButton(
                  onPressed: onDisconnect,
                  child: Text(AppLocalizations.of(context)!.disconnect),
                ),
            ],
          ),
        ),
        Expanded(child: child),
      ],
    );
  }

  Widget _buildPaperWidthRow() {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        children: [
          Icon(Icons.straighten_rounded, size: 18, color: context.cTextSecondary),
          const SizedBox(width: 8),
          Text(
            l10n.paperSizeLabel,
            style: Theme.of(context)
                .textTheme
                .bodyMedium!
                .copyWith(fontWeight: FontWeight.w500),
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
    );
  }

  Widget _buildPrimaryActions({
    required AppLocalizations l10n,
    required String primaryLabel,
    required VoidCallback? onPrimary,
    required bool primaryIsLoading,
    required bool showTestButton,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: ElevatedButton.icon(
              onPressed: onPrimary,
              icon: primaryIsLoading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.settings_input_antenna_rounded),
              label: Text(primaryLabel),
            ),
          ),
          if (showTestButton) ...[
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
    );
  }

  Widget _buildPrintInvoiceButton(AppLocalizations l10n) {
    return Padding(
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
    );
  }

  Widget _buildDeviceListHeader(AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          l10n.availableDevices,
          style: Theme.of(context)
              .textTheme
              .titleSmall!
              .copyWith(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget _buildBluetoothDeviceList(AppLocalizations l10n, ThemeData theme) {
    if (_devices.isEmpty && !_isScanning) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.bluetooth_searching_rounded,
              size: 48,
              color: context.cTextMuted,
            ),
            const SizedBox(height: 12),
            Text(l10n.noDevicesFound, style: theme.textTheme.bodyMedium),
            const SizedBox(height: 4),
            Text(l10n.makeSurePrinterOn, style: theme.textTheme.bodySmall),
          ],
        ),
      );
    }
    return ListView.builder(
      itemCount: _devices.length,
      itemBuilder: (context, index) {
        final device = _devices[index];
        final isThisConnected =
            _connectedBluetoothDevice?.address == device.address;
        return ListTile(
          leading: Icon(
            Icons.print_rounded,
            color: isThisConnected ? AppColors.success : context.cTextMuted,
          ),
          title: Text(device.name ?? 'Unknown Printer'),
          subtitle: Text(device.address ?? ''),
          trailing: isThisConnected
              ? const Icon(Icons.check_circle_rounded,
                  color: AppColors.success)
              : _isConnecting
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : TextButton(
                      onPressed: () => _connectBluetooth(device),
                      child: Text(l10n.connect),
                    ),
        );
      },
    );
  }
}
