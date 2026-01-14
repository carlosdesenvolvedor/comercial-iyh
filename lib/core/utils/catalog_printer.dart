
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:sistema_iyh/features/plans/domain/entities/plan_entity.dart';
import 'package:sistema_iyh/features/products/domain/entities/product.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:sistema_iyh/features/plans/domain/entities/catalog_branding.dart';

class CatalogPrinter {
  static Future<void> printFullCatalog(List<PlanEntity> plans, List<Product> allProducts, {CatalogBranding? branding}) async {
    final pdf = await generateDocument(plans, allProducts, branding: branding);
    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: 'Catalogo_Completo_IYH.pdf',
    );
  }

  static Future<void> printInventoryCatalog(List<Product> allProducts, {CatalogBranding? branding}) async {
    final pdf = await generateDocument([], allProducts, branding: branding, isInventoryOnly: true);
    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: 'Catalogo_Produtos_IYH.pdf',
    );
  }

  static Future<pw.Document> generateDocument(List<PlanEntity> plans, List<Product> allProducts, {CatalogBranding? branding, bool isInventoryOnly = false}) async {
    // Load Unicode Fonts
    final font = await PdfGoogleFonts.robotoRegular();
    final fontBold = await PdfGoogleFonts.robotoBold();
    final pw.ThemeData theme = pw.ThemeData.withFont(
      base: font,
      bold: fontBold,
    );

    final pdf = pw.Document(theme: theme);
    final currencyFormat = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');
    final currentBranding = branding ?? const CatalogBranding();
    final primaryColor = PdfColor.fromHex(currentBranding.primaryColorHex);
    
    // Load images
    final logoImage = await rootBundle.load('assets/images/logo_iyh.png');
    final logoProvider = pw.MemoryImage(logoImage.buffer.asUint8List());

    // Overrides
    pw.ImageProvider? coverOverride;
    pw.ImageProvider? businessOverride;
    pw.ImageProvider? advantagesOverride;

    if (currentBranding.coverOverrideUrl.isNotEmpty) {
      try {
        final res = await http.get(Uri.parse(currentBranding.coverOverrideUrl));
        if (res.statusCode == 200) coverOverride = pw.MemoryImage(res.bodyBytes);
      } catch (_) {}
    }
    if (currentBranding.businessModelOverrideUrl.isNotEmpty) {
      try {
        final res = await http.get(Uri.parse(currentBranding.businessModelOverrideUrl));
        if (res.statusCode == 200) businessOverride = pw.MemoryImage(res.bodyBytes);
      } catch (_) {}
    }
    if (currentBranding.advantagesOverrideUrl.isNotEmpty) {
      try {
        final res = await http.get(Uri.parse(currentBranding.advantagesOverrideUrl));
        if (res.statusCode == 200) advantagesOverride = pw.MemoryImage(res.bodyBytes);
      } catch (_) {}
    }

    // Load branding images (only if not overridden)
    pw.ImageProvider business1Provider = logoProvider;
    pw.ImageProvider business2Provider = logoProvider;
    pw.ImageProvider advantagesProvider = logoProvider;

    pw.ImageProvider? coverBg;
    pw.ImageProvider? instBg;
    pw.ImageProvider? planBg;

    if (businessOverride == null) {
      if (currentBranding.businessModelImageUrl1.isNotEmpty) {
        try {
          final res = await http.get(Uri.parse(currentBranding.businessModelImageUrl1));
          if (res.statusCode == 200) business1Provider = pw.MemoryImage(res.bodyBytes);
        } catch (_) {}
      }
      if (currentBranding.businessModelImageUrl2.isNotEmpty) {
        try {
          final res = await http.get(Uri.parse(currentBranding.businessModelImageUrl2));
          if (res.statusCode == 200) business2Provider = pw.MemoryImage(res.bodyBytes);
        } catch (_) {}
      }
    }

    if (advantagesOverride == null) {
      if (currentBranding.advantagesImageUrl.isNotEmpty) {
        try {
          final res = await http.get(Uri.parse(currentBranding.advantagesImageUrl));
          if (res.statusCode == 200) advantagesProvider = pw.MemoryImage(res.bodyBytes);
        } catch (_) {}
      }
    }

    // Backgrounds
    if (currentBranding.coverBackgroundImageUrl.isNotEmpty) {
      try {
        final res = await http.get(Uri.parse(currentBranding.coverBackgroundImageUrl));
        if (res.statusCode == 200) coverBg = pw.MemoryImage(res.bodyBytes);
      } catch (_) {}
    }
    if (currentBranding.institutionalBackgroundImageUrl.isNotEmpty) {
      try {
        final res = await http.get(Uri.parse(currentBranding.institutionalBackgroundImageUrl));
        if (res.statusCode == 200) instBg = pw.MemoryImage(res.bodyBytes);
      } catch (_) {}
    }
    if (currentBranding.planPagesBackgroundImageUrl.isNotEmpty) {
      try {
        final res = await http.get(Uri.parse(currentBranding.planPagesBackgroundImageUrl));
        if (res.statusCode == 200) planBg = pw.MemoryImage(res.bodyBytes);
      } catch (_) {}
    }

    // Helper for piano keys with visibility check
    pw.Widget buildPiano() => currentBranding.showPianoKeys ? _buildPianoKeys() : pw.SizedBox(height: 10);

    // 1. CAPA
    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(0),
        build: (context) {
          if (coverOverride != null) {
            return pw.Image(coverOverride!, fit: pw.BoxFit.cover);
          }
          return pw.Container(
            color: PdfColors.black,
            child: pw.Stack(
              children: [
                if (coverBg != null) pw.Positioned.fill(child: pw.Image(coverBg, fit: pw.BoxFit.cover)),
                pw.Center(
                  child: pw.Column(
                    mainAxisAlignment: pw.MainAxisAlignment.center,
                    children: [
                      pw.Container(
                        width: 320,
                        height: 320,
                        decoration: pw.BoxDecoration(
                          shape: pw.BoxShape.circle,
                          border: pw.Border.all(color: PdfColors.white, width: 8),
                        ),
                        child: pw.Center(
                          child: pw.Padding(
                            padding: const pw.EdgeInsets.all(30),
                            child: pw.Image(logoProvider, fit: pw.BoxFit.contain),
                          ),
                        ),
                      ),
                      pw.SizedBox(height: 50),
                      pw.Text(
                        'IYH',
                        style: pw.TextStyle(
                          fontSize: 90,
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColors.white,
                          letterSpacing: 10,
                        ),
                      ),
                      pw.Text(
                        'IN YOUR HANDS',
                        style: pw.TextStyle(
                          fontSize: 22,
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColors.white,
                          letterSpacing: 3,
                        ),
                      ),
                    ],
                  ),
                ),
                pw.Positioned(
                  bottom: 40,
                  left: 40,
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text('Prepared by', style: pw.TextStyle(color: PdfColors.white, fontSize: 14)),
                      pw.Text(currentBranding.preparedBy, style: pw.TextStyle(color: PdfColors.white, fontSize: 18, fontWeight: pw.FontWeight.bold)),
                    ],
                  ),
                ),
                pw.Positioned(
                  bottom: 40,
                  right: 40,
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Text(currentBranding.contactPhone, style: pw.TextStyle(color: PdfColors.white, fontSize: 14)),
                      pw.Text(currentBranding.contactEmail, style: pw.TextStyle(color: PdfColors.white, fontSize: 14)),
                      pw.Text(currentBranding.contactInstagram, style: pw.TextStyle(color: PdfColors.white, fontSize: 14)),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );

    // 2. MODELO DE NEGÓCIO
    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(0),
        build: (context) {
          if (businessOverride != null) {
            return pw.FullPage(ignoreMargins: true, child: pw.Image(businessOverride, fit: pw.BoxFit.cover));
          }
          return pw.Container(
            color: PdfColor.fromHex('#F5F5F5'),
            child: pw.Stack(
              children: [
                if (instBg != null) pw.Positioned.fill(child: pw.Opacity(opacity: 0.3, child: pw.Image(instBg, fit: pw.BoxFit.cover))),
                pw.Positioned(top: 0, left: 0, right: 0, child: buildPiano()),
                pw.Positioned(bottom: 0, left: 0, right: 0, child: buildPiano()),
                
                pw.Padding(
                  padding: const pw.EdgeInsets.fromLTRB(40, 60, 40, 60),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        'Modelo de Negócio',
                        style: pw.TextStyle(fontSize: 50, fontWeight: pw.FontWeight.bold, color: PdfColors.black),
                      ),
                      pw.Container(height: 3, width: 220, color: primaryColor, margin: const pw.EdgeInsets.only(top: 4, bottom: 30)),
                      
                      pw.Row(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Expanded(
                            flex: 1,
                            child: pw.Container(
                              height: 250,
                              padding: const pw.EdgeInsets.all(20),
                              decoration: pw.BoxDecoration(
                                color: const PdfColor(1, 1, 1, 0.9),
                                borderRadius: pw.BorderRadius.circular(25),
                                border: pw.Border.all(color: primaryColor, width: 2),
                              ),
                              child: pw.Center(child: pw.Image(business1Provider, fit: pw.BoxFit.cover)),
                            ),
                          ),
                          pw.SizedBox(width: 30),
                          pw.Expanded(
                            flex: 1,
                            child: pw.Column(
                              crossAxisAlignment: pw.CrossAxisAlignment.start,
                              children: [
                                pw.Text('Modelo de Negócio:', style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold)),
                                pw.SizedBox(height: 15),
                                pw.Text(
                                  currentBranding.businessModelText,
                                  style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold),
                                ),
                                pw.SizedBox(height: 20),
                                _buildBulletItem('Você escolhe quais os produtos e quantidades deseja.', primaryColor),
                                _buildBulletItem('Pague apenas uma vez.', primaryColor),
                                _buildBulletItem('Abastecimento sem custo.', primaryColor),
                                _buildBulletItem('Reposição periódica de acordo com a saída.', primaryColor),
                              ],
                            ),
                          ),
                        ],
                      ),
                      pw.SizedBox(height: 40),
                      pw.Row(
                        children: [
                          pw.Expanded(
                            flex: 1,
                            child: pw.Text(
                              'Isso mesmo! De 30 em 30 dias o seu estoque é abastecido Sem Custo de acordo com a sua saída (vendas)!\n\n'
                              'Nossos pacotes estão divididos em planos de 5mil, 10mil, 15 mil, 20 mil, 30mil e 50mil reais!',
                              style: pw.TextStyle(fontSize: 18, color: PdfColors.grey800, fontWeight: pw.FontWeight.bold),
                            ),
                          ),
                          pw.SizedBox(width: 30),
                          pw.Expanded(
                            flex: 1,
                            child: pw.Container(
                              height: 200,
                              padding: const pw.EdgeInsets.all(30),
                              decoration: pw.BoxDecoration(
                                color: PdfColor.fromInt((primaryColor.toInt() & 0x00FFFFFF) | 0x22000000), // Faded tint
                                borderRadius: pw.BorderRadius.circular(25),
                              ),
                              child: pw.Center(
                                child: pw.Opacity(
                                  opacity: 0.5,
                                  child: pw.Image(business2Provider, fit: pw.BoxFit.cover),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                pw.Positioned(bottom: 20, right: 20, child: _buildBottomLogoBadge(logoProvider, primaryColor)),
              ],
            ),
          );
        },
      ),
    );

    // 3. VANTAGENS
    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(0),
        theme: theme,
        build: (context) {
          if (advantagesOverride != null) {
            return pw.FullPage(ignoreMargins: true, child: pw.Image(advantagesOverride, fit: pw.BoxFit.cover));
          }
          return pw.Container(
            color: PdfColors.black,
            child: pw.Stack(
              children: [
                if (instBg != null) pw.Positioned.fill(child: pw.Opacity(opacity: 0.3, child: pw.Image(instBg, fit: pw.BoxFit.cover))),
                pw.Positioned(top: 0, left: 0, right: 0, child: buildPiano()),
                pw.Positioned(bottom: 0, left: 0, right: 0, child: buildPiano()),
                
                pw.Padding(
                  padding: const pw.EdgeInsets.fromLTRB(40, 60, 40, 60),
                  child: pw.Column(
                    children: [
                      pw.Text(
                        'Vantagens!',
                        style: pw.TextStyle(fontSize: 50, fontWeight: pw.FontWeight.bold, color: PdfColors.white),
                      ),
                      pw.Container(height: 3, width: 220, color: primaryColor, margin: const pw.EdgeInsets.only(top: 4, bottom: 50)),
                      
                      pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
                        children: [
                          _buildAdvantageCard('Pontualidade', '✓', 'Não fique na mão com prazos de entrega.', advantagesProvider, primaryColor),
                          _buildAdvantageCard('Aproveite o período', '★', 'Concentre-se em seu negócio.', advantagesProvider, primaryColor),
                          _buildAdvantageCard('Maior Mix', '❖', 'Sem quantidade mínima de pedidos.', advantagesProvider, primaryColor),
                        ],
                      ),
                      pw.Spacer(),
                      pw.Container(
                        width: double.infinity,
                        padding: const pw.EdgeInsets.all(30),
                        decoration: pw.BoxDecoration(
                          color: const PdfColor(0.13, 0.13, 0.13, 0.8),
                          borderRadius: pw.BorderRadius.circular(20),
                          border: pw.Border.all(color: primaryColor, width: 1),
                        ),
                        child: pw.Column(
                          children: [
                            pw.Text(currentBranding.advantagesFooterTitle, style: pw.TextStyle(color: PdfColors.white, fontSize: 24, fontWeight: pw.FontWeight.bold)),
                            pw.SizedBox(height: 15),
                            pw.Text(currentBranding.advantagesFooterSubtitle, style: pw.TextStyle(color: PdfColors.white, fontSize: 18)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                pw.Positioned(bottom: 20, right: 20, child: _buildBottomLogoBadge(logoProvider, primaryColor)),
              ],
            ),
          );
        },
      ),
    );

    // 3.5 CUSTOM PAGES
    for (var customPage in currentBranding.customPages) {
      pw.ImageProvider? customBg;
      if (customPage.backgroundUrl.isNotEmpty) {
        try {
          final res = await http.get(Uri.parse(customPage.backgroundUrl));
          if (res.statusCode == 200) customBg = pw.MemoryImage(res.bodyBytes);
        } catch (_) {}
      }

      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(0),
          build: (context) => pw.Container(
            color: PdfColors.white,
            child: pw.Stack(
              alignment: pw.Alignment.center,
              children: [
                if (customBg != null) pw.Positioned.fill(child: pw.Image(customBg, fit: pw.BoxFit.cover)),
                pw.Center(
                  child: pw.Padding(
                    padding: const pw.EdgeInsets.all(60),
                    child: pw.Column(
                      mainAxisAlignment: pw.MainAxisAlignment.center,
                      crossAxisAlignment: pw.CrossAxisAlignment.center,
                      children: [
                        if (customPage.title.isNotEmpty) ...[
                          pw.Text(
                            customPage.title, 
                            textAlign: pw.TextAlign.center,
                            style: pw.TextStyle(fontSize: 45, fontWeight: pw.FontWeight.bold, color: PdfColors.black)
                          ),
                          pw.Container(height: 3, width: 150, color: primaryColor, margin: const pw.EdgeInsets.only(top: 8, bottom: 40)),
                        ],
                        if (customPage.content.isNotEmpty)
                          pw.Text(
                            customPage.content, 
                            textAlign: pw.TextAlign.center,
                            style: pw.TextStyle(fontSize: 20, color: PdfColors.grey900, height: 1.5)
                          ),
                      ],
                    ),
                  ),
                ),
                pw.Positioned(bottom: 20, right: 20, child: _buildBottomLogoBadge(logoProvider, primaryColor)),
              ],
            ),
          ),
        ),
      );
    }

    // 4. PLAN PAGES or INVENTORY PAGES
    if (isInventoryOnly) {
      final Map<String, Uint8List?> productImages = {};
      for (var product in allProducts) {
        if (product.imageUrl != null && product.imageUrl!.isNotEmpty) {
          try {
            final response = await http.get(Uri.parse(product.imageUrl!));
            if (response.statusCode == 200) productImages[product.id] = response.bodyBytes;
          } catch (_) {}
        }
      }

      final productChunks = _chunkList(allProducts, 24);

      for (int i = 0; i < productChunks.length; i++) {
        final chunk = productChunks[i];
        pdf.addPage(
          pw.Page(
            pageFormat: PdfPageFormat.a4,
            margin: const pw.EdgeInsets.all(0),
            build: (context) => pw.Container(
              color: PdfColor.fromHex('#CCCCCC'),
              child: pw.Stack(
                children: [
                  if (planBg != null)
                    pw.Positioned.fill(
                      child: pw.Opacity(
                        opacity: 0.4,
                        child: pw.Image(planBg!, fit: pw.BoxFit.cover),
                      ),
                    ),
                  pw.Positioned(top: 0, left: 0, right: 0, child: buildPiano()),
                  pw.Positioned(bottom: 0, left: 0, right: 0, child: buildPiano()),

                  pw.Padding(
                    padding: const pw.EdgeInsets.fromLTRB(40, 60, 40, 60),
                    child: pw.Column(
                      children: [
                        pw.Text(
                          'Nosso Inventário',
                          style: pw.TextStyle(fontSize: 45, fontWeight: pw.FontWeight.bold, color: PdfColors.black),
                        ),
                        pw.Container(height: 3, width: 350, color: primaryColor, margin: const pw.EdgeInsets.only(top: 4, bottom: 20)),
                        
                        pw.SizedBox(height: 25),

                        pw.Expanded(
                          child: pw.Container(
                            padding: const pw.EdgeInsets.all(20),
                            decoration: pw.BoxDecoration(
                              color: const PdfColor(0, 0, 0, 0.85),
                              borderRadius: pw.BorderRadius.circular(25),
                              border: pw.Border.all(color: primaryColor, width: 3),
                            ),
                            child: pw.Center(
                              child: pw.Wrap(
                                spacing: 12,
                                runSpacing: 20,
                                alignment: pw.WrapAlignment.start,
                                children: chunk.map((product) {
                                  final imgBytes = productImages[product.id];

                                  return pw.Container(
                                    width: 90,
                                    child: pw.Column(
                                      mainAxisSize: pw.MainAxisSize.min,
                                      children: [
                                        pw.Container(
                                          width: 85,
                                          height: 85,
                                          padding: const pw.EdgeInsets.all(4),
                                          decoration: pw.BoxDecoration(
                                            color: PdfColors.white,
                                            borderRadius: pw.BorderRadius.circular(8),
                                          ),
                                          child: imgBytes != null 
                                            ? pw.Image(pw.MemoryImage(imgBytes), fit: pw.BoxFit.contain)
                                            : pw.Center(child: pw.Text('Sem foto', style: const pw.TextStyle(fontSize: 8))),
                                        ),
                                        pw.SizedBox(height: 6),
                                        pw.Text(
                                          product.description,
                                          textAlign: pw.TextAlign.center,
                                          style: pw.TextStyle(color: PdfColors.white, fontSize: 7, fontWeight: pw.FontWeight.bold),
                                          maxLines: 2,
                                        ),
                                        pw.Text(
                                          currencyFormat.format(product.totalPrice),
                                          style: pw.TextStyle(color: primaryColor, fontSize: 9, fontWeight: pw.FontWeight.bold),
                                        ),
                                      ],
                                    ),
                                  );
                                }).toList(),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  pw.Positioned(bottom: 20, right: 20, child: _buildBottomLogoBadge(logoProvider, primaryColor)),
                ],
              ),
            ),
          ),
        );
      }
    } else {
      for (var plan in plans) {
        final planProducts = allProducts.where((p) => plan.productIds.contains(p.id)).toList();
        final Map<String, Uint8List?> planImages = {};
        for (var product in planProducts) {
          if (product.imageUrl != null && product.imageUrl!.isNotEmpty) {
            try {
              final response = await http.get(Uri.parse(product.imageUrl!));
              if (response.statusCode == 200) planImages[product.id] = response.bodyBytes;
            } catch (_) {}
          }
        }

        final productChunks = _chunkList(planProducts, 20);

        for (int i = 0; i < productChunks.length; i++) {
          final chunk = productChunks[i];
          pdf.addPage(
            pw.Page(
              pageFormat: PdfPageFormat.a4,
              margin: const pw.EdgeInsets.all(0),
              build: (context) => pw.Container(
                color: PdfColor.fromHex('#CCCCCC'),
                child: pw.Stack(
                  children: [
                    if (planBg != null)
                      pw.Positioned.fill(
                        child: pw.Opacity(
                          opacity: 0.4,
                          child: pw.Image(planBg!, fit: pw.BoxFit.cover),
                        ),
                      ),
                    pw.Positioned(top: 0, left: 0, right: 0, child: buildPiano()),
                    pw.Positioned(bottom: 0, left: 0, right: 0, child: buildPiano()),

                    pw.Padding(
                      padding: const pw.EdgeInsets.fromLTRB(40, 60, 40, 60),
                      child: pw.Column(
                        children: [
                          pw.Text(
                            'Planos - ${currencyFormat.format(plan.value)}',
                            style: pw.TextStyle(fontSize: 45, fontWeight: pw.FontWeight.bold, color: PdfColors.black),
                          ),
                          pw.Container(height: 3, width: 350, color: primaryColor, margin: const pw.EdgeInsets.only(top: 4, bottom: 20)),
                          
                          pw.Container(
                            padding: const pw.EdgeInsets.symmetric(horizontal: 30, vertical: 8),
                            decoration: pw.BoxDecoration(
                              color: primaryColor,
                              borderRadius: pw.BorderRadius.circular(30),
                            ),
                            child: pw.Text(
                              plan.catalogSubtitle.isNotEmpty ? plan.catalogSubtitle : plan.description,
                              style: pw.TextStyle(color: PdfColors.white, fontWeight: pw.FontWeight.bold, fontSize: 18),
                            ),
                          ),
                          pw.SizedBox(height: 25),

                          pw.Expanded(
                            child: pw.Container(
                              padding: const pw.EdgeInsets.all(20),
                              decoration: pw.BoxDecoration(
                                color: const PdfColor(0, 0, 0, 0.85),
                                borderRadius: pw.BorderRadius.circular(25),
                                border: pw.Border.all(color: primaryColor, width: 3),
                              ),
                              child: pw.Center(
                                child: pw.Wrap(
                                  spacing: 12,
                                  runSpacing: 20,
                                  alignment: pw.WrapAlignment.start,
                                  children: chunk.map((product) {
                                    final imgBytes = planImages[product.id];
                                    final quantity = plan.productQuantities[product.id] ?? 1;

                                    return pw.Container(
                                      width: 90,
                                      child: pw.Column(
                                        mainAxisSize: pw.MainAxisSize.min,
                                        children: [
                                          pw.Stack(
                                            alignment: pw.Alignment.bottomRight,
                                            children: [
                                              pw.Container(
                                                width: 85,
                                                height: 85,
                                                padding: const pw.EdgeInsets.all(4),
                                                decoration: pw.BoxDecoration(
                                                  color: PdfColors.white,
                                                  borderRadius: pw.BorderRadius.circular(8),
                                                ),
                                                child: imgBytes != null 
                                                  ? pw.Image(pw.MemoryImage(imgBytes), fit: pw.BoxFit.contain)
                                                  : pw.Center(child: pw.Text('Sem foto', style: const pw.TextStyle(fontSize: 8))),
                                              ),
                                              pw.Container(
                                                width: 26,
                                                height: 26,
                                                decoration: pw.BoxDecoration(color: primaryColor, shape: pw.BoxShape.circle),
                                                child: pw.Center(
                                                  child: pw.Text('$quantity', style: pw.TextStyle(color: PdfColors.white, fontSize: 14, fontWeight: pw.FontWeight.bold)),
                                                ),
                                              ),
                                            ],
                                          ),
                                          pw.SizedBox(height: 6),
                                          pw.Text(
                                            product.description,
                                            textAlign: pw.TextAlign.center,
                                            style: pw.TextStyle(color: PdfColors.white, fontSize: 7, fontWeight: pw.FontWeight.bold),
                                            maxLines: 2,
                                          ),
                                        ],
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    pw.Positioned(bottom: 20, right: 20, child: _buildBottomLogoBadge(logoProvider, primaryColor)),
                  ],
                ),
              ),
            ),
          );
        }
      }
    }

    return pdf;
  }

  static pw.Widget _buildBulletItem(String text, PdfColor color) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 8),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Container(
            width: 18,
            height: 18,
            margin: const pw.EdgeInsets.only(right: 10, top: 2),
            decoration: pw.BoxDecoration(
              color: color,
              borderRadius: pw.BorderRadius.circular(4),
            ),
            child: pw.Center(
              child: pw.Text('✓', style: pw.TextStyle(color: PdfColors.white, fontSize: 12, fontWeight: pw.FontWeight.bold)),
            ),
          ),
          pw.Expanded(child: pw.Text(text, style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold))),
        ],
      ),
    );
  }

  static pw.Widget _buildAdvantageCard(String title, String iconChar, String description, pw.ImageProvider logo, PdfColor primaryColor) {
    return pw.Container(
      width: 150,
      child: pw.Column(
        children: [
          pw.Container(
            width: 110,
            height: 110,
            decoration: pw.BoxDecoration(
              color: primaryColor,
              borderRadius: pw.BorderRadius.circular(20),
            ),
            child: pw.Stack(
              alignment: pw.Alignment.center,
              children: [
                pw.Opacity(opacity: 0.15, child: pw.Image(logo, fit: pw.BoxFit.cover)),
                pw.Text(iconChar, style: pw.TextStyle(color: PdfColors.white, fontSize: 40, fontWeight: pw.FontWeight.bold)),
              ],
            ),
          ),
          pw.SizedBox(height: 15),
          pw.Text(title, textAlign: pw.TextAlign.center, style: pw.TextStyle(color: PdfColors.white, fontWeight: pw.FontWeight.bold, fontSize: 16)),
          pw.SizedBox(height: 8),
          pw.Text(description, textAlign: pw.TextAlign.center, style: pw.TextStyle(color: PdfColors.white, fontSize: 12)),
        ],
      ),
    );
  }

  static pw.Widget _buildBottomLogoBadge(pw.ImageProvider logo, PdfColor borderColor) {
    return pw.Container(
      width: 70,
      height: 70,
      decoration: pw.BoxDecoration(
        shape: pw.BoxShape.circle,
        color: PdfColors.white,
        border: pw.Border.all(color: borderColor, width: 3),
      ),
      child: pw.Center(
        child: pw.ClipOval(
          child: pw.Padding(
            padding: const pw.EdgeInsets.all(5),
            child: pw.Image(logo, fit: pw.BoxFit.contain),
          ),
        ),
      ),
    );
  }

  static pw.Widget _buildPianoKeys() {
    return pw.Container(
      height: 25,
      color: PdfColors.white,
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.center,
        children: List.generate(24, (index) => pw.Container(
          width: 20,
          margin: const pw.EdgeInsets.symmetric(horizontal: 1),
          decoration: pw.BoxDecoration(
            color: PdfColors.white,
            border: pw.Border.all(color: PdfColors.black, width: 0.5),
          ),
          child: pw.Stack(
            children: [
              if (index % 3 != 0)
                pw.Positioned(
                  top: 0,
                  left: 12,
                  child: pw.Container(width: 8, height: 15, color: PdfColors.black),
                ),
            ],
          ),
        )),
      ),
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
