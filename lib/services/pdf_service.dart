import 'dart:io';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:path_provider/path_provider.dart';
import 'package:intl/intl.dart';
import '../models/transaction_model.dart';

class PdfService {
  /// Generate a PDF invoice from a transaction
  Future<File> generateInvoice(TransactionModel transaction) async {
    final pdf = pw.Document();
    final dateFormat = DateFormat('MMM dd, yyyy hh:mm a');

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Container(
            padding: const pw.EdgeInsets.all(32),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                // Header
                pw.Container(
                  padding: const pw.EdgeInsets.only(bottom: 20),
                  decoration: const pw.BoxDecoration(
                    border: pw.Border(
                      bottom: pw.BorderSide(width: 2, color: PdfColors.teal),
                    ),
                  ),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        'FRAGRANCE DISPENSER',
                        style: pw.TextStyle(
                          fontSize: 28,
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColors.teal,
                        ),
                      ),
                      pw.SizedBox(height: 8),
                      pw.Text(
                        'Purchase Invoice',
                        style: const pw.TextStyle(
                          fontSize: 16,
                          color: PdfColors.grey700,
                        ),
                      ),
                    ],
                  ),
                ),
                
                pw.SizedBox(height: 30),
                
                // Invoice Information
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          'INVOICE DETAILS',
                          style: pw.TextStyle(
                            fontSize: 12,
                            fontWeight: pw.FontWeight.bold,
                            color: PdfColors.grey700,
                          ),
                        ),
                        pw.SizedBox(height: 8),
                        _buildInfoRow('Invoice #:', transaction.transactionId.substring(0, 8).toUpperCase()),
                        _buildInfoRow('Date:', dateFormat.format(transaction.timestamp)),
                        _buildInfoRow('Status:', transaction.paymentStatus.toUpperCase()),
                      ],
                    ),
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          'LOCATION',
                          style: pw.TextStyle(
                            fontSize: 12,
                            fontWeight: pw.FontWeight.bold,
                            color: PdfColors.grey700,
                          ),
                        ),
                        pw.SizedBox(height: 8),
                        pw.Text(
                          transaction.locationName,
                          style: const pw.TextStyle(
                            fontSize: 11,
                            color: PdfColors.grey800,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                
                pw.SizedBox(height: 40),
                
                // Transaction Details Table
                pw.Container(
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(color: PdfColors.grey400),
                    borderRadius: pw.BorderRadius.circular(8),
                  ),
                  child: pw.Table(
                    border: pw.TableBorder(
                      horizontalInside: pw.BorderSide(color: PdfColors.grey300),
                    ),
                    children: [
                      // Table Header
                      pw.TableRow(
                        decoration: const pw.BoxDecoration(
                          color: PdfColors.teal50,
                        ),
                        children: [
                          _buildTableCell('ITEM', isHeader: true),
                          _buildTableCell('QUANTITY', isHeader: true, alignment: pw.Alignment.center),
                          _buildTableCell('PRICE/UNIT', isHeader: true, alignment: pw.Alignment.centerRight),
                          _buildTableCell('AMOUNT', isHeader: true, alignment: pw.Alignment.centerRight),
                        ],
                      ),
                      // Table Row
                      pw.TableRow(
                        children: [
                          _buildTableCell(transaction.scentName),
                          _buildTableCell('${transaction.numberOfPuffs} puffs', alignment: pw.Alignment.center),
                          _buildTableCell('\$${transaction.pricePerPuff.toStringAsFixed(2)}', alignment: pw.Alignment.centerRight),
                          _buildTableCell('\$${transaction.totalAmount.toStringAsFixed(2)}', alignment: pw.Alignment.centerRight),
                        ],
                      ),
                    ],
                  ),
                ),
                
                pw.SizedBox(height: 30),
                
                // Total Section
                pw.Align(
                  alignment: pw.Alignment.centerRight,
                  child: pw.Container(
                    width: 250,
                    padding: const pw.EdgeInsets.all(16),
                    decoration: pw.BoxDecoration(
                      color: PdfColors.teal50,
                      borderRadius: pw.BorderRadius.circular(8),
                      border: pw.Border.all(color: PdfColors.teal200),
                    ),
                    child: pw.Column(
                      children: [
                        pw.Row(
                          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                          children: [
                            pw.Text(
                              'Subtotal:',
                              style: const pw.TextStyle(
                                fontSize: 12,
                                color: PdfColors.grey800,
                              ),
                            ),
                            pw.Text(
                              '\$${transaction.totalAmount.toStringAsFixed(2)}',
                              style: const pw.TextStyle(
                                fontSize: 12,
                                color: PdfColors.grey800,
                              ),
                            ),
                          ],
                        ),
                        pw.SizedBox(height: 8),
                        pw.Divider(color: PdfColors.teal200),
                        pw.SizedBox(height: 8),
                        pw.Row(
                          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                          children: [
                            pw.Text(
                              'TOTAL:',
                              style: pw.TextStyle(
                                fontSize: 16,
                                fontWeight: pw.FontWeight.bold,
                                color: PdfColors.teal,
                              ),
                            ),
                            pw.Text(
                              '\$${transaction.totalAmount.toStringAsFixed(2)}',
                              style: pw.TextStyle(
                                fontSize: 16,
                                fontWeight: pw.FontWeight.bold,
                                color: PdfColors.teal,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                
                pw.Spacer(),
                
                // Footer
                pw.Container(
                  padding: const pw.EdgeInsets.only(top: 20),
                  decoration: const pw.BoxDecoration(
                    border: pw.Border(
                      top: pw.BorderSide(width: 1, color: PdfColors.grey400),
                    ),
                  ),
                  child: pw.Center(
                    child: pw.Column(
                      children: [
                        pw.Text(
                          'Thank you for your purchase!',
                          style: pw.TextStyle(
                            fontSize: 14,
                            fontWeight: pw.FontWeight.bold,
                            color: PdfColors.teal,
                          ),
                        ),
                        pw.SizedBox(height: 8),
                        pw.Text(
                          'For support, please contact support@fragrancedispenser.com',
                          style: const pw.TextStyle(
                            fontSize: 10,
                            color: PdfColors.grey600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );

    // Save PDF to file
    final output = await getTemporaryDirectory();
    final file = File('${output.path}/invoice_${transaction.transactionId}.pdf');
    await file.writeAsBytes(await pdf.save());
    
    return file;
  }

  /// Helper method to build info rows
  pw.Widget _buildInfoRow(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 4),
      child: pw.Row(
        children: [
          pw.Container(
            width: 80,
            child: pw.Text(
              label,
              style: pw.TextStyle(
                fontSize: 10,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.grey600,
              ),
            ),
          ),
          pw.Text(
            value,
            style: const pw.TextStyle(
              fontSize: 10,
              color: PdfColors.grey800,
            ),
          ),
        ],
      ),
    );
  }

  /// Helper method to build table cells
  pw.Widget _buildTableCell(String text, {bool isHeader = false, pw.Alignment? alignment}) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(12),
      alignment: alignment ?? pw.Alignment.centerLeft,
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontSize: isHeader ? 11 : 10,
          fontWeight: isHeader ? pw.FontWeight.bold : pw.FontWeight.normal,
          color: isHeader ? PdfColors.teal800 : PdfColors.grey800,
        ),
      ),
    );
  }

  /// Share the PDF invoice
  Future<void> shareInvoice(File pdfFile) async {
    try {
      await Printing.sharePdf(
        bytes: await pdfFile.readAsBytes(),
        filename: pdfFile.path.split('/').last,
      );
    } catch (e) {
      throw Exception('Failed to share invoice: $e');
    }
  }

  /// Print the PDF invoice
  Future<void> printInvoice(TransactionModel transaction) async {
    try {
      final pdfFile = await generateInvoice(transaction);
      await Printing.layoutPdf(
        onLayout: (PdfPageFormat format) async => await pdfFile.readAsBytes(),
      );
    } catch (e) {
      throw Exception('Failed to print invoice: $e');
    }
  }

  /// Save PDF to device storage
  Future<String> saveInvoiceToDevice(TransactionModel transaction) async {
    try {
      final pdfFile = await generateInvoice(transaction);
      
      // Get app documents directory
      final directory = await getApplicationDocumentsDirectory();
      final invoicesDir = Directory('${directory.path}/invoices');
      
      // Create invoices directory if it doesn't exist
      if (!await invoicesDir.exists()) {
        await invoicesDir.create(recursive: true);
      }
      
      // Copy file to permanent storage
      final savedFile = File('${invoicesDir.path}/invoice_${transaction.transactionId}.pdf');
      await pdfFile.copy(savedFile.path);
      
      return savedFile.path;
    } catch (e) {
      throw Exception('Failed to save invoice: $e');
    }
  }
}
