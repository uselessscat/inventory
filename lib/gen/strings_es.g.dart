///
/// Generated file. Do not edit.
///
// coverage:ignore-file
// ignore_for_file: type=lint, unused_import
// dart format off

part of 'strings.g.dart';

// Path: <root>
typedef TranslationsEs = Translations; // ignore: unused_element
class Translations with BaseTranslations<AppLocale, Translations> {
	/// Returns the current translations of the given [context].
	///
	/// Usage:
	/// final t = Translations.of(context);
	static Translations of(BuildContext context) => InheritedLocaleData.of<AppLocale, Translations>(context).translations;

	/// You can call this constructor and build your own translation instance of this locale.
	/// Constructing via the enum [AppLocale.build] is preferred.
	Translations({Map<String, Node>? overrides, PluralResolver? cardinalResolver, PluralResolver? ordinalResolver, TranslationMetadata<AppLocale, Translations>? meta})
		: assert(overrides == null, 'Set "translation_overrides: true" in order to enable this feature.'),
		  $meta = meta ?? TranslationMetadata(
		    locale: AppLocale.es,
		    overrides: overrides ?? {},
		    cardinalResolver: cardinalResolver,
		    ordinalResolver: ordinalResolver,
		  ) {
		$meta.setFlatMapFunction(_flatMapFunction);
	}

	/// Metadata for the translations of <es>.
	@override final TranslationMetadata<AppLocale, Translations> $meta;

	/// Access flat map
	dynamic operator[](String key) => $meta.getTranslation(key);

	late final Translations _root = this; // ignore: unused_field

	Translations $copyWith({TranslationMetadata<AppLocale, Translations>? meta}) => Translations(meta: meta ?? this.$meta);

	// Translations
	late final Translations$app$es app = Translations$app$es._(_root);
	late final Translations$common$es common = Translations$common$es._(_root);
	late final Translations$barcodeScanner$es barcodeScanner = Translations$barcodeScanner$es._(_root);
	late final Translations$validation$es validation = Translations$validation$es._(_root);
	late final Translations$inventory$es inventory = Translations$inventory$es._(_root);
}

// Path: app
class Translations$app$es {
	Translations$app$es._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// es: 'Inventario'
	String get title => 'Inventario';
}

// Path: common
class Translations$common$es {
	Translations$common$es._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// es: 'Reintentar'
	String get retry => 'Reintentar';

	/// es: 'Cancelar'
	String get cancel => 'Cancelar';

	/// es: 'Guardar'
	String get save => 'Guardar';
}

// Path: barcodeScanner
class Translations$barcodeScanner$es {
	Translations$barcodeScanner$es._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// es: 'Escanear código de barras'
	String get title => 'Escanear código de barras';

	/// es: 'Alinea el código de barras dentro del recuadro.'
	String get instructions => 'Alinea el código de barras dentro del recuadro.';

	/// es: 'No se pudo iniciar la cámara. Revisa el permiso de cámara e inténtalo nuevamente.'
	String get cameraError => 'No se pudo iniciar la cámara. Revisa el permiso de cámara e inténtalo nuevamente.';

	/// es: 'Encender flash'
	String get turnFlashOn => 'Encender flash';

	/// es: 'Apagar flash'
	String get turnFlashOff => 'Apagar flash';

	/// es: 'Cambiar cámara'
	String get switchCamera => 'Cambiar cámara';
}

// Path: validation
class Translations$validation$es {
	Translations$validation$es._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// es: 'El nombre es obligatorio.'
	String get createInventoryNameRequired => 'El nombre es obligatorio.';

	/// es: 'El nombre del producto es obligatorio.'
	String get createProductNameRequired => 'El nombre del producto es obligatorio.';

	/// es: 'Ingresa una cantidad válida.'
	String get stockMovementQuantityRequired => 'Ingresa una cantidad válida.';

	/// es: 'El nombre ingresado no coincide con el inventario.'
	String get deleteInventoryNameMismatch => 'El nombre ingresado no coincide con el inventario.';

	/// es: 'El nombre ingresado no coincide con el producto.'
	String get deleteProductNameMismatch => 'El nombre ingresado no coincide con el producto.';

