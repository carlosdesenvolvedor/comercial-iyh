// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'product.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Product {
  String get id;
  String get code;
  String get description;
  String get model;
  String get brand;
  @JsonKey(name: 'cost_price')
  double get costPrice;
  double get margin;
  @JsonKey(name: 'total_price')
  double get totalPrice;
  @JsonKey(name: 'market_average')
  double get marketAverage;
  @JsonKey(name: 'expected_profit')
  double get expectedProfit;
  String get category;
  @JsonKey(name: 'supplier_id')
  String get supplierId;
  double get quantity;
  @JsonKey(name: 'image_url')
  String? get imageUrl;

  /// Create a copy of Product
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $ProductCopyWith<Product> get copyWith =>
      _$ProductCopyWithImpl<Product>(this as Product, _$identity);

  /// Serializes this Product to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is Product &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.code, code) || other.code == code) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.model, model) || other.model == model) &&
            (identical(other.brand, brand) || other.brand == brand) &&
            (identical(other.costPrice, costPrice) ||
                other.costPrice == costPrice) &&
            (identical(other.margin, margin) || other.margin == margin) &&
            (identical(other.totalPrice, totalPrice) ||
                other.totalPrice == totalPrice) &&
            (identical(other.marketAverage, marketAverage) ||
                other.marketAverage == marketAverage) &&
            (identical(other.expectedProfit, expectedProfit) ||
                other.expectedProfit == expectedProfit) &&
            (identical(other.category, category) ||
                other.category == category) &&
            (identical(other.supplierId, supplierId) ||
                other.supplierId == supplierId) &&
            (identical(other.quantity, quantity) ||
                other.quantity == quantity) &&
            (identical(other.imageUrl, imageUrl) ||
                other.imageUrl == imageUrl));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      code,
      description,
      model,
      brand,
      costPrice,
      margin,
      totalPrice,
      marketAverage,
      expectedProfit,
      category,
      supplierId,
      quantity,
      imageUrl);

  @override
  String toString() {
    return 'Product(id: $id, code: $code, description: $description, model: $model, brand: $brand, costPrice: $costPrice, margin: $margin, totalPrice: $totalPrice, marketAverage: $marketAverage, expectedProfit: $expectedProfit, category: $category, supplierId: $supplierId, quantity: $quantity, imageUrl: $imageUrl)';
  }
}

/// @nodoc
abstract mixin class $ProductCopyWith<$Res> {
  factory $ProductCopyWith(Product value, $Res Function(Product) _then) =
      _$ProductCopyWithImpl;
  @useResult
  $Res call(
      {String id,
      String code,
      String description,
      String model,
      String brand,
      @JsonKey(name: 'cost_price') double costPrice,
      double margin,
      @JsonKey(name: 'total_price') double totalPrice,
      @JsonKey(name: 'market_average') double marketAverage,
      @JsonKey(name: 'expected_profit') double expectedProfit,
      String category,
      @JsonKey(name: 'supplier_id') String supplierId,
      double quantity,
      @JsonKey(name: 'image_url') String? imageUrl});
}

/// @nodoc
class _$ProductCopyWithImpl<$Res> implements $ProductCopyWith<$Res> {
  _$ProductCopyWithImpl(this._self, this._then);

  final Product _self;
  final $Res Function(Product) _then;

