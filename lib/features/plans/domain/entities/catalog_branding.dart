import 'package:equatable/equatable.dart';

class CustomCatalogPage extends Equatable {
  final String id;
  final String title;
  final String content;
  final String backgroundUrl;

  const CustomCatalogPage({
    required this.id,
    this.title = '',
    this.content = '',
    this.backgroundUrl = '',
  });

  CustomCatalogPage copyWith({String? title, String? content, String? backgroundUrl}) {
    return CustomCatalogPage(
      id: id,
      title: title ?? this.title,
      content: content ?? this.content,
      backgroundUrl: backgroundUrl ?? this.backgroundUrl,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'content': content,
    'backgroundUrl': backgroundUrl,
  };

  factory CustomCatalogPage.fromJson(Map<String, dynamic> json) => CustomCatalogPage(
    id: json['id'] ?? '',
    title: json['title'] ?? '',
    content: json['content'] ?? '',
    backgroundUrl: json['backgroundUrl'] ?? '',
  );

  @override
  List<Object?> get props => [id, title, content, backgroundUrl];
}

class CatalogBranding extends Equatable {
  final String businessModelImageUrl1;
  final String businessModelImageUrl2;
  final String advantagesImageUrl;
  final String coverBackgroundImageUrl;
  final String institutionalBackgroundImageUrl;
  final String planPagesBackgroundImageUrl;
  final String coverOverrideUrl;
  final String businessModelOverrideUrl;
  final String advantagesOverrideUrl;
  final String preparedBy;
  final String contactPhone;
  final String contactEmail;
  final String contactInstagram;
  
  // New cosmetic options
  final String primaryColorHex;
  final String businessModelText;
  final String advantagesFooterTitle;
  final String advantagesFooterSubtitle;
  final bool showPianoKeys;

  // Custom Pages
  final List<CustomCatalogPage> customPages;

  const CatalogBranding({
    this.businessModelImageUrl1 = '',
    this.businessModelImageUrl2 = '',
    this.advantagesImageUrl = '',
    this.coverBackgroundImageUrl = '',
    this.institutionalBackgroundImageUrl = '',
    this.planPagesBackgroundImageUrl = '',
    this.coverOverrideUrl = '',
    this.businessModelOverrideUrl = '',
    this.advantagesOverrideUrl = '',
    this.preparedBy = 'Gilmar Filho',
    this.contactPhone = '41 9 8400-1454',
    this.contactEmail = 'alisistemas.dev@gmail.com',
    this.contactInstagram = '@in_your_hands_ofc',
    this.primaryColorHex = '#2196F3',
    this.businessModelText = 'A In Your Hands terceiriza o seu serviço de compras e abastecimento de produtos!',
    this.advantagesFooterTitle = 'Economize em seus pedidos!',
    this.advantagesFooterSubtitle = 'Peça a quantidade média de saída de seus produtos!',
    this.showPianoKeys = true,
    this.customPages = const [],
  });

