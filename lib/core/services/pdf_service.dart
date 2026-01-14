
import 'dart:typed_data';
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:intl/intl.dart';
import '../../features/quotes/domain/entities/quote.dart';
import '../../features/orders/domain/entities/order_entity.dart';
import '../../features/contracts/domain/entities/contract_entity.dart';

class PdfService {
  Future<Uint8List> generateQuotePdf(Quote quote, {bool isCommercial = false}) async {
    final pdf = pw.Document();
    
    // Load font if necessary, or use standard
    // final font = await PdfGoogleFonts.nunitoExtraLight();
    
    final currencyFormat = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');
    final dateFormat = DateFormat('dd/MM/yyyy');

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) => [
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Header
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('IYH', style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold)),
                  pw.Text(isCommercial ? 'ESPELHO DE PEDIDO' : 'ORÇAMENTO', style: pw.TextStyle(fontSize: 20, color: PdfColors.grey)),
                ],
              ),
              pw.Divider(),
              pw.SizedBox(height: 20),
              
              // Info
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                   pw.Column(
                     crossAxisAlignment: pw.CrossAxisAlignment.start,
                     children: [
                       pw.Text('Cliente:', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                       pw.Text(quote.clientName),
                     ]
                   ),
                   pw.Column(
                     crossAxisAlignment: pw.CrossAxisAlignment.end,
                     children: [
                       pw.Text('Código: ${quote.code}'),
                       pw.Text('Data: ${dateFormat.format(quote.createdAt)}'),
                       if (quote.planName != null)
                          pw.Text('Plano: ${quote.planName}'),
                       pw.Text('Status: ${_getStatusLabel(quote.status)}'),
                     ]
                   ),
                ],
              ),
              pw.SizedBox(height: 40),
              
              // Table Header
              pw.Container(
                color: PdfColors.grey200,
                padding: const pw.EdgeInsets.all(8),
                child: pw.Row(
                  children: [
                    pw.Expanded(flex: 4, child: pw.Text('Produto/Serviço', style: pw.TextStyle(fontWeight: pw.FontWeight.bold))),
                    pw.Expanded(flex: 1, child: pw.Text('Qtd', textAlign: pw.TextAlign.center, style: pw.TextStyle(fontWeight: pw.FontWeight.bold))),
                    // Hide prices if commercial
                    if (!isCommercial) ...[
                      pw.Expanded(flex: 2, child: pw.Text('Unitário', textAlign: pw.TextAlign.right, style: pw.TextStyle(fontWeight: pw.FontWeight.bold))),
                      pw.Expanded(flex: 2, child: pw.Text('Total', textAlign: pw.TextAlign.right, style: pw.TextStyle(fontWeight: pw.FontWeight.bold))),
                    ] else
                      pw.Spacer(flex: 4), // Fill space or just leave empty
                  ],
                ),
              ),
              
              // Items
              ...quote.items.map((item) {
                return pw.Container(
                  padding: const pw.EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                  decoration: const pw.BoxDecoration(border: pw.Border(bottom: pw.BorderSide(color: PdfColors.grey300))),
                  child: pw.Row(
                    children: [
                      pw.Expanded(flex: 4, child: pw.Text(item.productName)),
                      pw.Expanded(flex: 1, child: pw.Text(item.quantity.toString(), textAlign: pw.TextAlign.center)),
                      if (!isCommercial) ...[
                        pw.Expanded(flex: 2, child: pw.Text(currencyFormat.format(item.unitPrice), textAlign: pw.TextAlign.right)),
                        pw.Expanded(flex: 2, child: pw.Text(currencyFormat.format(item.total), textAlign: pw.TextAlign.right)),
                      ] else
                        pw.Spacer(flex: 4),
                    ],
                  ),
                );
              }),
              
              pw.SizedBox(height: 20),
              
              // Totals (Only in Analytical)
              if (!isCommercial)
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.end,
                  children: [
                    pw.Text('Total Geral:', style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
                    pw.SizedBox(width: 20),
                    pw.Text(currencyFormat.format(quote.totalAmount), style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold, color: PdfColors.blue900)),
                  ],
                ),
              
              pw.SizedBox(height: 40),
              
              // Footer
              pw.Divider(),
              pw.Center(
                child: pw.Text('Obrigado pela preferência!', style: const pw.TextStyle(color: PdfColors.grey)),
              ),
            ],
          )
        ],
      ),
    );

    return pdf.save();
  }
  
  Future<Uint8List> generateOrderPdf(OrderEntity order, {bool isCommercial = false}) async {
    final pdf = pw.Document();
    
    final currencyFormat = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');
    final dateFormat = DateFormat('dd/MM/yyyy');

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) => [
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Header
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('IYH', style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold)),
                  pw.Text(isCommercial ? 'ESPELHO DE PEDIDO' : 'PEDIDO', style: pw.TextStyle(fontSize: 20, color: PdfColors.grey)),
                ],
              ),
              pw.Divider(),
              pw.SizedBox(height: 10),
              
              // New Dates Section (Analytical Only)
              if (!isCommercial) ...[
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
                  children: [
                    if (order.budgetDate != null)
                      _buildDateInfo('Data Orçamento', dateFormat.format(order.budgetDate!)),
                    if (order.restockDate != null)
                      _buildDateInfo('Data Reposição', dateFormat.format(order.restockDate!)),
                    if (order.periodClosingDate != null)
                      _buildDateInfo('Fechamento Período', dateFormat.format(order.periodClosingDate!)),
                  ],
                ),
                pw.SizedBox(height: 10),
                pw.Divider(color: PdfColors.grey300),
                pw.SizedBox(height: 10),
              ],

              // Info
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                   pw.Column(
                     crossAxisAlignment: pw.CrossAxisAlignment.start,
                     children: [
                       pw.Text('Cliente:', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                       pw.Text(order.clientName),
                       if (order.quoteId != null) ...[
                          pw.SizedBox(height: 4),
                          pw.Text('Ref. Orçamento: #${order.quoteId ?? ""}', style: const pw.TextStyle(color: PdfColors.grey700, fontSize: 10)),
                       ]
                     ]
                   ),
                   pw.Column(
                     crossAxisAlignment: pw.CrossAxisAlignment.end,
                     children: [
                       pw.Text('Pedido: ${order.id.substring(0, 8).toUpperCase()}'), 
                       pw.Text('Emissão: ${dateFormat.format(order.createdAt)}'),
                       if (order.deliveryDate != null)
                          pw.Text('Previsão Entrega: ${dateFormat.format(order.deliveryDate!)}'),
                       pw.Text('Status: ${order.status}'),
                     ]
                   ),
                ],
              ),
              pw.SizedBox(height: 30),
              
              // Table Header
              pw.Container(
                color: PdfColors.grey200,
                padding: const pw.EdgeInsets.all(8),
                child: pw.Row(
                  children: [
                    pw.Expanded(flex: 4, child: pw.Text('Produto/Serviço', style: pw.TextStyle(fontWeight: pw.FontWeight.bold))),
                    pw.Expanded(flex: 1, child: pw.Text('Qtd', textAlign: pw.TextAlign.center, style: pw.TextStyle(fontWeight: pw.FontWeight.bold))),
                    if (!isCommercial) ...[
                      pw.Expanded(flex: 2, child: pw.Text('Unitário', textAlign: pw.TextAlign.right, style: pw.TextStyle(fontWeight: pw.FontWeight.bold))),
                      pw.Expanded(flex: 2, child: pw.Text('Total', textAlign: pw.TextAlign.right, style: pw.TextStyle(fontWeight: pw.FontWeight.bold))),
                    ] else
                       pw.Spacer(flex: 4),
                  ],
                ),
              ),
              
              // Items
              ...order.items.map((item) {
                return pw.Container(
                  padding: const pw.EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                  decoration: const pw.BoxDecoration(border: pw.Border(bottom: pw.BorderSide(color: PdfColors.grey300))),
                  child: pw.Row(
                    children: [
                      pw.Expanded(flex: 4, child: pw.Text(item.productName)),
                      pw.Expanded(flex: 1, child: pw.Text(item.quantity.toString(), textAlign: pw.TextAlign.center)),
                      if (!isCommercial) ...[
                        pw.Expanded(flex: 2, child: pw.Text(currencyFormat.format(item.unitPrice), textAlign: pw.TextAlign.right)),
                        pw.Expanded(flex: 2, child: pw.Text(currencyFormat.format(item.total), textAlign: pw.TextAlign.right)),
                      ] else 
                        pw.Spacer(flex: 4),
                    ],
                  ),
                );
              }),
              
              pw.SizedBox(height: 20),
              
              // Totals
              if (!isCommercial)
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.end,
                  children: [
                    pw.Text('Total Geral:', style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
                    pw.SizedBox(width: 20),
                    pw.Text(currencyFormat.format(order.totalValue), style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold, color: PdfColors.blue900)),
                  ],
                ),
              
              pw.SizedBox(height: 40),
              
              // Footer
              pw.Divider(),
              pw.Center(
                child: pw.Text('Obrigado pela preferência!', style: const pw.TextStyle(color: PdfColors.grey)),
              ),
            ],
          )
        ],
      ),
    );

    return pdf.save();
  }

  pw.Widget _buildDateInfo(String label, String date) {
    return pw.Column(
      children: [
        pw.Text(label, style: pw.TextStyle(fontSize: 9, color: PdfColors.grey700)),
        pw.Text(date, style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
      ],
    );
  }

  Future<Uint8List> generateContractPdf(ContractEntity contract) async {
    final pdf = pw.Document();
    
    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (pw.Context context) => [
          // Header with Title
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.center,
            children: [
              pw.Text('IYH', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 24, color: PdfColors.blue900)),
              pw.SizedBox(height: 4),
              pw.Text('In Your Hands - Instrumentos e Acessórios', style: pw.TextStyle(fontSize: 10, color: PdfColors.grey700)),
              pw.SizedBox(height: 20),
              pw.Text('CONTRATO DE PRESTAÇÃO DE SERVIÇOS', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 16)),
              pw.SizedBox(height: 8),
              pw.Text(contract.title.toUpperCase(), style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 10),
              pw.Divider(thickness: 2),
              pw.SizedBox(height: 20),
            ],
          ),
          
          // Content split into paragraphs to allow page breaking
          ...contract.content
              .replaceAll('[RAZÃO SOCIAL]', contract.clientName)
              .replaceAll('[CIDADE/UF]', 'São José dos Pinhais - PR')
              .replaceAll('[DATA]', DateFormat('dd/MM/yyyy').format(DateTime.now()))
              .replaceAll('–', '-') // Replace EN DASH with standard hyphen
              .split('\n')
              .map((line) => pw.Paragraph(
                    text: line.trim(),
                    textAlign: pw.TextAlign.justify,
                    style: const pw.TextStyle(fontSize: 11, lineSpacing: 1.5),
                  )),
          
          pw.SizedBox(height: 30),
          
          // Signatures in a non-split block
          pw.Wrap(
            alignment: pw.WrapAlignment.center,
            children: [
               pw.Column(
                  mainAxisSize: pw.MainAxisSize.min,
                  children: [
                    pw.Container(width: 180, height: 1, color: PdfColors.black),
                    pw.SizedBox(height: 4),
                    pw.Text('CONTRATANTE', style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold)),
                    pw.Text(contract.clientName, style: const pw.TextStyle(fontSize: 9)),
                  ]
                ),
                pw.SizedBox(width: 40),
                pw.Column(
                  mainAxisSize: pw.MainAxisSize.min,
                  children: [
                    pw.Container(width: 180, height: 1, color: PdfColors.black),
                    pw.SizedBox(height: 4),
                    pw.Text('CONTRATADA', style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold)),
                    pw.Text('IYH', style: const pw.TextStyle(fontSize: 9)),
                  ]
                ),
            ]
          ),
        ],
      ),
    );

    return pdf.save();
  }


  String _getStatusLabel(String status) {
    switch (status) {
      case 'PENDING': return 'Pendente';
      case 'APPROVED': return 'Aprovado';
      case 'CONVERTED': return 'Faturado';
      case 'DECLINED': return 'Recusado';
      default: return status;
    }
  }
}