  /// Create a copy of Product
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? code = null,
    Object? description = null,
    Object? model = null,
    Object? brand = null,
    Object? costPrice = null,
    Object? margin = null,
    Object? totalPrice = null,
    Object? marketAverage = null,
    Object? expectedProfit = null,
    Object? category = null,
    Object? supplierId = null,
    Object? quantity = null,
    Object? imageUrl = freezed,
  }) {
    return _then(_self.copyWith(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      code: null == code
          ? _self.code
          : code // ignore: cast_nullable_to_non_nullable
              as String,
      description: null == description
          ? _self.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
      model: null == model
          ? _self.model
          : model // ignore: cast_nullable_to_non_nullable
              as String,
      brand: null == brand
          ? _self.brand
          : brand // ignore: cast_nullable_to_non_nullable
              as String,
      costPrice: null == costPrice
          ? _self.costPrice
          : costPrice // ignore: cast_nullable_to_non_nullable
              as double,
      margin: null == margin
          ? _self.margin
          : margin // ignore: cast_nullable_to_non_nullable
              as double,
      totalPrice: null == totalPrice
          ? _self.totalPrice
          : totalPrice // ignore: cast_nullable_to_non_nullable
              as double,
      marketAverage: null == marketAverage
          ? _self.marketAverage
          : marketAverage // ignore: cast_nullable_to_non_nullable
              as double,
      expectedProfit: null == expectedProfit
          ? _self.expectedProfit
          : expectedProfit // ignore: cast_nullable_to_non_nullable
              as double,
      category: null == category
          ? _self.category
          : category // ignore: cast_nullable_to_non_nullable
              as String,
      supplierId: null == supplierId
          ? _self.supplierId
          : supplierId // ignore: cast_nullable_to_non_nullable
              as String,
      quantity: null == quantity
          ? _self.quantity
          : quantity // ignore: cast_nullable_to_non_nullable
              as double,
      imageUrl: freezed == imageUrl
          ? _self.imageUrl
          : imageUrl // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// Adds pattern-matching-related methods to [Product].
extension ProductPatterns on Product {
  /// A variant of `map` that fallback to returning `orElse`.
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case final Subclass value:
  ///     return ...;
  ///   case _:
  ///     return orElse();
  /// }
  /// ```

  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>(
    TResult Function(_Product value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _Product() when $default != null:
        return $default(_that);
      case _:
        return orElse();
    }
  }

  /// A `switch`-like method, using callbacks.
  ///
  /// Callbacks receives the raw object, upcasted.
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case final Subclass value:
  ///     return ...;
  ///   case final Subclass2 value:
  ///     return ...;
  /// }
  /// ```

  @optionalTypeArgs
  TResult map<TResult extends Object?>(
    TResult Function(_Product value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _Product():
        return $default(_that);
      case _:
        throw StateError('Unexpected subclass');
    }
  }

  /// A variant of `map` that fallback to returning `null`.
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case final Subclass value:
  ///     return ...;
  ///   case _:
  ///     return null;
  /// }
  /// ```

  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>(
    TResult? Function(_Product value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _Product() when $default != null:
        return $default(_that);
      case _:
        return null;
    }
  }

  /// A variant of `when` that fallback to an `orElse` callback.
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case Subclass(:final field):
  ///     return ...;
  ///   case _:
  ///     return orElse();
  /// }
  /// ```

  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>(
    TResult Function(
            String id,
            String code,
            String description,
            String model,
            String brand,
            @JsonKey(name: 'cost_price') double costPrice,
            double margin,
            @JsonKey(name: 'total_price') double totalPrice,
            @JsonKey(name: 'market_average') double marketAverage,
            @JsonKey(name: 'expected_profit') double expectedProfit,
            String category,
            @JsonKey(name: 'supplier_id') String supplierId,
            double quantity,
            @JsonKey(name: 'image_url') String? imageUrl)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _Product() when $default != null:
        return $default(
            _that.id,
            _that.code,
            _that.description,
            _that.model,
            _that.brand,
            _that.costPrice,
            _that.margin,
            _that.totalPrice,
            _that.marketAverage,
            _that.expectedProfit,
            _that.category,
            _that.supplierId,
            _that.quantity,
            _that.imageUrl);
      case _:
        return orElse();
    }
  }

  /// A `switch`-like method, using callbacks.
  ///
  /// As opposed to `map`, this offers destructuring.
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case Subclass(:final field):
  ///     return ...;
  ///   case Subclass2(:final field2):
  ///     return ...;
  /// }
  /// ```

  @optionalTypeArgs
  TResult when<TResult extends Object?>(
    TResult Function(
            String id,
            String code,
            String description,
            String model,
            String brand,
            @JsonKey(name: 'cost_price') double costPrice,
            double margin,
            @JsonKey(name: 'total_price') double totalPrice,
            @JsonKey(name: 'market_average') double marketAverage,
            @JsonKey(name: 'expected_profit') double expectedProfit,
            String category,
            @JsonKey(name: 'supplier_id') String supplierId,
            double quantity,
            @JsonKey(name: 'image_url') String? imageUrl)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _Product():
        return $default(
            _that.id,
            _that.code,
            _that.description,
            _that.model,
            _that.brand,
            _that.costPrice,
            _that.margin,
            _that.totalPrice,
            _that.marketAverage,
            _that.expectedProfit,
            _that.category,
            _that.supplierId,
            _that.quantity,
            _that.imageUrl);
      case _:
        throw StateError('Unexpected subclass');
    }
  }

  /// A variant of `when` that fallback to returning `null`
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case Subclass(:final field):
  ///     return ...;
  ///   case _:
  ///     return null;
  /// }
  /// ```

  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>(
    TResult? Function(
            String id,
            String code,
            String description,
            String model,
            String brand,
            @JsonKey(name: 'cost_price') double costPrice,
            double margin,
            @JsonKey(name: 'total_price') double totalPrice,
            @JsonKey(name: 'market_average') double marketAverage,
            @JsonKey(name: 'expected_profit') double expectedProfit,
            String category,
            @JsonKey(name: 'supplier_id') String supplierId,
            double quantity,
            @JsonKey(name: 'image_url') String? imageUrl)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _Product() when $default != null:
        return $default(
            _that.id,
            _that.code,
            _that.description,
            _that.model,
            _that.brand,
            _that.costPrice,
            _that.margin,
            _that.totalPrice,
            _that.marketAverage,
            _that.expectedProfit,
            _that.category,
            _that.supplierId,
            _that.quantity,
            _that.imageUrl);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _Product implements Product {
  const _Product(
      {required this.id,
      required this.code,
      required this.description,
      required this.model,
      required this.brand,
      @JsonKey(name: 'cost_price') required this.costPrice,
      required this.margin,
      @JsonKey(name: 'total_price') required this.totalPrice,
      @JsonKey(name: 'market_average') required this.marketAverage,
      @JsonKey(name: 'expected_profit') required this.expectedProfit,
      required this.category,
      @JsonKey(name: 'supplier_id') required this.supplierId,
      this.quantity = 0.0,
      @JsonKey(name: 'image_url') this.imageUrl});
  factory _Product.fromJson(Map<String, dynamic> json) =>
      _$ProductFromJson(json);

  @override
  final String id;
  @override
  final String code;
  @override
  final String description;
  @override
  final String model;
  @override
  final String brand;
  @override
  @JsonKey(name: 'cost_price')
  final double costPrice;
  @override
  final double margin;
  @override
  @JsonKey(name: 'total_price')
  final double totalPrice;
  @override
  @JsonKey(name: 'market_average')
  final double marketAverage;
  @override
  @JsonKey(name: 'expected_profit')
  final double expectedProfit;
  @override
  final String category;
  @override
  @JsonKey(name: 'supplier_id')
  final String supplierId;
  @override
  @JsonKey()
  final double quantity;
  @override
  @JsonKey(name: 'image_url')
  final String? imageUrl;

  /// Create a copy of Product
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$ProductCopyWith<_Product> get copyWith =>
      __$ProductCopyWithImpl<_Product>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$ProductToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _Product &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.code, code) || other.code == code) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.model, model) || other.model == model) &&
            (identical(other.brand, brand) || other.brand == brand) &&
            (identical(other.costPrice, costPrice) ||
                other.costPrice == costPrice) &&
            (identical(other.margin, margin) || other.margin == margin) &&
            (identical(other.totalPrice, totalPrice) ||
                other.totalPrice == totalPrice) &&
            (identical(other.marketAverage, marketAverage) ||
                other.marketAverage == marketAverage) &&
            (identical(other.expectedProfit, expectedProfit) ||
                other.expectedProfit == expectedProfit) &&
            (identical(other.category, category) ||
                other.category == category) &&
            (identical(other.supplierId, supplierId) ||
                other.supplierId == supplierId) &&
            (identical(other.quantity, quantity) ||
                other.quantity == quantity) &&
            (identical(other.imageUrl, imageUrl) ||
                other.imageUrl == imageUrl));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      code,
      description,
      model,
      brand,
      costPrice,
      margin,
      totalPrice,
      marketAverage,
      expectedProfit,
      category,
      supplierId,
      quantity,
      imageUrl);

  @override
  String toString() {
    return 'Product(id: $id, code: $code, description: $description, model: $model, brand: $brand, costPrice: $costPrice, margin: $margin, totalPrice: $totalPrice, marketAverage: $marketAverage, expectedProfit: $expectedProfit, category: $category, supplierId: $supplierId, quantity: $quantity, imageUrl: $imageUrl)';
  }
}

