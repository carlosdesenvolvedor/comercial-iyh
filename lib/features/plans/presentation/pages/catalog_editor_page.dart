
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import 'package:printing/printing.dart';
import 'package:pdf/pdf.dart' as pdf;
import '../../../../core/theme/app_colors.dart';
import '../../../../core/services/image_upload_service.dart';
import '../../../../core/utils/catalog_printer.dart';
import '../widgets/catalog_visual_editor.dart';
import '../providers/catalog_branding_providers.dart';
import '../providers/plan_providers.dart';
import '../../../products/presentation/providers/product_providers.dart';
import '../../domain/entities/catalog_branding.dart';

class CatalogEditorPage extends ConsumerStatefulWidget {
  const CatalogEditorPage({super.key});

  @override
  ConsumerState<CatalogEditorPage> createState() => _CatalogEditorPageState();
}

class _CatalogEditorPageState extends ConsumerState<CatalogEditorPage> {
  late CatalogBranding _currentBranding;
  bool _isFirstLoad = true;
  bool _isSaving = false;
  int _previewKey = 0;
  bool _useVisualMode = true;

  final _preparedByController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _instagramController = TextEditingController();
  final _businessModelTextController = TextEditingController();
  final _advTitleController = TextEditingController();
  final _advSubController = TextEditingController();

  final List<String> _presetColors = [
    '#2196F3', // Blue
    '#4CAF50', // Green
    '#F44336', // Red
    '#9C27B0', // Purple
    '#FF9800', // Orange
    '#607D8B', // Blue Grey
    '#000000', // Black
    '#5D4037', // Brown
  ];

  @override
  void dispose() {
    _preparedByController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _instagramController.dispose();
    _businessModelTextController.dispose();
    _advTitleController.dispose();
    _advSubController.dispose();
    super.dispose();
  }

