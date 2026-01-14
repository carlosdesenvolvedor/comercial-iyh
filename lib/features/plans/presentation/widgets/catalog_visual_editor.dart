
import 'package:flutter/material.dart';
import 'package:sistema_iyh/features/plans/domain/entities/catalog_branding.dart';
import 'package:sistema_iyh/core/theme/app_colors.dart';

class CatalogVisualCanvas extends StatefulWidget {
  final CatalogBranding branding;
  final Function(CatalogBranding) onUpdate;
  final Function(String fieldName, Function(String) onUpdate) onPickImage;

  const CatalogVisualCanvas({
    super.key,
    required this.branding,
    required this.onUpdate,
    required this.onPickImage,
  });

  @override
  State<CatalogVisualCanvas> createState() => _CatalogVisualCanvasState();
}

class _CatalogVisualCanvasState extends State<CatalogVisualCanvas> {
  int _currentPage = 0;

  @override
  Widget build(BuildContext context) {
    const fixedPagesCount = 3;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact = constraints.maxWidth < 600;
        
        return Column(
          children: [
            // Page Navigation & Toolbar
            Padding(
              padding: EdgeInsets.symmetric(vertical: isCompact ? 4 : 12, horizontal: isCompact ? 8 : 16),
              child: Column(
                children: [
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _buildPageDot(0, 'Capa', isCompact),
                        _buildPageDot(1, 'Modelo', isCompact),
                        _buildPageDot(2, 'Vantagens', isCompact),
                        for (int i = 0; i < widget.branding.customPages.length; i++)
                          _buildPageDot(fixedPagesCount + i, isCompact ? '${i + 1}' : 'Pág ${i + 1}', isCompact),
                      ],
                    ),
                  ),
                  if (!isCompact) const SizedBox(height: 12),
                  // Page Toolbar
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _buildToolButton(
                          icon: Icons.add_circle_outline,
                          label: isCompact ? 'Anterior' : 'Adicionar Anterior',
                          onPressed: () => _addPage(atIndex: _currentPage),
                          color: Colors.blueGrey,
                          isCompact: isCompact,
                        ),
                        const SizedBox(width: 8),
                        _buildToolButton(
                          icon: Icons.add_circle,
                          label: isCompact ? 'Próxima' : 'Adicionar Próxima',
                          onPressed: () => _addPage(atIndex: _currentPage + 1),
                          color: AppColors.primary,
                          isCompact: isCompact,
                        ),
                        if (_currentPage >= fixedPagesCount) ...[
                          const SizedBox(width: 8),
                          _buildToolButton(
                            icon: Icons.delete_outline,
                            label: isCompact ? 'Remover' : 'Excluir Página',
                            onPressed: () => _removePage(_currentPage - fixedPagesCount),
                            color: Colors.redAccent,
                            isCompact: isCompact,
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
        // Active Page
        Expanded(
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: isCompact ? 8 : 40, vertical: 4),
            child: Center(
              child: FittedBox(
                fit: BoxFit.contain,
                child: Container(
                  width: 420, // Base width for high-quality scaling (A4 ratio)
                  height: 594,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: [BoxShadow(color: Colors.black.withAlpha(26), blurRadius: 20)],
                  ),
                  child: _buildCurrentPage(isCompact),
                ),
              ),
            ),
          ),
        ),
      ],
    );
      }
    );
  }

  void _addPage({required int atIndex}) {
    int insertIdx = (atIndex - 3).clamp(0, widget.branding.customPages.length);
    
    final newPage = CustomCatalogPage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: '', // Começa vazio para o texto padrão sumir
      content: '', // Começa vazio
    );

    final newList = List<CustomCatalogPage>.from(widget.branding.customPages);
    newList.insert(insertIdx, newPage);
    
    widget.onUpdate(widget.branding.copyWith(customPages: newList));
    setState(() => _currentPage = 3 + insertIdx);
  }

  void _removePage(int customIndex) {
    final newList = List<CustomCatalogPage>.from(widget.branding.customPages);
    newList.removeAt(customIndex);
    widget.onUpdate(widget.branding.copyWith(customPages: newList));
    setState(() => _currentPage = (_currentPage - 1).clamp(0, 2 + newList.length));
  }

  Widget _buildToolButton({required IconData icon, String? label, required VoidCallback onPressed, required Color color, bool isCompact = false}) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: isCompact ? 8 : 12, vertical: 6),
        decoration: BoxDecoration(
          border: Border.all(color: color.withAlpha(50)),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: isCompact ? 18 : 16, color: color),
            if (label != null) ...[
              const SizedBox(width: 6),
              Text(label, style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: color)),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildPageDot(int index, String label, bool isCompact) {
    bool active = _currentPage == index;
    return GestureDetector(
      onTap: () => setState(() => _currentPage = index),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: EdgeInsets.symmetric(horizontal: isCompact ? 10 : 12, vertical: 6),
        decoration: BoxDecoration(
          color: active ? AppColors.primary : Colors.grey[200],
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: active ? Colors.white : Colors.grey[600],
            fontSize: isCompact ? 9 : 10,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildCurrentPage(bool isCompact) {
    if (_currentPage == 0) return _CapaMockup(branding: widget.branding, onPickImage: widget.onPickImage, onUpdate: widget.onUpdate, isCompact: isCompact);
    if (_currentPage == 1) return _BusinessModelMockup(branding: widget.branding, onPickImage: widget.onPickImage, onUpdate: widget.onUpdate, isCompact: isCompact);
    if (_currentPage == 2) return _AdvantagesMockup(branding: widget.branding, onPickImage: widget.onPickImage, onUpdate: widget.onUpdate, isCompact: isCompact);
    
    // Custom Pages
    int customIdx = _currentPage - 3;
    if (customIdx >= 0 && customIdx < widget.branding.customPages.length) {
      return _CustomPageMockup(
        page: widget.branding.customPages[customIdx],
        onUpdatePage: (updated) {
          final newList = List<CustomCatalogPage>.from(widget.branding.customPages);
          newList[customIdx] = updated;
          widget.onUpdate(widget.branding.copyWith(customPages: newList));
        },
        onPickImage: widget.onPickImage,
        isCompact: isCompact,
      );
    }
    
    return const Center(child: Text('Página não encontrada'));
  }
}

class _CustomPageMockup extends StatelessWidget {
  final CustomCatalogPage page;
  final Function(CustomCatalogPage) onUpdatePage;
  final Function(String, Function(String)) onPickImage;
  final bool isCompact;

  const _CustomPageMockup({required this.page, required this.onUpdatePage, required this.onPickImage, required this.isCompact});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: Stack(
        children: [
          if (page.backgroundUrl.isNotEmpty)
            Positioned.fill(child: Image.network(page.backgroundUrl, fit: BoxFit.cover)),
          
          Padding(
            padding: EdgeInsets.all(isCompact ? 20 : 40),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                _EditableText(
                  text: page.title,
                  placeholder: 'Título da Página (Clique para Editar)',
                  style: TextStyle(fontSize: isCompact ? 18 : 28, fontWeight: FontWeight.bold, color: Colors.black),
                  onChanged: (val) => onUpdatePage(page.copyWith(title: val)),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: isCompact ? 10 : 20),
                Expanded(
                  child: _EditableText(
                    text: page.content,
                    placeholder: 'Clique aqui para adicionar o seu conteúdo personalizado...',
                    style: TextStyle(fontSize: isCompact ? 10 : 14, color: Colors.black87, height: 1.5),
                    maxLines: 20,
                    onChanged: (val) => onUpdatePage(page.copyWith(content: val)),
                  ),
                ),
              ],
            ),
          ),

          // Floating Edit BG
          Positioned(
            top: 10,
            right: 10,
            child: FloatingActionButton.small(
              heroTag: 'bg_custom_${page.id}',
              onPressed: () => onPickImage('Fundo da Página', (url) => onUpdatePage(page.copyWith(backgroundUrl: url))),
              backgroundColor: Colors.black.withAlpha(20),
              child: const Icon(Icons.add_photo_alternate, size: 16, color: Colors.blueGrey),
            ),
          ),
        ],
      ),
    );
  }
}