	/// es: 'El nombre del inventario es obligatorio.'
	String get updateInventoryNameRequired => 'El nombre del inventario es obligatorio.';

	/// es: 'El nombre del producto es obligatorio.'
	String get updateProductNameRequired => 'El nombre del producto es obligatorio.';
}

// Path: inventory
class Translations$inventory$es {
	Translations$inventory$es._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations
	late final Translations$inventory$fields$es fields = Translations$inventory$fields$es._(_root);
	late final Translations$inventory$home$es home = Translations$inventory$home$es._(_root);
	late final Translations$inventory$createDialog$es createDialog = Translations$inventory$createDialog$es._(_root);
	late final Translations$inventory$detail$es detail = Translations$inventory$detail$es._(_root);
	late final Translations$inventory$productDialog$es productDialog = Translations$inventory$productDialog$es._(_root);
	late final Translations$inventory$productDetail$es productDetail = Translations$inventory$productDetail$es._(_root);
}

// Path: inventory.fields
class Translations$inventory$fields$es {
	Translations$inventory$fields$es._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// es: 'Nombre'
	String get nameLabel => 'Nombre';

	/// es: 'Ej. Bodega central'
	String get nameHint => 'Ej. Bodega central';

	/// es: 'Descripción'
	String get descriptionLabel => 'Descripción';

	/// es: 'Opcional'
	String get descriptionHint => 'Opcional';
}

// Path: inventory.home
class Translations$inventory$home$es {
	Translations$inventory$home$es._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// es: 'Inventarios'
	String get title => 'Inventarios';

	/// es: 'Crear inventario'
	String get createCta => 'Crear inventario';

	/// es: 'Sin descripción'
	String get noDescription => 'Sin descripción';

	/// es: 'No hay inventarios'
	String get emptyTitle => 'No hay inventarios';

	/// es: 'La tabla local inventories no tiene registros activos para mostrar.'
	String get emptyDescription => 'La tabla local inventories no tiene registros activos para mostrar.';

	/// es: 'No se pudo cargar el inventario'
	String get errorTitle => 'No se pudo cargar el inventario';
}

// Path: inventory.createDialog
class Translations$inventory$createDialog$es {
	Translations$inventory$createDialog$es._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// es: 'Nuevo inventario'
	String get title => 'Nuevo inventario';

	/// es: 'Ingresa un nombre'
	String get nameRequired => 'Ingresa un nombre';

	/// es: 'No se pudo crear el inventario: $details'
	String createError({required Object details}) => 'No se pudo crear el inventario: ${details}';
}

// Path: inventory.detail
class Translations$inventory$detail$es {
	Translations$inventory$detail$es._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// es: 'Inventario'
	String get notFoundTitle => 'Inventario';

	/// es: 'Inventario'
	String get errorTitle => 'Inventario';

	/// es: 'Productos'
	String get productsTab => 'Productos';

	/// es: 'Transacciones'
	String get transactionsTab => 'Transacciones';

	/// es: 'Detalles'
	String get detailsTab => 'Detalles';

	/// es: 'No se encontró el inventario.'
	String get notFoundMessage => 'No se encontró el inventario.';

	/// es: 'Ingresa un nombre'
	String get nameRequired => 'Ingresa un nombre';

	/// es: 'Cantidad de productos'
	String get productCountLabel => 'Cantidad de productos';

	/// es: 'Datos del inventario'
	String get dataActionsTitle => 'Datos del inventario';

	/// es: 'Importar'
	String get importCta => 'Importar';

	/// es: 'Exportar'
	String get exportCta => 'Exportar';

	/// es: 'La importación estará disponible próximamente.'
	String get importComingSoon => 'La importación estará disponible próximamente.';

	/// es: 'La exportación estará disponible próximamente.'
	String get exportComingSoon => 'La exportación estará disponible próximamente.';

	/// es: 'Eliminar inventario'
	String get deleteCta => 'Eliminar inventario';

	/// es: 'Eliminar inventario'
	String get deleteDialogTitle => 'Eliminar inventario';

	/// es: 'Esta acción es definitiva. Escribe exactamente "$name" para confirmar.'
	String deleteDialogMessage({required Object name}) => 'Esta acción es definitiva. Escribe exactamente "${name}" para confirmar.';

