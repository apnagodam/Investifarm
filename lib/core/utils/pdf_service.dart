import 'dart:io';
import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:open_file/open_file.dart';
import 'package:intl/intl.dart';

import 'package:investifarm/features/wallet/domain/entities/wallet_transactions_list_model.dart';
import 'package:investifarm/features/wallet/domain/entities/WalletStatementSummaryModel.dart';

class PdfService {
  // Function to generate wallet statement PDF
  static Future<void> generateWalletStatementPdf({
    required String walletType,
    required String fromDate,
    required String toDate,
    required List<WalletStatementDatum> transactions,
    required List<WalletStatementSummaryDatum>? summary,
    required BuildContext context,
  }) async {
    // Create PDF document
    final pdf = pw.Document();

    // Format dates for display
    final DateFormat displayDateFormat = DateFormat('dd MMM yyyy');
    DateTime parsedFromDate = DateTime.parse(fromDate);
    DateTime parsedToDate = DateTime.parse(toDate);

    // Determine wallet name based on type
    final walletName = walletType == "2" ? "Trade" : "Warehouse";

    // Add page to PDF document
    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (pw.Context context) {
          return [
            _buildHeader(walletName),
            pw.SizedBox(height: 20),
            _buildStatementInfo(
              fromDate: displayDateFormat.format(parsedFromDate),
              toDate: displayDateFormat.format(parsedToDate),
            ),
            pw.SizedBox(height: 20),
            if (summary != null && summary.isNotEmpty)
              _buildSummaryTable(summary),
            pw.SizedBox(height: 20),
            _buildTransactionTable(transactions),
          ];
        },
        footer: (context) =>
            _buildFooter(context.pageNumber, context.pagesCount),
      ),
    );

    // Save PDF
    try {
      final output = await _savePdf(pdf, walletName);

      if (output != null) {
        // Open the PDF file
        await OpenFile.open(output.path);

        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '$walletName wallet statement downloaded successfully',
            ),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        _showErrorMessage(context, 'Error saving PDF file');
      }
    } catch (e) {
      _showErrorMessage(context, 'Error generating PDF: \${e.toString()}');
    }
  }

  // Build header with company name and logo
  static pw.Widget _buildHeader(String walletName) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(
              'InvestiFarm',
              style: pw.TextStyle(fontSize: 28, fontWeight: pw.FontWeight.bold),
            ),
            pw.Text(
              'WALLET STATEMENT',
              style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold),
            ),
          ],
        ),
        pw.SizedBox(height: 10),
        pw.Text(
          '$walletName Wallet',
          style: pw.TextStyle(
            fontSize: 18,
            fontWeight: pw.FontWeight.bold,
            color: PdfColors.grey700,
          ),
        ),
        pw.SizedBox(height: 5),
        pw.Divider(),
      ],
    );
  }

  // Build statement info section with date range
  static pw.Widget _buildStatementInfo({
    required String fromDate,
    required String toDate,
  }) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        color: PdfColors.grey100,
        borderRadius: pw.BorderRadius.circular(5),
      ),
      child: pw.Row(
        children: [
          pw.Text(
            'Statement Period:',
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(width: 10),
          pw.Text('$fromDate to $toDate', style: const pw.TextStyle()),
        ],
      ),
    );
  }

  // Build summary table section with opening, credits, debits, and closing balances
  static pw.Widget _buildSummaryTable(
    List<WalletStatementSummaryDatum> summary,
  ) {
    String openingBalance = '0.00';
    String credits = '0.00';
    String debits = '0.00';
    String closingBalance = '0.00';

    // Extract values from summary
    for (var item in summary) {
      switch (item.type?.toLowerCase() ?? '') {
        case 'opening':
          openingBalance = _formatAmount(item.amount);
          break;
        case 'credit':
          credits = _formatAmount(item.amount);
          break;
        case 'debit':
          debits = _formatAmount(item.amount);
          break;
        case 'closing':
          closingBalance = _formatAmount(item.amount);
          break;
      }
    }

    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          'Statement Summary',
          style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold),
        ),
        pw.SizedBox(height: 10),
        pw.Container(
          decoration: pw.BoxDecoration(
            border: pw.Border.all(color: PdfColors.grey300),
            borderRadius: pw.BorderRadius.circular(5),
          ),
          child: pw.Table(
            border: pw.TableBorder.symmetric(
              inside: pw.BorderSide(color: PdfColors.grey300),
            ),
            children: [
              pw.TableRow(
                decoration: pw.BoxDecoration(color: PdfColors.grey200),
                children: [
                  _tableCellHeader('Opening Balance'),
                  _tableCellHeader('Total Credits'),
                  _tableCellHeader('Total Debits'),
                  _tableCellHeader('Closing Balance'),
                ],
              ),
              pw.TableRow(
                children: [
                  _tableCell('₹$openingBalance'),
                  _tableCell('₹$credits'),
                  _tableCell('₹$debits'),
                  _tableCell('₹$closingBalance', bold: true),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  // Build transaction table with all transactions
  static pw.Widget _buildTransactionTable(
    List<WalletStatementDatum> transactions,
  ) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          'Transactions',
          style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold),
        ),
        pw.SizedBox(height: 10),
        pw.Table(
          border: pw.TableBorder.all(color: PdfColors.grey300),
          columnWidths: {
            0: const pw.FlexColumnWidth(3), // Date
            1: const pw.FlexColumnWidth(6), // Description
            2: const pw.FlexColumnWidth(3), // Reference
            3: const pw.FlexColumnWidth(2), // Type
            4: const pw.FlexColumnWidth(2), // Amount
            5: const pw.FlexColumnWidth(2), // Balance
          },
          children: [
            // Table header
            pw.TableRow(
              decoration: pw.BoxDecoration(color: PdfColors.grey200),
              children: [
                _tableCellHeader('Date'),
                _tableCellHeader('Description'),
                _tableCellHeader('Reference'),
                _tableCellHeader('Type'),
                _tableCellHeader('Amount'),
                _tableCellHeader('Balance'),
              ],
            ),
            // Transaction rows
            ...transactions.map((transaction) {
              final isCredit =
                  (transaction.type?.toString().toLowerCase() ?? '') ==
                  'credit';
              final amount =
                  double.tryParse(transaction.amount.toString()) ?? 0;
              final absAmount = amount.abs();

              // Format date
              String dateStr = '';
              try {
                final date = DateTime.parse(transaction.date?.toString() ?? '');
                dateStr = DateFormat('dd MMM yyyy').format(date);
              } catch (e) {
                dateStr = transaction.date?.toString() ?? '';
              }

              return pw.TableRow(
                children: [
                  _tableCell(dateStr),
                  _tableCell(transaction.narration?.toString() ?? ''),
                  _tableCell(transaction.referenceNo?.toString() ?? ''),
                  _tableCell(
                    isCredit ? 'Credit' : 'Debit',
                    color: isCredit ? PdfColors.green700 : PdfColors.red700,
                  ),
                  _tableCell(
                    '₹${absAmount.toStringAsFixed(2)}',
                    color: isCredit ? PdfColors.green700 : PdfColors.red700,
                    alignment: pw.Alignment.centerRight,
                  ),
                  _tableCell(
                    '₹${(transaction.balance ?? 0).toString()}',
                    alignment: pw.Alignment.centerRight,
                  ),
                ],
              );
            }).toList(),
          ],
        ),
      ],
    );
  }

  // Footer with page numbers
  static pw.Widget _buildFooter(int currentPage, int totalPages) {
    return pw.Container(
      padding: const pw.EdgeInsets.only(top: 10),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            'Generated on ${DateFormat('dd MMM yyyy HH:mm').format(DateTime.now())}',
            style: const pw.TextStyle(fontSize: 10),
          ),
          pw.Text(
            'Page $currentPage of $totalPages',
            style: const pw.TextStyle(fontSize: 10),
          ),
        ],
      ),
    );
  }

  // Helper for creating table header cells
  static pw.Widget _tableCellHeader(String text) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(6),
      child: pw.Text(
        text,
        style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
        textAlign: pw.TextAlign.center,
      ),
    );
  }

  // Helper for creating table cells
  static pw.Widget _tableCell(
    String text, {
    bool bold = false,
    PdfColor? color,
    pw.Alignment alignment = pw.Alignment.center,
  }) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(6),
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontWeight: bold ? pw.FontWeight.bold : null,
          color: color,
        ),
        textAlign: alignment == pw.Alignment.centerRight
            ? pw.TextAlign.right
            : pw.TextAlign.left,
      ),
    );
  }

  // Helper for formatting amount values
  static String _formatAmount(dynamic amount) {
    if (amount == null) return '0.00';

    try {
      final numAmount = double.tryParse(amount.toString()) ?? 0;
      return numAmount.toStringAsFixed(2);
    } catch (e) {
      return '0.00';
    }
  } // Save PDF file to device storage

  static Future<File?> _savePdf(pw.Document pdf, String walletName) async {
    try {
      // Get document directory
      final dir = await getApplicationDocumentsDirectory();
      final timestamp = DateTime.now().millisecondsSinceEpoch;

      // Create file path with timestamp to avoid overwriting
      final file = File(
        '${dir.path}/${walletName.toLowerCase()}_wallet_statement_$timestamp.pdf',
      );

      // Write PDF data to file
      await file.writeAsBytes(await pdf.save());

      return file;
    } catch (e) {
      print('Error saving PDF: $e');
      return null;
    }
  }

  // Show error message
  static void _showErrorMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }
}