  CatalogBranding copyWith({
    String? businessModelImageUrl1,
    String? businessModelImageUrl2,
    String? advantagesImageUrl,
    String? coverBackgroundImageUrl,
    String? institutionalBackgroundImageUrl,
    String? planPagesBackgroundImageUrl,
    String? coverOverrideUrl,
    String? businessModelOverrideUrl,
    String? advantagesOverrideUrl,
    String? preparedBy,
    String? contactPhone,
    String? contactEmail,
    String? contactInstagram,
    String? primaryColorHex,
    String? businessModelText,
    String? advantagesFooterTitle,
    String? advantagesFooterSubtitle,
    bool? showPianoKeys,
    List<CustomCatalogPage>? customPages,
  }) {
    return CatalogBranding(
      businessModelImageUrl1: businessModelImageUrl1 ?? this.businessModelImageUrl1,
      businessModelImageUrl2: businessModelImageUrl2 ?? this.businessModelImageUrl2,
      advantagesImageUrl: advantagesImageUrl ?? this.advantagesImageUrl,
      coverBackgroundImageUrl: coverBackgroundImageUrl ?? this.coverBackgroundImageUrl,
      institutionalBackgroundImageUrl: institutionalBackgroundImageUrl ?? this.institutionalBackgroundImageUrl,
      planPagesBackgroundImageUrl: planPagesBackgroundImageUrl ?? this.planPagesBackgroundImageUrl,
      coverOverrideUrl: coverOverrideUrl ?? this.coverOverrideUrl,
      businessModelOverrideUrl: businessModelOverrideUrl ?? this.businessModelOverrideUrl,
      advantagesOverrideUrl: advantagesOverrideUrl ?? this.advantagesOverrideUrl,
      preparedBy: preparedBy ?? this.preparedBy,
      contactPhone: contactPhone ?? this.contactPhone,
      contactEmail: contactEmail ?? this.contactEmail,
      contactInstagram: contactInstagram ?? this.contactInstagram,
      primaryColorHex: primaryColorHex ?? this.primaryColorHex,
      businessModelText: businessModelText ?? this.businessModelText,
      advantagesFooterTitle: advantagesFooterTitle ?? this.advantagesFooterTitle,
      advantagesFooterSubtitle: advantagesFooterSubtitle ?? this.advantagesFooterSubtitle,
      showPianoKeys: showPianoKeys ?? this.showPianoKeys,
      customPages: customPages ?? this.customPages,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'businessModelImageUrl1': businessModelImageUrl1,
      'businessModelImageUrl2': businessModelImageUrl2,
      'advantagesImageUrl': advantagesImageUrl,
      'coverBackgroundImageUrl': coverBackgroundImageUrl,
      'institutionalBackgroundImageUrl': institutionalBackgroundImageUrl,
      'planPagesBackgroundImageUrl': planPagesBackgroundImageUrl,
      'coverOverrideUrl': coverOverrideUrl,
      'businessModelOverrideUrl': businessModelOverrideUrl,
      'advantagesOverrideUrl': advantagesOverrideUrl,
      'preparedBy': preparedBy,
      'contactPhone': contactPhone,
      'contactEmail': contactEmail,
      'contactInstagram': contactInstagram,
      'primaryColorHex': primaryColorHex,
      'businessModelText': businessModelText,
      'advantagesFooterTitle': advantagesFooterTitle,
      'advantagesFooterSubtitle': advantagesFooterSubtitle,
      'showPianoKeys': showPianoKeys,
      'customPages': customPages.map((e) => e.toJson()).toList(),
    };
  }

  factory CatalogBranding.fromJson(Map<String, dynamic> json) {
    return CatalogBranding(
      businessModelImageUrl1: json['businessModelImageUrl1'] ?? '',
      businessModelImageUrl2: json['businessModelImageUrl2'] ?? '',
      advantagesImageUrl: json['advantagesImageUrl'] ?? '',
      coverBackgroundImageUrl: json['coverBackgroundImageUrl'] ?? '',
      institutionalBackgroundImageUrl: json['institutionalBackgroundImageUrl'] ?? '',
      planPagesBackgroundImageUrl: json['planPagesBackgroundImageUrl'] ?? '',
      coverOverrideUrl: json['coverOverrideUrl'] ?? '',
      businessModelOverrideUrl: json['businessModelOverrideUrl'] ?? '',
      advantagesOverrideUrl: json['advantagesOverrideUrl'] ?? '',
      preparedBy: json['preparedBy'] ?? 'Gilmar Filho',
      contactPhone: json['contactPhone'] ?? '41 9 8400-1454',
      contactEmail: json['contactEmail'] ?? 'alisistemas.dev@gmail.com',
      contactInstagram: json['contactInstagram'] ?? '@in_your_hands_ofc',
      primaryColorHex: json['primaryColorHex'] ?? '#2196F3',
      businessModelText: json['businessModelText'] ?? 'A In Your Hands terceiriza o seu serviço de compras e abastecimento de produtos!',
      advantagesFooterTitle: json['advantagesFooterTitle'] ?? 'Economize em seus pedidos!',
      advantagesFooterSubtitle: json['advantagesFooterSubtitle'] ?? 'Peça a quantidade média de saída de seus produtos!',
      showPianoKeys: json['showPianoKeys'] ?? true,
      customPages: (json['customPages'] as List?)?.map((e) => CustomCatalogPage.fromJson(e)).toList() ?? const [],
    );
  }

  @override
  List<Object?> get props => [
    businessModelImageUrl1, 
    businessModelImageUrl2, 
    advantagesImageUrl,
    coverBackgroundImageUrl,
    institutionalBackgroundImageUrl,
    planPagesBackgroundImageUrl,
    coverOverrideUrl,
    businessModelOverrideUrl,
    advantagesOverrideUrl,
    preparedBy,
    contactPhone,
    contactEmail,
    contactInstagram,
    primaryColorHex,
    businessModelText,
    advantagesFooterTitle,
    advantagesFooterSubtitle,
    showPianoKeys,
    customPages,
  ];
}