	/// es: 'Nombre del inventario'
	String get deleteConfirmationLabel => 'Nombre del inventario';

	/// es: 'Ingresa el nombre del inventario'
	String get deleteConfirmationRequired => 'Ingresa el nombre del inventario';

	/// es: 'El nombre ingresado no coincide'
	String get deleteConfirmationMismatch => 'El nombre ingresado no coincide';

	/// es: 'Eliminar definitivamente'
	String get deleteDefinitiveCta => 'Eliminar definitivamente';

	/// es: 'No se pudo eliminar el inventario: $details'
	String deleteError({required Object details}) => 'No se pudo eliminar el inventario: ${details}';

	/// es: 'Buscar producto'
	String get searchHint => 'Buscar producto';

	/// es: 'Crear producto'
	String get createProductCta => 'Crear producto';

	/// es: 'No hay productos en este inventario.'
	String get productsEmpty => 'No hay productos en este inventario.';

	/// es: 'No se pudieron cargar los productos.'
	String get productsError => 'No se pudieron cargar los productos.';

	/// es: 'No hay transacciones para mostrar.'
	String get transactionsEmpty => 'No hay transacciones para mostrar.';

	/// es: 'Sin barcode'
	String get noBarcode => 'Sin barcode';
}

// Path: inventory.productDialog
class Translations$inventory$productDialog$es {
	Translations$inventory$productDialog$es._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// es: 'Nuevo producto'
	String get title => 'Nuevo producto';

	/// es: 'Nombre'
	String get nameLabel => 'Nombre';

	/// es: 'Ej. Café molido'
	String get nameHint => 'Ej. Café molido';

	/// es: 'Barcode'
	String get barcodeLabel => 'Barcode';

	/// es: 'Opcional'
	String get barcodeHint => 'Opcional';

	/// es: 'Descripción'
	String get descriptionLabel => 'Descripción';

	/// es: 'Opcional'
	String get descriptionHint => 'Opcional';

	/// es: 'Categorías'
	String get categoriesLabel => 'Categorías';

	/// es: 'Ej. Café en grano'
	String get categoriesHint => 'Ej. Café en grano';

	/// es: 'Presiona Enter para agregar cada categoría.'
	String get categoriesHelper => 'Presiona Enter para agregar cada categoría.';

	/// es: 'Quitar categoría $name'
	String removeCategory({required Object name}) => 'Quitar categoría ${name}';

	/// es: 'Ingresa un nombre'
	String get nameRequired => 'Ingresa un nombre';

	/// es: 'No se pudo crear el producto: $details'
	String createError({required Object details}) => 'No se pudo crear el producto: ${details}';
}

// Path: inventory.productDetail
class Translations$inventory$productDetail$es {
	Translations$inventory$productDetail$es._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// es: 'Producto'
	String get notFoundTitle => 'Producto';

	/// es: 'Producto'
	String get errorTitle => 'Producto';

	/// es: 'Detalles'
	String get detailsTab => 'Detalles';

	/// es: 'Operación'
	String get operationTab => 'Operación';

	/// es: 'Transacciones'
	String get transactionsTab => 'Transacciones';

	/// es: 'Tipo de movimiento'
	String get operationTypeLabel => 'Tipo de movimiento';

	/// es: 'Entrada'
	String get operationIn => 'Entrada';

	/// es: 'Salida'
	String get operationOut => 'Salida';

	/// es: 'Ajuste'
	String get operationAdjustment => 'Ajuste';

	/// es: 'Cantidad'
	String get quantityLabel => 'Cantidad';

	/// es: 'Ingresa una cantidad'
	String get quantityRequired => 'Ingresa una cantidad';

	/// es: 'Nota'
	String get noteLabel => 'Nota';

	/// es: 'Opcional'
	String get noteHint => 'Opcional';

	/// es: 'Eliminar producto'
	String get deleteCta => 'Eliminar producto';

	/// es: 'Eliminar producto'
	String get deleteDialogTitle => 'Eliminar producto';

	/// es: 'Esta acción quitará el producto de este inventario. Escribe exactamente "$name" para confirmar.'
	String deleteDialogMessage({required Object name}) => 'Esta acción quitará el producto de este inventario. Escribe exactamente "${name}" para confirmar.';