class _CapaMockup extends StatelessWidget {
  final CatalogBranding branding;
  final Function(String, Function(String)) onPickImage;
  final Function(CatalogBranding) onUpdate;
  final bool isCompact;

  const _CapaMockup({required this.branding, required this.onPickImage, required this.onUpdate, required this.isCompact});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black,
      child: Stack(
        children: [
          if (branding.coverBackgroundImageUrl.isNotEmpty)
            Positioned.fill(child: Image.network(branding.coverBackgroundImageUrl, fit: BoxFit.cover)),
          
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                GestureDetector(
                  onTap: () => onPickImage('Logo da Capa', (url) {}),
                  child: Container(
                    width: isCompact ? 80 : 150,
                    height: isCompact ? 80 : 150,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: isCompact ? 2 : 4),
                    ),
                    child: Center(
                      child: Padding(
                        padding: EdgeInsets.all(isCompact ? 10 : 20),
                        child: Image.asset('assets/images/logo_iyh.png', fit: BoxFit.contain),
                      ),
                    ),
                  ),
                ),
                SizedBox(height: isCompact ? 15 : 30),
                Text('IYH', style: TextStyle(color: Colors.white, fontSize: isCompact ? 24 : 40, fontWeight: FontWeight.bold, letterSpacing: isCompact ? 3 : 5)),
                Text('IN YOUR HANDS', style: TextStyle(color: Colors.white, fontSize: isCompact ? 8 : 12, fontWeight: FontWeight.bold, letterSpacing: isCompact ? 1 : 2)),
              ],
            ),
          ),
          
          Positioned(
            bottom: 20,
            left: 20,
            child: _EditableText(
              text: branding.preparedBy,
              style: const TextStyle(color: Colors.white, fontSize: 10),
              onChanged: (val) => onUpdate(branding.copyWith(preparedBy: val)),
            ),
          ),
          
          Positioned(
            top: 10,
            right: 10,
            child: FloatingActionButton.small(
              heroTag: 'bg_cover',
              onPressed: () => onPickImage('Fundo da Capa', (url) => onUpdate(branding.copyWith(coverBackgroundImageUrl: url))),
              backgroundColor: Colors.white.withAlpha(50),
              child: const Icon(Icons.wallpaper, size: 16, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}

class _BusinessModelMockup extends StatelessWidget {
  final CatalogBranding branding;
  final Function(String, Function(String)) onPickImage;
  final Function(CatalogBranding) onUpdate;
  final bool isCompact;

  const _BusinessModelMockup({required this.branding, required this.onPickImage, required this.onUpdate, required this.isCompact});

  @override
  Widget build(BuildContext context) {
    final primaryColor = Color(int.parse(branding.primaryColorHex.replaceFirst('#', '0xFF')));

    return Container(
      color: const Color(0xFFF5F5F5),
      child: Stack(
        children: [
          if (branding.institutionalBackgroundImageUrl.isNotEmpty)
            Positioned.fill(child: Opacity(opacity: 0.3, child: Image.network(branding.institutionalBackgroundImageUrl, fit: BoxFit.cover))),
          
          Padding(
            padding: EdgeInsets.all(isCompact ? 12 : 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _EditableText(
                  text: 'Modelo de Negócio',
                  style: TextStyle(fontSize: isCompact ? 16 : 24, fontWeight: FontWeight.bold),
                  onChanged: (v) {}, 
                ),
                Container(width: isCompact ? 40 : 80, height: 2, color: primaryColor, margin: const EdgeInsets.only(top: 4, bottom: 20)),
                
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => onPickImage('Imagem 1', (url) => onUpdate(branding.copyWith(businessModelImageUrl1: url))),
                        child: Container(
                          height: isCompact ? 70 : 120,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(isCompact ? 8 : 15),
                            border: Border.all(color: primaryColor, width: 1),
                          ),
                          child: branding.businessModelImageUrl1.isNotEmpty 
                            ? Image.network(branding.businessModelImageUrl1, fit: BoxFit.cover)
                            : Center(child: Icon(Icons.add_photo_alternate, color: Colors.grey, size: isCompact ? 16 : 24)),
                        ),
                      ),
                    ),
                    SizedBox(width: isCompact ? 8 : 15),
                    Expanded(
                      child: _EditableText(
                        text: branding.businessModelText,
                        style: TextStyle(fontSize: isCompact ? 7 : 10),
                        maxLines: isCompact ? 12 : 8,
                        onChanged: (val) => onUpdate(branding.copyWith(businessModelText: val)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          Positioned(
            top: 10,
            right: 10,
            child: FloatingActionButton.small(
              heroTag: 'bg_inst',
              onPressed: () => onPickImage('Fundo Institucional', (url) => onUpdate(branding.copyWith(institutionalBackgroundImageUrl: url))),
              backgroundColor: Colors.black.withAlpha(20),
              child: const Icon(Icons.wallpaper, size: 16, color: Colors.blueGrey),
            ),
          ),
        ],
      ),
    );
  }
}

class _AdvantagesMockup extends StatelessWidget {
  final CatalogBranding branding;
  final Function(String, Function(String)) onPickImage;
  final Function(CatalogBranding) onUpdate;
  final bool isCompact;

  const _AdvantagesMockup({required this.branding, required this.onPickImage, required this.onUpdate, required this.isCompact});

  @override
  Widget build(BuildContext context) {
    final primaryColor = Color(int.parse(branding.primaryColorHex.replaceFirst('#', '0xFF')));

    return Container(
      color: Colors.black,
      child: Stack(
        children: [
          if (branding.institutionalBackgroundImageUrl.isNotEmpty)
            Positioned.fill(child: Opacity(opacity: 0.3, child: Image.network(branding.institutionalBackgroundImageUrl, fit: BoxFit.cover))),

          Padding(
            padding: EdgeInsets.all(isCompact ? 12 : 20),
            child: Column(
              children: [
                Text('Vantagens!', style: TextStyle(color: Colors.white, fontSize: isCompact ? 16 : 24, fontWeight: FontWeight.bold)),
                Container(width: isCompact ? 40 : 80, height: 2, color: primaryColor, margin: EdgeInsets.only(top: 4, bottom: isCompact ? 15 : 30)),
                
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _AdvantageCardMock(title: 'Pontualidade', icon: Icons.access_time, color: primaryColor, branding: branding, onPickImage: onPickImage, onUpdate: onUpdate, isCompact: isCompact),
                    _AdvantageCardMock(title: 'Flexibilidade', icon: Icons.check_circle_outline, color: primaryColor, branding: branding, onPickImage: onPickImage, onUpdate: onUpdate, isCompact: isCompact),
                    _AdvantageCardMock(title: 'Mix', icon: Icons.grid_view, color: primaryColor, branding: branding, onPickImage: onPickImage, onUpdate: onUpdate, isCompact: isCompact),
                  ],
                ),

                const Spacer(),
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(isCompact ? 8 : 15),
                  decoration: BoxDecoration(
                    color: Colors.white.withAlpha(20),
                    borderRadius: BorderRadius.circular(isCompact ? 8 : 12),
                    border: Border.all(color: primaryColor, width: 0.5),
                  ),
                  child: Column(
                    children: [
                      _EditableText(
                        text: branding.advantagesFooterTitle,
                        style: TextStyle(color: Colors.white, fontSize: isCompact ? 10 : 13, fontWeight: FontWeight.bold),
                        onChanged: (v) => onUpdate(branding.copyWith(advantagesFooterTitle: v)),
                      ),
                      _EditableText(
                        text: branding.advantagesFooterSubtitle,
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.white70, fontSize: isCompact ? 7 : 10),
                        onChanged: (v) => onUpdate(branding.copyWith(advantagesFooterSubtitle: v)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AdvantageCardMock extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final CatalogBranding branding;
  final Function(String, Function(String)) onPickImage;
  final Function(CatalogBranding) onUpdate;
  final bool isCompact;

  const _AdvantageCardMock({
    required this.title, 
    required this.icon, 
    required this.color,
    required this.branding,
    required this.onPickImage,
    required this.onUpdate,
    required this.isCompact,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        GestureDetector(
          onTap: () => onPickImage('Ícone de Vantagens', (url) => onUpdate(branding.copyWith(advantagesImageUrl: url))),
          child: Container(
            width: isCompact ? 30 : 50,
            height: isCompact ? 30 : 50,
            decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(isCompact ? 6 : 10)),
            child: Stack(
              alignment: Alignment.center,
              children: [
                if (branding.advantagesImageUrl.isNotEmpty)
                  Opacity(opacity: 0.2, child: Image.network(branding.advantagesImageUrl, fit: BoxFit.cover)),
                Icon(icon, color: Colors.white, size: isCompact ? 14 : 24),
              ],
            ),
          ),
        ),
        SizedBox(height: isCompact ? 4 : 8),
        Text(title, style: TextStyle(color: Colors.white, fontSize: isCompact ? 6 : 8, fontWeight: FontWeight.bold)),
      ],
    );
  }
}

class _EditableText extends StatelessWidget {
  final String text;
  final String? placeholder;
  final TextStyle style;
  final Function(String) onChanged;
  final int maxLines;
  final TextAlign textAlign;

  const _EditableText({
    required this.text, 
    this.placeholder,
    required this.style, 
    required this.onChanged,
    this.maxLines = 1,
    this.textAlign = TextAlign.start,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        showDialog(
          context: context,
          builder: (ctx) {
            final controller = TextEditingController(text: text);
            return AlertDialog(
              title: const Text('Editar Texto', style: TextStyle(fontSize: 16)),
              content: TextField(
                controller: controller,
                maxLines: maxLines,
                decoration: InputDecoration(
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  filled: true,
                  fillColor: Colors.grey[50],
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
                ElevatedButton(
                  onPressed: () {
                    onChanged(controller.text);
                    Navigator.pop(ctx);
                  },
                  child: const Text('OK'),
                ),
              ],
            );
          },
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.white.withAlpha(0), width: 1), 
        ),
        child: Text(
          text.isEmpty && placeholder != null ? placeholder! : text, 
          style: text.isEmpty ? style.copyWith(color: style.color?.withAlpha(80) ?? Colors.grey) : style, 
          maxLines: maxLines, 
          textAlign: textAlign, 
          overflow: TextOverflow.ellipsis
        ),
      ),
    );
  }
}