  void _updateBrandingFromControllers() {
    setState(() {
      _currentBranding = _currentBranding.copyWith(
        preparedBy: _preparedByController.text,
        contactPhone: _phoneController.text,
        contactEmail: _emailController.text,
        contactInstagram: _instagramController.text,
        businessModelText: _businessModelTextController.text,
        advantagesFooterTitle: _advTitleController.text,
        advantagesFooterSubtitle: _advSubController.text,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final brandingAsync = ref.watch(catalogBrandingStreamProvider);
    final plansAsync = ref.watch(plansStreamProvider);
    final productsAsync = ref.watch(productsStreamProvider);

    return brandingAsync.when(
      data: (branding) {
        if (_isFirstLoad) {
          _currentBranding = branding;
          _preparedByController.text = branding.preparedBy;
          _phoneController.text = branding.contactPhone;
          _emailController.text = branding.contactEmail;
          _instagramController.text = branding.contactInstagram;
          _businessModelTextController.text = branding.businessModelText;
          _advTitleController.text = branding.advantagesFooterTitle;
          _advSubController.text = branding.advantagesFooterSubtitle;
          _isFirstLoad = false;
        }

        return Scaffold(
          appBar: AppBar(
            title: LayoutBuilder(
              builder: (context, constraints) {
                final isNarrow = MediaQuery.of(context).size.width < 500;
                return Text(
                  isNarrow ? 'Design Center' : 'Design Center Premium - IYH',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                );
              }
            ),
            actions: [
              if (_isSaving)
                const Center(child: Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: CircularProgressIndicator(strokeWidth: 2))),
              ElevatedButton.icon(
                onPressed: _isSaving ? null : () async {
                  setState(() => _isSaving = true);
                  await ref.read(catalogBrandingControllerProvider.notifier).updateBranding(_currentBranding);
                  
                  if (mounted) {
                    setState(() {
                      _isSaving = false;
                      _previewKey++; 
                    });
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Design Publicado! Agora todo o sistema já está usando as novas artes.'),
                        backgroundColor: Colors.green,
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  }
                },
                icon: const Icon(Icons.auto_awesome),
                label: const Text('Publicar Design'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  elevation: 4,
                ),
              ),
              const SizedBox(width: 16),
            ],
          ),
          body: LayoutBuilder(
            builder: (context, constraints) {
              final isMobile = constraints.maxWidth < 900;
              
              final editorSidebar = Container(
                width: isMobile ? double.infinity : 420,
                height: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: isMobile 
                    ? Border(bottom: BorderSide(color: Colors.grey[200]!))
                    : Border(right: BorderSide(color: Colors.grey[200]!)),
                ),
                child: DefaultTabController(
                  length: 4,
                  child: Column(
                    children: [
                      const TabBar(
                        labelColor: AppColors.primary,
                        unselectedLabelColor: Colors.grey,
                        indicatorColor: AppColors.primary,
                        isScrollable: true,
                        tabs: [
                          Tab(icon: Icon(Icons.style), text: 'Layout'),
                          Tab(icon: Icon(Icons.text_fields), text: 'Conteúdo'),
                          Tab(icon: Icon(Icons.wallpaper), text: 'Fundos'),
                          Tab(icon: Icon(Icons.layers), text: 'Páginas'),
                        ],
                      ),
                      Expanded(
                        child: TabBarView(
                          children: [
                            // TAB 1: LAYOUT & CORES
                            SingleChildScrollView(
                              padding: const EdgeInsets.all(24),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _buildSectionTitle('Cores & Elementos'),
                                  const SizedBox(height: 16),
                                  const Text('Cor de Destaque', style: TextStyle(fontSize: 12, color: Colors.grey)),
                                  const SizedBox(height: 8),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: _presetColors.map((hex) => InkWell(
                                      onTap: () => setState(() => _currentBranding = _currentBranding.copyWith(primaryColorHex: hex)),
                                      child: Container(
                                        width: 34,
                                        height: 34,
                                        decoration: BoxDecoration(
                                          color: Color(int.parse(hex.replaceFirst('#', '0xFF'))),
                                          shape: BoxShape.circle,
                                          border: _currentBranding.primaryColorHex == hex 
                                            ? Border.all(color: Colors.black, width: 2.5) 
                                            : Border.all(color: Colors.grey[300]!),
                                        ),
                                      ),
                                    )).toList(),
                                  ),
                                  const SizedBox(height: 24),
                                  SwitchListTile(
                                    title: const Text('Teclas de Piano (Decoração)', style: TextStyle(fontSize: 14)),
                                    subtitle: const Text('Linhas musicais no topo/rodapé', style: TextStyle(fontSize: 11)),
                                    value: _currentBranding.showPianoKeys,
                                    onChanged: (v) => setState(() => _currentBranding = _currentBranding.copyWith(showPianoKeys: v)),
                                    contentPadding: EdgeInsets.zero,
                                  ),
                                  const Divider(height: 48),
                                  _buildSectionTitle('Imagens em Destaque'),
                                  const SizedBox(height: 20),
                                  _buildImageEditor('Modelo de Negócio (Principal)', _currentBranding.businessModelImageUrl1, (url) => setState(() => _currentBranding = _currentBranding.copyWith(businessModelImageUrl1: url))),
                                  const SizedBox(height: 16),
                                  _buildImageEditor('Modelo de Negócio (Secundária)', _currentBranding.businessModelImageUrl2, (url) => setState(() => _currentBranding = _currentBranding.copyWith(businessModelImageUrl2: url))),
                                  const SizedBox(height: 16),
                                  _buildImageEditor('Ícone Página Vantagens', _currentBranding.advantagesImageUrl, (url) => setState(() => _currentBranding = _currentBranding.copyWith(advantagesImageUrl: url))),
                                ],
                              ),
                            ),
                            // TAB 2: TEXTOS & CONTATO
                            SingleChildScrollView(
                              padding: const EdgeInsets.all(24),
                              child: Column(
                                children: [
                                  _buildSectionTitle('Informações de Venda'),
                                  const SizedBox(height: 20),
                                  _buildTextField('Preparado por:', _preparedByController, Icons.person),
                                  _buildTextField('WhatsApp:', _phoneController, Icons.phone_iphone),
                                  _buildTextField('Comercial E-mail:', _emailController, Icons.alternate_email),
                                  _buildTextField('Instagram:', _instagramController, Icons.camera_alt),
                                  const Divider(height: 40),
                                  _buildSectionTitle('Textos Institucionais'),
                                  const SizedBox(height: 20),
                                  _buildTextField('Resumo do Modelo:', _businessModelTextController, Icons.subject, maxLines: 3),
                                  _buildTextField('Título Fim Vantagens:', _advTitleController, Icons.title),
                                  _buildTextField('Subtítulo Fim Vantagens:', _advSubController, Icons.notes, maxLines: 2),
                                ],
                              ),
                            ),
                            // TAB 3: IMAGENS DE FUNDO
                            SingleChildScrollView(
                              padding: const EdgeInsets.all(24),
                              child: Column(
                                children: [
                                  _buildSectionTitle('Wallpapers do Catálogo'),
                                  const SizedBox(height: 20),
                                  _buildImageEditor(
                                    'Fundo da Capa', 
                                    _currentBranding.coverBackgroundImageUrl, 
                                    (url) => setState(() => _currentBranding = _currentBranding.copyWith(coverBackgroundImageUrl: url)),
                                    height: 160
                                  ),
                                  const SizedBox(height: 24),
                                  _buildImageEditor(
                                    'Fundo Páginas Institucionais', 
                                    _currentBranding.institutionalBackgroundImageUrl, 
                                    (url) => setState(() => _currentBranding = _currentBranding.copyWith(institutionalBackgroundImageUrl: url)),
                                    height: 160
                                  ),
                                  const SizedBox(height: 24),
                                  _buildImageEditor(
                                    'Fundo Páginas de Planos', 
                                    _currentBranding.planPagesBackgroundImageUrl, 
                                    (url) => setState(() => _currentBranding = _currentBranding.copyWith(planPagesBackgroundImageUrl: url)),
                                    height: 160
                                  ),
                                ],
                              ),
                            ),
                            // TAB 4: SUBSTITUIÇÃO DE PÁGINAS
                            SingleChildScrollView(
                              padding: const EdgeInsets.all(24),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _buildSectionTitle('Substituir Páginas Inteiras'),
                                  const SizedBox(height: 8),
                                  const Text(
                                    'Dica: Se você criou uma arte no Canva para a Capa ou outra página, suba aqui para substituir o layout padrão.',
                                    style: TextStyle(fontSize: 11, color: Colors.blueGrey),
                                  ),
                                  const SizedBox(height: 24),
                                  _buildImageEditor(
                                    'Substituir CAPA (PNG/JPG)', 
                                    _currentBranding.coverOverrideUrl, 
                                    (url) => setState(() => _currentBranding = _currentBranding.copyWith(coverOverrideUrl: url)),
                                    height: 200,
                                  ),
                                  const SizedBox(height: 24),
                                  _buildImageEditor(
                                    'Substituir MODELO DE NEGÓCIO', 
                                    _currentBranding.businessModelOverrideUrl, 
                                    (url) => setState(() => _currentBranding = _currentBranding.copyWith(businessModelOverrideUrl: url)),
                                    height: 200,
                                  ),
                                  const SizedBox(height: 24),
                                  _buildImageEditor(
                                    'Substituir VANTAGENS', 
                                    _currentBranding.advantagesOverrideUrl, 
                                    (url) => setState(() => _currentBranding = _currentBranding.copyWith(advantagesOverrideUrl: url)),
                                    height: 200,
                                  ),
                                  const SizedBox(height: 24),
                                  if (_currentBranding.coverOverrideUrl.isNotEmpty || _currentBranding.businessModelOverrideUrl.isNotEmpty || _currentBranding.advantagesOverrideUrl.isNotEmpty)
                                    Center(
                                      child: TextButton.icon(
                                        onPressed: () => setState(() => _currentBranding = _currentBranding.copyWith(
                                          coverOverrideUrl: '',
                                          businessModelOverrideUrl: '',
                                          advantagesOverrideUrl: '',
                                        )),
                                        icon: const Icon(Icons.refresh, size: 16),
                                        label: const Text('Restaurar Layouts Padrão', style: TextStyle(fontSize: 12)),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );

              final previewArea = Container(
                color: const Color(0xFFF3F4F6),
                child: Padding(
                  padding: EdgeInsets.all(isMobile ? 12 : 24),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.remove_red_eye_outlined, size: 18, color: Colors.blueGrey),
                          const SizedBox(width: 8),
                          const Text('Live Preview Premium', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.blueGrey)),
                          const Spacer(),
                          // WYSIWYG Toggle
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                            decoration: BoxDecoration(color: Colors.blue.withAlpha(26), borderRadius: BorderRadius.circular(20)),
                            child: Row(
                              children: [
                                const SizedBox(width: 8),
                                Text(_useVisualMode ? 'INTERATIVO' : 'PDF', style: const TextStyle(fontSize: 9, color: Colors.blue, fontWeight: FontWeight.bold)),
                                Switch.adaptive(
                                  value: _useVisualMode, 
                                  onChanged: (v) => setState(() => _useVisualMode = v),
                                  activeColor: Colors.blue,
                                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Expanded(
                        child: (plansAsync.hasValue && productsAsync.hasValue)
                          ? _useVisualMode 
                            ? CatalogVisualCanvas(
                                branding: _currentBranding,
                                onUpdate: (updated) => setState(() => _currentBranding = updated),
                                onPickImage: (label, onUpdate) async {
                                  final result = await FilePicker.platform.pickFiles(type: FileType.image, withData: true);
                                  if (result != null && result.files.first.bytes != null) {
                                    setState(() => _isSaving = true);
                                    final uploadedUrl = await ref.read(imageUploadServiceProvider).uploadImage(result.files.first.bytes!);
                                    if (uploadedUrl != null) onUpdate(uploadedUrl);
                                    setState(() => _isSaving = false);
                                  }
                                },
                              )
                            : Hero(
                                tag: 'pdf_preview',
                                child: Container(
                                  decoration: BoxDecoration(
                                    boxShadow: [
                                      BoxShadow(color: Colors.black.withAlpha(38), blurRadius: 40, spreadRadius: 0)
                                    ]
                                  ),
                                  child: PdfPreview(
                                    key: ValueKey('pdf_preview_$_previewKey'),
                                    build: (format) => CatalogPrinter.generateDocument(
                                      plansAsync.value!, 
                                      productsAsync.value!, 
                                      branding: _currentBranding
                                    ).then((doc) => doc.save()),
                                    padding: EdgeInsets.zero,
                                    useActions: false,
                                    canChangePageFormat: false,
                                    canChangeOrientation: false,
                                    canDebug: false,
                                    initialPageFormat: pdf.PdfPageFormat.a4,
                                  ),
                                ),
                              )
                          : const Center(child: CircularProgressIndicator()),
                      ),
                    ],
                  ),
                ),
              );

              if (isMobile) {
                return Column(
                  children: [
                    Flexible(flex: isMobile ? 4 : 1, child: editorSidebar),
                    Expanded(flex: isMobile ? 6 : 1, child: previewArea),
                  ],
                );
              }

              return Row(
                children: [
                  editorSidebar,
                  Expanded(child: previewArea),
                ],
              );
            },
            ),
          );
        },
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, s) => Scaffold(body: Center(child: Text('Erro ao carregar editor: $e'))),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Row(
      children: [
        Container(width: 4, height: 18, decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(2))),
        const SizedBox(width: 12),
        Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildTextField(String label, TextEditingController controller, IconData icon, {int maxLines = 1}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        onChanged: (_) => _updateBrandingFromControllers(),
        style: const TextStyle(fontSize: 13),
        decoration: InputDecoration(
          labelText: label,
          alignLabelWithHint: true,
          prefixIcon: Icon(icon, size: 18, color: Colors.blueGrey),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey[200]!)),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey[100]!)),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.primary)),
          filled: true,
          fillColor: Colors.grey[50],
        ),
      ),
    );
  }