	/// es: 'Nombre del producto'
	String get deleteConfirmationLabel => 'Nombre del producto';

	/// es: 'Ingresa el nombre del producto'
	String get deleteConfirmationRequired => 'Ingresa el nombre del producto';

	/// es: 'El nombre ingresado no coincide'
	String get deleteConfirmationMismatch => 'El nombre ingresado no coincide';

	/// es: 'Eliminar definitivamente'
	String get deleteDefinitiveCta => 'Eliminar definitivamente';

	/// es: 'No se pudo eliminar el producto: $details'
	String deleteError({required Object details}) => 'No se pudo eliminar el producto: ${details}';

	/// es: 'No hay transacciones para mostrar.'
	String get movementsEmpty => 'No hay transacciones para mostrar.';

	/// es: 'No se pudieron cargar las transacciones.'
	String get movementsError => 'No se pudieron cargar las transacciones.';
}

/// The flat map containing all translations for locale <es>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on Translations {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
			'app.title' => 'Inventario',
			'common.retry' => 'Reintentar',
			'common.cancel' => 'Cancelar',
			'common.save' => 'Guardar',
			'barcodeScanner.title' => 'Escanear código de barras',
			'barcodeScanner.instructions' => 'Alinea el código de barras dentro del recuadro.',
			'barcodeScanner.cameraError' => 'No se pudo iniciar la cámara. Revisa el permiso de cámara e inténtalo nuevamente.',
			'barcodeScanner.turnFlashOn' => 'Encender flash',
			'barcodeScanner.turnFlashOff' => 'Apagar flash',
			'barcodeScanner.switchCamera' => 'Cambiar cámara',
			'validation.createInventoryNameRequired' => 'El nombre es obligatorio.',
			'validation.createProductNameRequired' => 'El nombre del producto es obligatorio.',
			'validation.stockMovementQuantityRequired' => 'Ingresa una cantidad válida.',
			'validation.deleteInventoryNameMismatch' => 'El nombre ingresado no coincide con el inventario.',
			'validation.deleteProductNameMismatch' => 'El nombre ingresado no coincide con el producto.',
			'validation.updateInventoryNameRequired' => 'El nombre del inventario es obligatorio.',
			'validation.updateProductNameRequired' => 'El nombre del producto es obligatorio.',
			'inventory.fields.nameLabel' => 'Nombre',
			'inventory.fields.nameHint' => 'Ej. Bodega central',
			'inventory.fields.descriptionLabel' => 'Descripción',
			'inventory.fields.descriptionHint' => 'Opcional',
			'inventory.home.title' => 'Inventarios',
			'inventory.home.createCta' => 'Crear inventario',
			'inventory.home.noDescription' => 'Sin descripción',
			'inventory.home.emptyTitle' => 'No hay inventarios',
			'inventory.home.emptyDescription' => 'La tabla local inventories no tiene registros activos para mostrar.',
			'inventory.home.errorTitle' => 'No se pudo cargar el inventario',
			'inventory.createDialog.title' => 'Nuevo inventario',
			'inventory.createDialog.nameRequired' => 'Ingresa un nombre',
			'inventory.createDialog.createError' => ({required Object details}) => 'No se pudo crear el inventario: ${details}',
			'inventory.detail.notFoundTitle' => 'Inventario',
			'inventory.detail.errorTitle' => 'Inventario',
			'inventory.detail.productsTab' => 'Productos',
			'inventory.detail.transactionsTab' => 'Transacciones',
			'inventory.detail.detailsTab' => 'Detalles',
			'inventory.detail.notFoundMessage' => 'No se encontró el inventario.',
			'inventory.detail.nameRequired' => 'Ingresa un nombre',
			'inventory.detail.productCountLabel' => 'Cantidad de productos',
			'inventory.detail.dataActionsTitle' => 'Datos del inventario',
			'inventory.detail.importCta' => 'Importar',
			'inventory.detail.exportCta' => 'Exportar',
			'inventory.detail.importComingSoon' => 'La importación estará disponible próximamente.',
			'inventory.detail.exportComingSoon' => 'La exportación estará disponible próximamente.',
			'inventory.detail.deleteCta' => 'Eliminar inventario',
			'inventory.detail.deleteDialogTitle' => 'Eliminar inventario',
			'inventory.detail.deleteDialogMessage' => ({required Object name}) => 'Esta acción es definitiva. Escribe exactamente "${name}" para confirmar.',
			'inventory.detail.deleteConfirmationLabel' => 'Nombre del inventario',
			'inventory.detail.deleteConfirmationRequired' => 'Ingresa el nombre del inventario',
			'inventory.detail.deleteConfirmationMismatch' => 'El nombre ingresado no coincide',
			'inventory.detail.deleteDefinitiveCta' => 'Eliminar definitivamente',
			'inventory.detail.deleteError' => ({required Object details}) => 'No se pudo eliminar el inventario: ${details}',
			'inventory.detail.searchHint' => 'Buscar producto',
			'inventory.detail.createProductCta' => 'Crear producto',
			'inventory.detail.productsEmpty' => 'No hay productos en este inventario.',
			'inventory.detail.productsError' => 'No se pudieron cargar los productos.',
			'inventory.detail.transactionsEmpty' => 'No hay transacciones para mostrar.',
			'inventory.detail.noBarcode' => 'Sin barcode',
			'inventory.productDialog.title' => 'Nuevo producto',
			'inventory.productDialog.nameLabel' => 'Nombre',
			'inventory.productDialog.nameHint' => 'Ej. Café molido',
			'inventory.productDialog.barcodeLabel' => 'Barcode',
			'inventory.productDialog.barcodeHint' => 'Opcional',
			'inventory.productDialog.descriptionLabel' => 'Descripción',
			'inventory.productDialog.descriptionHint' => 'Opcional',
			'inventory.productDialog.categoriesLabel' => 'Categorías',
			'inventory.productDialog.categoriesHint' => 'Ej. Café en grano',
			'inventory.productDialog.categoriesHelper' => 'Presiona Enter para agregar cada categoría.',
			'inventory.productDialog.removeCategory' => ({required Object name}) => 'Quitar categoría ${name}',
			'inventory.productDialog.nameRequired' => 'Ingresa un nombre',
			'inventory.productDialog.createError' => ({required Object details}) => 'No se pudo crear el producto: ${details}',
			'inventory.productDetail.notFoundTitle' => 'Producto',
			'inventory.productDetail.errorTitle' => 'Producto',
			'inventory.productDetail.detailsTab' => 'Detalles',
			'inventory.productDetail.operationTab' => 'Operación',
			'inventory.productDetail.transactionsTab' => 'Transacciones',
			'inventory.productDetail.operationTypeLabel' => 'Tipo de movimiento',
			'inventory.productDetail.operationIn' => 'Entrada',
			'inventory.productDetail.operationOut' => 'Salida',
			'inventory.productDetail.operationAdjustment' => 'Ajuste',
			'inventory.productDetail.quantityLabel' => 'Cantidad',
			'inventory.productDetail.quantityRequired' => 'Ingresa una cantidad',
			'inventory.productDetail.noteLabel' => 'Nota',
			'inventory.productDetail.noteHint' => 'Opcional',
			'inventory.productDetail.deleteCta' => 'Eliminar producto',
			'inventory.productDetail.deleteDialogTitle' => 'Eliminar producto',
			'inventory.productDetail.deleteDialogMessage' => ({required Object name}) => 'Esta acción quitará el producto de este inventario. Escribe exactamente "${name}" para confirmar.',
			'inventory.productDetail.deleteConfirmationLabel' => 'Nombre del producto',
			'inventory.productDetail.deleteConfirmationRequired' => 'Ingresa el nombre del producto',
			'inventory.productDetail.deleteConfirmationMismatch' => 'El nombre ingresado no coincide',
			'inventory.productDetail.deleteDefinitiveCta' => 'Eliminar definitivamente',
			'inventory.productDetail.deleteError' => ({required Object details}) => 'No se pudo eliminar el producto: ${details}',
			'inventory.productDetail.movementsEmpty' => 'No hay transacciones para mostrar.',
			'inventory.productDetail.movementsError' => 'No se pudieron cargar las transacciones.',
			_ => null,
		};
	}
}