/// @nodoc
abstract mixin class _$ProductCopyWith<$Res> implements $ProductCopyWith<$Res> {
  factory _$ProductCopyWith(_Product value, $Res Function(_Product) _then) =
      __$ProductCopyWithImpl;
  @override
  @useResult
  $Res call(
      {String id,
      String code,
      String description,
      String model,
      String brand,
      @JsonKey(name: 'cost_price') double costPrice,
      double margin,
      @JsonKey(name: 'total_price') double totalPrice,
      @JsonKey(name: 'market_average') double marketAverage,
      @JsonKey(name: 'expected_profit') double expectedProfit,
      String category,
      @JsonKey(name: 'supplier_id') String supplierId,
      double quantity,
      @JsonKey(name: 'image_url') String? imageUrl});
}

/// @nodoc
class __$ProductCopyWithImpl<$Res> implements _$ProductCopyWith<$Res> {
  __$ProductCopyWithImpl(this._self, this._then);

  final _Product _self;
  final $Res Function(_Product) _then;

  /// Create a copy of Product
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
    Object? code = null,
    Object? description = null,
    Object? model = null,
    Object? brand = null,
    Object? costPrice = null,
    Object? margin = null,
    Object? totalPrice = null,
    Object? marketAverage = null,
    Object? expectedProfit = null,
    Object? category = null,
    Object? supplierId = null,
    Object? quantity = null,
    Object? imageUrl = freezed,
  }) {
    return _then(_Product(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      code: null == code
          ? _self.code
          : code // ignore: cast_nullable_to_non_nullable
              as String,
      description: null == description
          ? _self.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
      model: null == model
          ? _self.model
          : model // ignore: cast_nullable_to_non_nullable
              as String,
      brand: null == brand
          ? _self.brand
          : brand // ignore: cast_nullable_to_non_nullable
              as String,
      costPrice: null == costPrice
          ? _self.costPrice
          : costPrice // ignore: cast_nullable_to_non_nullable
              as double,
      margin: null == margin
          ? _self.margin
          : margin // ignore: cast_nullable_to_non_nullable
              as double,
      totalPrice: null == totalPrice
          ? _self.totalPrice
          : totalPrice // ignore: cast_nullable_to_non_nullable
              as double,
      marketAverage: null == marketAverage
          ? _self.marketAverage
          : marketAverage // ignore: cast_nullable_to_non_nullable
              as double,
      expectedProfit: null == expectedProfit
          ? _self.expectedProfit
          : expectedProfit // ignore: cast_nullable_to_non_nullable
              as double,
      category: null == category
          ? _self.category
          : category // ignore: cast_nullable_to_non_nullable
              as String,
      supplierId: null == supplierId
          ? _self.supplierId
          : supplierId // ignore: cast_nullable_to_non_nullable
              as String,
      quantity: null == quantity
          ? _self.quantity
          : quantity // ignore: cast_nullable_to_non_nullable
              as double,
      imageUrl: freezed == imageUrl
          ? _self.imageUrl
          : imageUrl // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

// dart format on