  Widget _buildImageEditor(String label, String url, Function(String) onUpdate, {double height = 120}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.blueGrey)),
            if (url.isNotEmpty)
              InkWell(
                onTap: () => onUpdate(''),
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 4),
                  child: Text('Excluir Foto', style: TextStyle(fontSize: 10, color: Colors.red, fontWeight: FontWeight.bold)),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Stack(
          children: [
            InkWell(
              onTap: () async {
                 final result = await FilePicker.platform.pickFiles(type: FileType.image, withData: true);
                 if (result != null && result.files.first.bytes != null) {
                   setState(() => _isSaving = true);
                   final uploadedUrl = await ref.read(imageUploadServiceProvider).uploadImage(result.files.first.bytes!);
                   if (uploadedUrl != null) onUpdate(uploadedUrl);
                   setState(() => _isSaving = false);
                 }
              },
              child: Container(
                height: height,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.grey[200]!),
                  image: url.isNotEmpty ? DecorationImage(image: NetworkImage(url), fit: BoxFit.cover) : null,
                  boxShadow: [BoxShadow(color: Colors.black.withAlpha(5), blurRadius: 4, offset: const Offset(0, 2))],
                ),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    color: url.isNotEmpty ? Colors.black.withAlpha(77) : Colors.transparent,
                  ),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          url.isNotEmpty ? Icons.auto_fix_high : Icons.add_photo_alternate_outlined, 
                          color: url.isNotEmpty ? Colors.white : Colors.grey[400], 
                          size: 28
                        ),
                        if (url.isEmpty) ...[
                          const SizedBox(height: 4),
                          const Text('Upload', style: TextStyle(fontSize: 10, color: Colors.grey)),
                        ]
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
