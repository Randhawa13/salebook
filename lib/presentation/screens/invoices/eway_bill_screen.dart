import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import '../../../core/constants/app_radius.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../data/enums/gst_type.dart';
import '../../../data/models/invoice_model.dart';
import '../../../domain/providers/company_provider.dart';
import '../../../generated/app_localizations.dart';

class EwayBillScreen extends ConsumerStatefulWidget {
  final InvoiceModel? invoice;

  const EwayBillScreen({super.key, this.invoice});

  @override
  ConsumerState<EwayBillScreen> createState() => _EwayBillScreenState();
}

class _EwayBillScreenState extends ConsumerState<EwayBillScreen> {
  final _ewayController = TextEditingController();
  final _vehicleController = TextEditingController();
  final _transportController = TextEditingController();
  final _fromPincodeController = TextEditingController();
  final _toPincodeController = TextEditingController();
  final _distanceController = TextEditingController(text: '0');
  String _transportMode = 'Road';

  final _modes = ['Road', 'Rail', 'Air', 'Ship'];

  @override
  void initState() {
    super.initState();
    if (widget.invoice != null) {
      _ewayController.text = widget.invoice!.ewayBillNumber ?? '';
      _vehicleController.text = widget.invoice!.vehicleNumber ?? '';
      _transportController.text = widget.invoice!.transportMode ?? '';
    }
  }

  @override
  void dispose() {
    _ewayController.dispose();
    _vehicleController.dispose();
    _transportController.dispose();
    _fromPincodeController.dispose();
    _toPincodeController.dispose();
    _distanceController.dispose();
    super.dispose();
  }

  Map<String, dynamic> _buildEwayBillJson() {
    final company = ref.read(companyProvider);
    final inv = widget.invoice;

    return {
      'version': '1.0.2212',
      'billLists': [
        {
          'userGstin': company?.gstin ?? '',
          'supplyType': 'O',
          'subSupplyType': '1',
          'docType': 'INV',
          'docNo': inv?.invoiceNumber ?? 'TEMP-001',
          'docDate': inv != null
              ? '${inv.date.day.toString().padLeft(2, '0')}/${inv.date.month.toString().padLeft(2, '0')}/${inv.date.year}'
              : '',
          'fromGstin': company?.gstin ?? '',
          'fromTrdName': company?.name ?? '',
          'fromAddr1': company?.address ?? '',
          'fromPlace': company?.state ?? '',
          'fromPincode': int.tryParse(_fromPincodeController.text) ?? 0,
          'fromStateCode': int.tryParse(
            company?.gstin?.substring(0, 2) ?? '07',
          ),
          'toGstin': inv?.customerGstin ?? 'URP',
          'toTrdName': inv?.customerName ?? '',
          'toAddr1': '',
          'toPlace': '',
          'toPincode': int.tryParse(_toPincodeController.text) ?? 0,
          'toStateCode': int.tryParse(
            inv?.customerGstin?.substring(0, 2) ?? '07',
          ),
          'totalValue': inv?.subTotal ?? 0,
          'cgstValue': inv?.totalCgst ?? 0,
          'sgstValue': inv?.totalSgst ?? 0,
          'igstValue': inv?.totalIgst ?? 0,
          'cessValue': 0,
          'TotNonAdValVal': 0,
          'OthValue': inv?.roundOff ?? 0,
          'totInvValue': inv?.totalAmount ?? 0,
          'transMode': _transportMode == 'Road'
              ? '1'
              : _transportMode == 'Rail'
              ? '2'
              : _transportMode == 'Air'
              ? '3'
              : '4',
          'transDistance': _distanceController.text,
          'transporterName': _transportController.text,
          'transporterId': '',
          'transDocNo': '',
          'transDocDate': '',
          'vehicleNo': _vehicleController.text.toUpperCase(),
          'vehicleType': 'R',
          'itemList':
              inv?.items
                  .map(
                    (item) => {
                      'productName': item.productName,
                      'productDesc': item.productName,
                      'hsnCode': item.hsnCode ?? '',
                      'quantity': item.quantity,
                      'qtyUnit': 'PCS',
                      'taxableAmount': item.amount,
                      'cgstRate': inv.gstType == GstType.igst.name ? 0 : item.gstRate / 2,
                      'sgstRate': inv.gstType == GstType.igst.name ? 0 : item.gstRate / 2,
                      'igstRate': inv.gstType == GstType.igst.name ? item.gstRate : 0,
                      'cessRate': 0,
                    },
                  )
                  .toList() ??
              [],
        },
      ],
    };
  }

