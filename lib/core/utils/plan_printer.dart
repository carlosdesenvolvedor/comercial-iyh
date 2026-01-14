
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:sistema_iyh/features/plans/domain/entities/plan_entity.dart';
import 'package:sistema_iyh/features/products/domain/entities/product.dart';
import 'package:http/http.dart' as http;

class PlanPrinter {
  static Future<void> printPlan(PlanEntity plan, List<Product> products) async {
    final pdf = pw.Document();

    // Filter products belonging to this plan
    final planProducts = products.where((p) => plan.productIds.contains(p.id)).toList();

    // Prepare images
    final List<Uint8List?> images = [];
    for (var product in planProducts) {
      if (product.imageUrl != null && product.imageUrl!.isNotEmpty) {
        try {
          final response = await http.get(Uri.parse(product.imageUrl!));
          if (response.statusCode == 200) {
            images.add(response.bodyBytes);
          } else {
            images.add(null);
          }
        } catch (e) {
          images.add(null);
        }
      } else {
        images.add(null);
      }
    }

    // Split products into chunks of 25 (5x5 grid per page)
    final chunks = _chunkList(planProducts, 25);
    final imageChunks = _chunkList(images, 25);

    for (int i = 0; i < chunks.length; i++) {
      final currentChunk = chunks[i];
      final currentImages = imageChunks[i];

      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(0),
          build: (pw.Context context) {
            return pw.Container(
              color: PdfColor.fromHex('#E0E0E0'),
              height: double.infinity,
              width: double.infinity,
              padding: const pw.EdgeInsets.all(32),
              child: pw.Stack(
                children: [
                  // Top Right Circle
                  pw.Positioned(
                    top: -40,
                    right: -40,
                    child: pw.Container(
                      width: 100,
                      height: 100,
                      decoration: const pw.BoxDecoration(
                        color: PdfColors.black,
                        shape: pw.BoxShape.circle,
                      ),
                    ),
                  ),
                  // Bottom Right Circle
                  pw.Positioned(
                    bottom: -10,
                    right: -10,
                    child: pw.Container(
                      width: 80,
                      height: 80,
                      decoration: const pw.BoxDecoration(
                        color: PdfColors.black,
                        shape: pw.BoxShape.circle,
                      ),
                    ),
                  ),

                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.center,
                    children: [
                      pw.Center(
                        child: pw.Column(
                          children: [
                            pw.Text(
                              'Produtos',
                              style: pw.TextStyle(
                                fontSize: 48,
                                fontWeight: pw.FontWeight.bold,
                                color: PdfColors.black,
                              ),
                            ),
                            pw.Container(
                              height: 3,
                              width: 180,
                              color: PdfColors.blue,
                              margin: const pw.EdgeInsets.only(top: 2, bottom: 40),
                            ),
                          ],
                        ),
                      ),
                      
                      pw.Wrap(
                        spacing: 12,
                        runSpacing: 25,
                        alignment: pw.WrapAlignment.start,
                        children: List.generate(currentChunk.length, (index) {
                          final product = currentChunk[index];
                          final imgBytes = currentImages[index];

                          return pw.Container(
                            width: 95,
                            child: pw.Column(
                              mainAxisSize: pw.MainAxisSize.min,
                              children: [
                                pw.Container(
                                  width: 90,
                                  height: 90,
                                  padding: const pw.EdgeInsets.all(4),
                                  decoration: pw.BoxDecoration(
                                    color: PdfColors.white,
                                    borderRadius: pw.BorderRadius.circular(2),
                                    boxShadow: const [
                                      pw.BoxShadow(
                                        color: PdfColors.grey400,
                                        blurRadius: 1,
                                        offset: PdfPoint(0.5, 0.5),
                                      )
                                    ],
                                  ),
                                  child: imgBytes != null
                                      ? pw.Image(pw.MemoryImage(imgBytes), fit: pw.BoxFit.contain)
                                      : pw.Center(
                                          child: pw.Text('Sem Foto', style: const pw.TextStyle(fontSize: 6)),
                                        ),
                                ),
                                pw.SizedBox(height: 6),
                                pw.Text(
                                  product.description,
                                  textAlign: pw.TextAlign.center,
                                  style: pw.TextStyle(
                                    fontSize: 7,
                                    fontWeight: pw.FontWeight.bold,
                                  ),
                                  maxLines: 2,
                                ),
                              ],
                            ),
                          );
                        }),
                      ),
                    ],
                  ),

                  // Footer overlay
                  pw.Positioned(
                    bottom: 0,
                    right: 0,
                    child: pw.Text(
                      'Gerado por IYH System - ${plan.name} - Página ${i + 1}/${chunks.length}',
                      style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      );
    }

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: 'Plano_${plan.name}.pdf',
    );
  }

  static List<List<T>> _chunkList<T>(List<T> list, int chunkSize) {
    List<List<T>> chunks = [];
    for (var i = 0; i < list.length; i += chunkSize) {
      chunks.add(list.sublist(i, i + chunkSize > list.length ? list.length : i + chunkSize));
    }
    return chunks;
  }
}
