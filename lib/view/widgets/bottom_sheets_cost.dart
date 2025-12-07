part of 'widgets.dart';

class BottomSheetCost extends StatelessWidget {
  final Costs cost;
  final String courierCode;

  const BottomSheetCost({
    super.key,
    required this.cost,
    required this.courierCode,
  });

  String _formatCurrency(int value) {
    final formatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp',
      decimalDigits: 2,
    );
    return formatter.format(value);
  }

  String _formatEtd(String? etd) {
    if (etd == null || etd.isEmpty) return "-";
    String cleanEtd = etd.replaceAll('day', '').replaceAll('days', '').replaceAll('Hari', '').trim();
    return "$cleanEtd hari";
  }

  String _getFullName(String code) {
    switch (code.toLowerCase()) {
      case 'jne':
        return "Jalur Nugraha Ekakurir (JNE)";
      case 'pos':
        return "POS Indonesia (POS)";
      case 'tiki':
        return "Citra Van Titipan Kilat (TIKI)";
      case 'lion':
        return "Lion Parcel (LION)";
      case 'sicepat':
        return "SiCepat Ekspres (SICEPAT)";
      default:
        return code.toUpperCase();
    }
  }

  @override
  Widget build(BuildContext context) {
    final titleStyle = GoogleFonts.poppins(
      fontWeight: FontWeight.w600,
      fontSize: 16,
      color: const Color(0xFF1565C0),
    );
    final subtitleStyle = GoogleFonts.poppins(
      color: Colors.grey[500],
      fontSize: 12,
    );
    final labelStyle = GoogleFonts.poppins(
      color: Colors.grey[600],
      fontSize: 14,
    );
    final valueStyle = GoogleFonts.poppins(
      color: Colors.black87,
      fontSize: 14,
      fontWeight: FontWeight.w500,
    );

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.blue[50],
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.local_shipping, color: Colors.blue[800], size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _getFullName(courierCode),
                      style: titleStyle,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      cost.service ?? "REG",
                      style: subtitleStyle,
                    ),
                  ],
                ),
              ),
              InkWell(
                onTap: () => Navigator.pop(context),
                child: const Icon(Icons.close, color: Colors.grey, size: 24),
              ),
            ],
          ),

          const SizedBox(height: 16),
          const Divider(thickness: 1, color: Color(0xFFEEEEEE)),
          const SizedBox(height: 16),

          _buildDetailRow("Nama Kurir", _getFullName(courierCode), labelStyle, valueStyle),
          const SizedBox(height: 12),
          _buildDetailRow("Kode", courierCode.toUpperCase(), labelStyle, valueStyle),
          const SizedBox(height: 12),
          _buildDetailRow("Layanan", cost.service ?? "-", labelStyle, valueStyle),
          const SizedBox(height: 12),
          _buildDetailRow("Deskripsi", cost.description ?? "Layanan Reguler", labelStyle, valueStyle),
          const SizedBox(height: 12),
          _buildDetailRow("Biaya", _formatCurrency(cost.cost ?? 0), labelStyle, valueStyle),
          const SizedBox(height: 12),
          _buildDetailRow("Estimasi Pengiriman", _formatEtd(cost.etd), labelStyle, valueStyle),
          
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, TextStyle labelStyle, TextStyle valueStyle) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 140, 
          child: Text(label, style: labelStyle),
        ),
        const Text(": ", style: TextStyle(color: Colors.grey)), 
        Expanded(
          child: Text(value, style: valueStyle),
        ),
      ],
    );
  }
}