  Map<String, dynamic> _buildEInvoiceJson() {
    final company = ref.read(companyProvider);
    final inv = widget.invoice;

    return {
      'Version': '1.1',
      'TranDtls': {
        'TaxSch': 'GST',
        'SupTyp': 'B2B',
        'RegRev': 'N',
        'EcmGstin': null,
        'IgstOnIntra': 'N',
      },
      'DocDtls': {
        'Typ': 'INV',
        'No': inv?.invoiceNumber ?? 'TEMP-001',
        'Dt': inv != null
            ? '${inv.date.year}-${inv.date.month.toString().padLeft(2, '0')}-${inv.date.day.toString().padLeft(2, '0')}'
            : '',
      },
      'SellerDtls': {
        'Gstin': company?.gstin ?? '',
        'LglNm': company?.name ?? '',
        'TrdNm': company?.name ?? '',
        'Addr1': company?.address ?? '',
        'Loc': company?.state ?? '',
        'Pin': int.tryParse(company?.pincode ?? '') ?? 0,
        'Stcd': company?.gstin?.substring(0, 2) ?? '07',
        'Ph': company?.phone ?? '',
        'Em': company?.email ?? '',
      },
      'BuyerDtls': {
        'Gstin': inv?.customerGstin ?? 'URP',
        'LglNm': inv?.customerName ?? '',
        'TrdNm': inv?.customerName ?? '',
        'Pos': inv?.customerGstin?.substring(0, 2) ?? '07',
        'Addr1': '',
        'Loc': '',
        'Pin': 0,
        'Stcd': inv?.customerGstin?.substring(0, 2) ?? '07',
      },
      'ValDtls': {
        'AssVal': inv?.subTotal ?? 0,
        'CgstVal': inv?.totalCgst ?? 0,
        'SgstVal': inv?.totalSgst ?? 0,
        'IgstVal': inv?.totalIgst ?? 0,
        'CesVal': 0,
        'StCesVal': 0,
        'Discount': inv?.discount ?? 0,
        'OthChrg': 0,
        'RndOffAmt': inv?.roundOff ?? 0,
        'TotInvVal': inv?.totalAmount ?? 0,
      },
      'ItemList':
          inv?.items
              .map(
                (item) => {
                  'SlNo': (inv.items.indexOf(item) + 1).toString(),
                  'PrdDesc': item.productName,
                  'IsServc': 'N',
                  'HsnCd': item.hsnCode ?? '',
                  'Qty': item.quantity,
                  'Unit': 'PCS',
                  'UnitPrice': item.rate,
                  'TotAmt': item.amount,
                  'Discount': 0,
                  'AssAmt': item.amount,
                  'GstRt': item.gstRate,
                  'CgstAmt': item.cgst,
                  'SgstAmt': item.sgst,
                  'IgstAmt': item.igst,
                },
              )
              .toList() ??
          [],
    };
  }

  Future<void> _shareJson(String fileName, Map<String, dynamic> data) async {
    final jsonString = const JsonEncoder.withIndent('  ').convert(data);
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/$fileName');
    await file.writeAsString(jsonString);
    await Share.shareXFiles([XFile(file.path)], text: fileName);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final company = ref.watch(companyProvider);
    final inv = widget.invoice;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.ewayBillEinvoice)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Invoice info card
            if (inv != null) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(
                    color: AppColors.primary.withValues(alpha: 0.3),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      inv.invoiceNumber,
                      style: Theme.of(context).textTheme.titleLarge!.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text('${l10n.billTo}: ${inv.customerName}'),
                    Text(
                      '${l10n.amount}: ${CurrencyFormatter.format(inv.totalAmount)}',
                    ),
                    Text(
                      '${l10n.date}: ${inv.date.day}/${inv.date.month}/${inv.date.year}',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],

            // Transport Details
            Text(
              l10n.transportDetails,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),

            DropdownButtonFormField<String>(
              value: _transportMode,
              decoration: InputDecoration(
                labelText: l10n.transportMode,
                border: const OutlineInputBorder(),
              ),
              items: _modes
                  .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                  .toList(),
              onChanged: (v) => setState(() => _transportMode = v!),
            ),
            const SizedBox(height: 12),

            TextFormField(
              controller: _vehicleController,
              decoration: InputDecoration(
                labelText: l10n.vehicleNumber,
                hintText: 'e.g. HR12AB1234',
                border: const OutlineInputBorder(),
                prefixIcon: const Icon(Icons.local_shipping_rounded),
              ),
              textCapitalization: TextCapitalization.characters,
            ),
            const SizedBox(height: 12),

            TextFormField(
              controller: _transportController,
              decoration: InputDecoration(
                labelText: l10n.transporterName,
                hintText: l10n.optional,
                border: const OutlineInputBorder(),
                prefixIcon: const Icon(Icons.business_rounded),
              ),
            ),
            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _fromPincodeController,
                    decoration: InputDecoration(
                      labelText: l10n.fromPincode,
                      border: const OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _toPincodeController,
                    decoration: InputDecoration(
                      labelText: l10n.toPincode,
                      border: const OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            TextFormField(
              controller: _distanceController,
              decoration: InputDecoration(
                labelText: l10n.approxDistanceKm,
                border: const OutlineInputBorder(),
                prefixIcon: const Icon(Icons.social_distance_rounded),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 12),

            TextFormField(
              controller: _ewayController,
              decoration: InputDecoration(
                labelText: l10n.ewayBillNumberIfGenerated,
                hintText: l10n.optional,
                border: const OutlineInputBorder(),
                prefixIcon: const Icon(Icons.receipt_long_rounded),
              ),
            ),

            const SizedBox(height: 24),

            // Export Buttons
            Text(
              l10n.generateJsonGst,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),

            _buildExportCard(
              'E-Way Bill JSON',
              'Upload to ewaybillgst.gov.in',
              Icons.local_shipping_rounded,
              AppColors.info,
              () => _shareJson(
                'EwayBill_${inv?.invoiceNumber ?? "TEMP"}.json',
                _buildEwayBillJson(),
              ),
            ),
            const SizedBox(height: 12),

            _buildExportCard(
              'E-Invoice JSON',
              'Upload to einvoice.gst.gov.in',
              Icons.receipt_rounded,
              AppColors.success,
              () => _shareJson(
                'EInvoice_${inv?.invoiceNumber ?? "TEMP"}.json',
                _buildEInvoiceJson(),
              ),
            ),

            const SizedBox(height: 24),

            // QR placeholder
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.warning.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(
                  color: AppColors.warning.withValues(alpha: 0.3),
                ),
              ),
              child: Column(
                children: [
                  const Icon(Icons.info_rounded, color: AppColors.warning),
                  const SizedBox(height: 8),
                  Text(
                    l10n.noteGstJsonUpload,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall!,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildExportCard(
    String title,
    String subtitle,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleLarge!.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodySmall!,
                    ),
                  ],
                ),
              ),
              Icon(Icons.share_rounded, size: 18, color: color.withValues(alpha: 0.5)),
            ],
          ),
        ),
      ),
    );
  }
}
