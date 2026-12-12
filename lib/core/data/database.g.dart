// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $ArticlesTable extends Articles with TableInfo<$ArticlesTable, Article> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ArticlesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nomMeta = const VerificationMeta('nom');
  @override
  late final GeneratedColumn<String> nom = GeneratedColumn<String>(
    'nom',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categorieMeta = const VerificationMeta(
    'categorie',
  );
  @override
  late final GeneratedColumn<String> categorie = GeneratedColumn<String>(
    'categorie',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('Divers'),
  );
  static const VerificationMeta _dateAchatMeta = const VerificationMeta(
    'dateAchat',
  );
  @override
  late final GeneratedColumn<DateTime> dateAchat = GeneratedColumn<DateTime>(
    'date_achat',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _prixAchatMeta = const VerificationMeta(
    'prixAchat',
  );
  @override
  late final GeneratedColumn<double> prixAchat = GeneratedColumn<double>(
    'prix_achat',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lieuAchatMeta = const VerificationMeta(
    'lieuAchat',
  );
  @override
  late final GeneratedColumn<String> lieuAchat = GeneratedColumn<String>(
    'lieu_achat',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _statutMeta = const VerificationMeta('statut');
  @override
  late final GeneratedColumn<String> statut = GeneratedColumn<String>(
    'statut',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: Constant(StatutArticle.enStock.code),
  );
  static const VerificationMeta _prixVenteViseMeta = const VerificationMeta(
    'prixVenteVise',
  );
  @override
  late final GeneratedColumn<double> prixVenteVise = GeneratedColumn<double>(
    'prix_vente_vise',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fraisEnvoiEstimeMeta = const VerificationMeta(
    'fraisEnvoiEstime',
  );
  @override
  late final GeneratedColumn<double> fraisEnvoiEstime = GeneratedColumn<double>(
    'frais_envoi_estime',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _autresFraisMeta = const VerificationMeta(
    'autresFrais',
  );
  @override
  late final GeneratedColumn<double> autresFrais = GeneratedColumn<double>(
    'autres_frais',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _plateformeMeta = const VerificationMeta(
    'plateforme',
  );
  @override
  late final GeneratedColumn<String> plateforme = GeneratedColumn<String>(
    'plateforme',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _photoPathMeta = const VerificationMeta(
    'photoPath',
  );
  @override
  late final GeneratedColumn<String> photoPath = GeneratedColumn<String>(
    'photo_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _creeLeMeta = const VerificationMeta('creeLe');
  @override
  late final GeneratedColumn<DateTime> creeLe = GeneratedColumn<DateTime>(
    'cree_le',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    nom,
    categorie,
    dateAchat,
    prixAchat,
    lieuAchat,
    statut,
    prixVenteVise,
    fraisEnvoiEstime,
    autresFrais,
    plateforme,
    photoPath,
    creeLe,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'articles';
  @override
  VerificationContext validateIntegrity(
    Insertable<Article> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('nom')) {
      context.handle(
        _nomMeta,
        nom.isAcceptableOrUnknown(data['nom']!, _nomMeta),
      );
    } else if (isInserting) {
      context.missing(_nomMeta);
    }
    if (data.containsKey('categorie')) {
      context.handle(
        _categorieMeta,
        categorie.isAcceptableOrUnknown(data['categorie']!, _categorieMeta),
      );
    }
    if (data.containsKey('date_achat')) {
      context.handle(
        _dateAchatMeta,
        dateAchat.isAcceptableOrUnknown(data['date_achat']!, _dateAchatMeta),
      );
    } else if (isInserting) {
      context.missing(_dateAchatMeta);
    }
    if (data.containsKey('prix_achat')) {
      context.handle(
        _prixAchatMeta,
        prixAchat.isAcceptableOrUnknown(data['prix_achat']!, _prixAchatMeta),
      );
    } else if (isInserting) {
      context.missing(_prixAchatMeta);
    }
    if (data.containsKey('lieu_achat')) {
      context.handle(
        _lieuAchatMeta,
        lieuAchat.isAcceptableOrUnknown(data['lieu_achat']!, _lieuAchatMeta),
      );
    }
    if (data.containsKey('statut')) {
      context.handle(
        _statutMeta,
        statut.isAcceptableOrUnknown(data['statut']!, _statutMeta),
      );
    }
    if (data.containsKey('prix_vente_vise')) {
      context.handle(
        _prixVenteViseMeta,
        prixVenteVise.isAcceptableOrUnknown(
          data['prix_vente_vise']!,
          _prixVenteViseMeta,
        ),
      );
    }
    if (data.containsKey('frais_envoi_estime')) {
      context.handle(
        _fraisEnvoiEstimeMeta,
        fraisEnvoiEstime.isAcceptableOrUnknown(
          data['frais_envoi_estime']!,
          _fraisEnvoiEstimeMeta,
        ),
      );
    }
    if (data.containsKey('autres_frais')) {
      context.handle(
        _autresFraisMeta,
        autresFrais.isAcceptableOrUnknown(
          data['autres_frais']!,
          _autresFraisMeta,
        ),
      );
    }
    if (data.containsKey('plateforme')) {
      context.handle(
        _plateformeMeta,
        plateforme.isAcceptableOrUnknown(data['plateforme']!, _plateformeMeta),
      );
    }
    if (data.containsKey('photo_path')) {
      context.handle(
        _photoPathMeta,
        photoPath.isAcceptableOrUnknown(data['photo_path']!, _photoPathMeta),
      );
    }
    if (data.containsKey('cree_le')) {
      context.handle(
        _creeLeMeta,
        creeLe.isAcceptableOrUnknown(data['cree_le']!, _creeLeMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Article map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Article(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      nom: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nom'],
      )!,
      categorie: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}categorie'],
      )!,
      dateAchat: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date_achat'],
      )!,
      prixAchat: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}prix_achat'],
      )!,
      lieuAchat: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lieu_achat'],
      )!,
      statut: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}statut'],
      )!,
      prixVenteVise: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}prix_vente_vise'],
      ),
      fraisEnvoiEstime: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}frais_envoi_estime'],
      )!,
      autresFrais: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}autres_frais'],
      )!,
      plateforme: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}plateforme'],
      )!,
      photoPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}photo_path'],
      ),
      creeLe: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}cree_le'],
      )!,
    );
  }

  @override
  $ArticlesTable createAlias(String alias) {
    return $ArticlesTable(attachedDatabase, alias);
  }
}

class Article extends DataClass implements Insertable<Article> {
  final int id;
  final String nom;
  final String categorie;
  final DateTime dateAchat;
  final double prixAchat;
  final String lieuAchat;
  final String statut;
  final double? prixVenteVise;
  final double fraisEnvoiEstime;
  final double autresFrais;
  final String plateforme;
  final String? photoPath;
  final DateTime creeLe;
  const Article({
    required this.id,
    required this.nom,
    required this.categorie,
    required this.dateAchat,
    required this.prixAchat,
    required this.lieuAchat,
    required this.statut,
    this.prixVenteVise,
    required this.fraisEnvoiEstime,
    required this.autresFrais,
    required this.plateforme,
    this.photoPath,
    required this.creeLe,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['nom'] = Variable<String>(nom);
    map['categorie'] = Variable<String>(categorie);
    map['date_achat'] = Variable<DateTime>(dateAchat);
    map['prix_achat'] = Variable<double>(prixAchat);
    map['lieu_achat'] = Variable<String>(lieuAchat);
    map['statut'] = Variable<String>(statut);
    if (!nullToAbsent || prixVenteVise != null) {
      map['prix_vente_vise'] = Variable<double>(prixVenteVise);
    }
    map['frais_envoi_estime'] = Variable<double>(fraisEnvoiEstime);
    map['autres_frais'] = Variable<double>(autresFrais);
    map['plateforme'] = Variable<String>(plateforme);
    if (!nullToAbsent || photoPath != null) {
      map['photo_path'] = Variable<String>(photoPath);
    }
    map['cree_le'] = Variable<DateTime>(creeLe);
    return map;
  }

  ArticlesCompanion toCompanion(bool nullToAbsent) {
    return ArticlesCompanion(
      id: Value(id),
      nom: Value(nom),
      categorie: Value(categorie),
      dateAchat: Value(dateAchat),
      prixAchat: Value(prixAchat),
      lieuAchat: Value(lieuAchat),
      statut: Value(statut),
      prixVenteVise: prixVenteVise == null && nullToAbsent
          ? const Value.absent()
          : Value(prixVenteVise),
      fraisEnvoiEstime: Value(fraisEnvoiEstime),
      autresFrais: Value(autresFrais),
      plateforme: Value(plateforme),
      photoPath: photoPath == null && nullToAbsent
          ? const Value.absent()
          : Value(photoPath),
      creeLe: Value(creeLe),
    );
  }

  factory Article.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Article(
      id: serializer.fromJson<int>(json['id']),
      nom: serializer.fromJson<String>(json['nom']),
      categorie: serializer.fromJson<String>(json['categorie']),
      dateAchat: serializer.fromJson<DateTime>(json['dateAchat']),
      prixAchat: serializer.fromJson<double>(json['prixAchat']),
      lieuAchat: serializer.fromJson<String>(json['lieuAchat']),
      statut: serializer.fromJson<String>(json['statut']),
      prixVenteVise: serializer.fromJson<double?>(json['prixVenteVise']),
      fraisEnvoiEstime: serializer.fromJson<double>(json['fraisEnvoiEstime']),
      autresFrais: serializer.fromJson<double>(json['autresFrais']),
      plateforme: serializer.fromJson<String>(json['plateforme']),
      photoPath: serializer.fromJson<String?>(json['photoPath']),
      creeLe: serializer.fromJson<DateTime>(json['creeLe']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'nom': serializer.toJson<String>(nom),
      'categorie': serializer.toJson<String>(categorie),
      'dateAchat': serializer.toJson<DateTime>(dateAchat),
      'prixAchat': serializer.toJson<double>(prixAchat),
      'lieuAchat': serializer.toJson<String>(lieuAchat),
      'statut': serializer.toJson<String>(statut),
      'prixVenteVise': serializer.toJson<double?>(prixVenteVise),
      'fraisEnvoiEstime': serializer.toJson<double>(fraisEnvoiEstime),
      'autresFrais': serializer.toJson<double>(autresFrais),
      'plateforme': serializer.toJson<String>(plateforme),
      'photoPath': serializer.toJson<String?>(photoPath),
      'creeLe': serializer.toJson<DateTime>(creeLe),
    };
  }

  Article copyWith({
    int? id,
    String? nom,
    String? categorie,
    DateTime? dateAchat,
    double? prixAchat,
    String? lieuAchat,
    String? statut,
    Value<double?> prixVenteVise = const Value.absent(),
    double? fraisEnvoiEstime,
    double? autresFrais,
    String? plateforme,
    Value<String?> photoPath = const Value.absent(),
    DateTime? creeLe,
  }) => Article(
    id: id ?? this.id,
    nom: nom ?? this.nom,
    categorie: categorie ?? this.categorie,
    dateAchat: dateAchat ?? this.dateAchat,
    prixAchat: prixAchat ?? this.prixAchat,
    lieuAchat: lieuAchat ?? this.lieuAchat,
    statut: statut ?? this.statut,
    prixVenteVise: prixVenteVise.present
        ? prixVenteVise.value
        : this.prixVenteVise,
    fraisEnvoiEstime: fraisEnvoiEstime ?? this.fraisEnvoiEstime,
    autresFrais: autresFrais ?? this.autresFrais,
    plateforme: plateforme ?? this.plateforme,
    photoPath: photoPath.present ? photoPath.value : this.photoPath,
    creeLe: creeLe ?? this.creeLe,
  );
  Article copyWithCompanion(ArticlesCompanion data) {
    return Article(
      id: data.id.present ? data.id.value : this.id,
      nom: data.nom.present ? data.nom.value : this.nom,
      categorie: data.categorie.present ? data.categorie.value : this.categorie,
      dateAchat: data.dateAchat.present ? data.dateAchat.value : this.dateAchat,
      prixAchat: data.prixAchat.present ? data.prixAchat.value : this.prixAchat,
      lieuAchat: data.lieuAchat.present ? data.lieuAchat.value : this.lieuAchat,
      statut: data.statut.present ? data.statut.value : this.statut,
      prixVenteVise: data.prixVenteVise.present
          ? data.prixVenteVise.value
          : this.prixVenteVise,
      fraisEnvoiEstime: data.fraisEnvoiEstime.present
          ? data.fraisEnvoiEstime.value
          : this.fraisEnvoiEstime,
      autresFrais: data.autresFrais.present
          ? data.autresFrais.value
          : this.autresFrais,
      plateforme: data.plateforme.present
          ? data.plateforme.value
          : this.plateforme,
      photoPath: data.photoPath.present ? data.photoPath.value : this.photoPath,
      creeLe: data.creeLe.present ? data.creeLe.value : this.creeLe,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Article(')
          ..write('id: $id, ')
          ..write('nom: $nom, ')
          ..write('categorie: $categorie, ')
          ..write('dateAchat: $dateAchat, ')
          ..write('prixAchat: $prixAchat, ')
          ..write('lieuAchat: $lieuAchat, ')
          ..write('statut: $statut, ')
          ..write('prixVenteVise: $prixVenteVise, ')
          ..write('fraisEnvoiEstime: $fraisEnvoiEstime, ')
          ..write('autresFrais: $autresFrais, ')
          ..write('plateforme: $plateforme, ')
          ..write('photoPath: $photoPath, ')
          ..write('creeLe: $creeLe')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    nom,
    categorie,
    dateAchat,
    prixAchat,
    lieuAchat,
    statut,
    prixVenteVise,
    fraisEnvoiEstime,
    autresFrais,
    plateforme,
    photoPath,
    creeLe,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Article &&
          other.id == this.id &&
          other.nom == this.nom &&
          other.categorie == this.categorie &&
          other.dateAchat == this.dateAchat &&
          other.prixAchat == this.prixAchat &&
          other.lieuAchat == this.lieuAchat &&
          other.statut == this.statut &&
          other.prixVenteVise == this.prixVenteVise &&
          other.fraisEnvoiEstime == this.fraisEnvoiEstime &&
          other.autresFrais == this.autresFrais &&
          other.plateforme == this.plateforme &&
          other.photoPath == this.photoPath &&
          other.creeLe == this.creeLe);
}

class ArticlesCompanion extends UpdateCompanion<Article> {
  final Value<int> id;
  final Value<String> nom;
  final Value<String> categorie;
  final Value<DateTime> dateAchat;
  final Value<double> prixAchat;
  final Value<String> lieuAchat;
  final Value<String> statut;
  final Value<double?> prixVenteVise;
  final Value<double> fraisEnvoiEstime;
  final Value<double> autresFrais;
  final Value<String> plateforme;
  final Value<String?> photoPath;
  final Value<DateTime> creeLe;
  const ArticlesCompanion({
    this.id = const Value.absent(),
    this.nom = const Value.absent(),
    this.categorie = const Value.absent(),
    this.dateAchat = const Value.absent(),
    this.prixAchat = const Value.absent(),
    this.lieuAchat = const Value.absent(),
    this.statut = const Value.absent(),
    this.prixVenteVise = const Value.absent(),
    this.fraisEnvoiEstime = const Value.absent(),
    this.autresFrais = const Value.absent(),
    this.plateforme = const Value.absent(),
    this.photoPath = const Value.absent(),
    this.creeLe = const Value.absent(),
  });
  ArticlesCompanion.insert({
    this.id = const Value.absent(),
    required String nom,
    this.categorie = const Value.absent(),
    required DateTime dateAchat,
    required double prixAchat,
    this.lieuAchat = const Value.absent(),
    this.statut = const Value.absent(),
    this.prixVenteVise = const Value.absent(),
    this.fraisEnvoiEstime = const Value.absent(),
    this.autresFrais = const Value.absent(),
    this.plateforme = const Value.absent(),
    this.photoPath = const Value.absent(),
    this.creeLe = const Value.absent(),
  }) : nom = Value(nom),
       dateAchat = Value(dateAchat),
       prixAchat = Value(prixAchat);
  static Insertable<Article> custom({
    Expression<int>? id,
    Expression<String>? nom,
    Expression<String>? categorie,
    Expression<DateTime>? dateAchat,
    Expression<double>? prixAchat,
    Expression<String>? lieuAchat,
    Expression<String>? statut,
    Expression<double>? prixVenteVise,
    Expression<double>? fraisEnvoiEstime,
    Expression<double>? autresFrais,
    Expression<String>? plateforme,
    Expression<String>? photoPath,
    Expression<DateTime>? creeLe,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nom != null) 'nom': nom,
      if (categorie != null) 'categorie': categorie,
      if (dateAchat != null) 'date_achat': dateAchat,
      if (prixAchat != null) 'prix_achat': prixAchat,
      if (lieuAchat != null) 'lieu_achat': lieuAchat,
      if (statut != null) 'statut': statut,
      if (prixVenteVise != null) 'prix_vente_vise': prixVenteVise,
      if (fraisEnvoiEstime != null) 'frais_envoi_estime': fraisEnvoiEstime,
      if (autresFrais != null) 'autres_frais': autresFrais,
      if (plateforme != null) 'plateforme': plateforme,
      if (photoPath != null) 'photo_path': photoPath,
      if (creeLe != null) 'cree_le': creeLe,
    });
  }

  ArticlesCompanion copyWith({
    Value<int>? id,
    Value<String>? nom,
    Value<String>? categorie,
    Value<DateTime>? dateAchat,
    Value<double>? prixAchat,
    Value<String>? lieuAchat,
    Value<String>? statut,
    Value<double?>? prixVenteVise,
    Value<double>? fraisEnvoiEstime,
    Value<double>? autresFrais,
    Value<String>? plateforme,
    Value<String?>? photoPath,
    Value<DateTime>? creeLe,
  }) {
    return ArticlesCompanion(
      id: id ?? this.id,
      nom: nom ?? this.nom,
      categorie: categorie ?? this.categorie,
      dateAchat: dateAchat ?? this.dateAchat,
      prixAchat: prixAchat ?? this.prixAchat,
      lieuAchat: lieuAchat ?? this.lieuAchat,
      statut: statut ?? this.statut,
      prixVenteVise: prixVenteVise ?? this.prixVenteVise,
      fraisEnvoiEstime: fraisEnvoiEstime ?? this.fraisEnvoiEstime,
      autresFrais: autresFrais ?? this.autresFrais,
      plateforme: plateforme ?? this.plateforme,
      photoPath: photoPath ?? this.photoPath,
      creeLe: creeLe ?? this.creeLe,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (nom.present) {
      map['nom'] = Variable<String>(nom.value);
    }
    if (categorie.present) {
      map['categorie'] = Variable<String>(categorie.value);
    }
    if (dateAchat.present) {
      map['date_achat'] = Variable<DateTime>(dateAchat.value);
    }
    if (prixAchat.present) {
      map['prix_achat'] = Variable<double>(prixAchat.value);
    }
    if (lieuAchat.present) {
      map['lieu_achat'] = Variable<String>(lieuAchat.value);
    }
    if (statut.present) {
      map['statut'] = Variable<String>(statut.value);
    }
    if (prixVenteVise.present) {
      map['prix_vente_vise'] = Variable<double>(prixVenteVise.value);
    }
    if (fraisEnvoiEstime.present) {
      map['frais_envoi_estime'] = Variable<double>(fraisEnvoiEstime.value);
    }
    if (autresFrais.present) {
      map['autres_frais'] = Variable<double>(autresFrais.value);
    }
    if (plateforme.present) {
      map['plateforme'] = Variable<String>(plateforme.value);
    }
    if (photoPath.present) {
      map['photo_path'] = Variable<String>(photoPath.value);
    }
    if (creeLe.present) {
      map['cree_le'] = Variable<DateTime>(creeLe.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ArticlesCompanion(')
          ..write('id: $id, ')
          ..write('nom: $nom, ')
          ..write('categorie: $categorie, ')
          ..write('dateAchat: $dateAchat, ')
          ..write('prixAchat: $prixAchat, ')
          ..write('lieuAchat: $lieuAchat, ')
          ..write('statut: $statut, ')
          ..write('prixVenteVise: $prixVenteVise, ')
          ..write('fraisEnvoiEstime: $fraisEnvoiEstime, ')
          ..write('autresFrais: $autresFrais, ')
          ..write('plateforme: $plateforme, ')
          ..write('photoPath: $photoPath, ')
          ..write('creeLe: $creeLe')
          ..write(')'))
        .toString();
  }
}

class $VentesTable extends Ventes with TableInfo<$VentesTable, Vente> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $VentesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _articleIdMeta = const VerificationMeta(
    'articleId',
  );
  @override
  late final GeneratedColumn<int> articleId = GeneratedColumn<int>(
    'article_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'UNIQUE REFERENCES articles (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _prixReelMeta = const VerificationMeta(
    'prixReel',
  );
  @override
  late final GeneratedColumn<double> prixReel = GeneratedColumn<double>(
    'prix_reel',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateVenteMeta = const VerificationMeta(
    'dateVente',
  );
  @override
  late final GeneratedColumn<DateTime> dateVente = GeneratedColumn<DateTime>(
    'date_vente',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fraisReelsMeta = const VerificationMeta(
    'fraisReels',
  );
  @override
  late final GeneratedColumn<double> fraisReels = GeneratedColumn<double>(
    'frais_reels',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _plateformeMeta = const VerificationMeta(
    'plateforme',
  );
  @override
  late final GeneratedColumn<String> plateforme = GeneratedColumn<String>(
    'plateforme',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    articleId,
    prixReel,
    dateVente,
    fraisReels,
    plateforme,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ventes';
  @override
  VerificationContext validateIntegrity(
    Insertable<Vente> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('article_id')) {
      context.handle(
        _articleIdMeta,
        articleId.isAcceptableOrUnknown(data['article_id']!, _articleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_articleIdMeta);
    }
    if (data.containsKey('prix_reel')) {
      context.handle(
        _prixReelMeta,
        prixReel.isAcceptableOrUnknown(data['prix_reel']!, _prixReelMeta),
      );
    } else if (isInserting) {
      context.missing(_prixReelMeta);
    }
    if (data.containsKey('date_vente')) {
      context.handle(
        _dateVenteMeta,
        dateVente.isAcceptableOrUnknown(data['date_vente']!, _dateVenteMeta),
      );
    } else if (isInserting) {
      context.missing(_dateVenteMeta);
    }
    if (data.containsKey('frais_reels')) {
      context.handle(
        _fraisReelsMeta,
        fraisReels.isAcceptableOrUnknown(data['frais_reels']!, _fraisReelsMeta),
      );
    }
    if (data.containsKey('plateforme')) {
      context.handle(
        _plateformeMeta,
        plateforme.isAcceptableOrUnknown(data['plateforme']!, _plateformeMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Vente map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Vente(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      articleId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}article_id'],
      )!,
      prixReel: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}prix_reel'],
      )!,
      dateVente: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date_vente'],
      )!,
      fraisReels: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}frais_reels'],
      )!,
      plateforme: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}plateforme'],
      )!,
    );
  }

  @override
  $VentesTable createAlias(String alias) {
    return $VentesTable(attachedDatabase, alias);
  }
}

class Vente extends DataClass implements Insertable<Vente> {
  final int id;
  final int articleId;
  final double prixReel;
  final DateTime dateVente;
  final double fraisReels;
  final String plateforme;
  const Vente({
    required this.id,
    required this.articleId,
    required this.prixReel,
    required this.dateVente,
    required this.fraisReels,
    required this.plateforme,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['article_id'] = Variable<int>(articleId);
    map['prix_reel'] = Variable<double>(prixReel);
    map['date_vente'] = Variable<DateTime>(dateVente);
    map['frais_reels'] = Variable<double>(fraisReels);
    map['plateforme'] = Variable<String>(plateforme);
    return map;
  }

  VentesCompanion toCompanion(bool nullToAbsent) {
    return VentesCompanion(
      id: Value(id),
      articleId: Value(articleId),
      prixReel: Value(prixReel),
      dateVente: Value(dateVente),
      fraisReels: Value(fraisReels),
      plateforme: Value(plateforme),
    );
  }

  factory Vente.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Vente(
      id: serializer.fromJson<int>(json['id']),
      articleId: serializer.fromJson<int>(json['articleId']),
      prixReel: serializer.fromJson<double>(json['prixReel']),
      dateVente: serializer.fromJson<DateTime>(json['dateVente']),
      fraisReels: serializer.fromJson<double>(json['fraisReels']),
      plateforme: serializer.fromJson<String>(json['plateforme']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'articleId': serializer.toJson<int>(articleId),
      'prixReel': serializer.toJson<double>(prixReel),
      'dateVente': serializer.toJson<DateTime>(dateVente),
      'fraisReels': serializer.toJson<double>(fraisReels),
      'plateforme': serializer.toJson<String>(plateforme),
    };
  }

  Vente copyWith({
    int? id,
    int? articleId,
    double? prixReel,
    DateTime? dateVente,
    double? fraisReels,
    String? plateforme,
  }) => Vente(
    id: id ?? this.id,
    articleId: articleId ?? this.articleId,
    prixReel: prixReel ?? this.prixReel,
    dateVente: dateVente ?? this.dateVente,
    fraisReels: fraisReels ?? this.fraisReels,
    plateforme: plateforme ?? this.plateforme,
  );
  Vente copyWithCompanion(VentesCompanion data) {
    return Vente(
      id: data.id.present ? data.id.value : this.id,
      articleId: data.articleId.present ? data.articleId.value : this.articleId,
      prixReel: data.prixReel.present ? data.prixReel.value : this.prixReel,
      dateVente: data.dateVente.present ? data.dateVente.value : this.dateVente,
      fraisReels: data.fraisReels.present
          ? data.fraisReels.value
          : this.fraisReels,
      plateforme: data.plateforme.present
          ? data.plateforme.value
          : this.plateforme,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Vente(')
          ..write('id: $id, ')
          ..write('articleId: $articleId, ')
          ..write('prixReel: $prixReel, ')
          ..write('dateVente: $dateVente, ')
          ..write('fraisReels: $fraisReels, ')
          ..write('plateforme: $plateforme')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, articleId, prixReel, dateVente, fraisReels, plateforme);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Vente &&
          other.id == this.id &&
          other.articleId == this.articleId &&
          other.prixReel == this.prixReel &&
          other.dateVente == this.dateVente &&
          other.fraisReels == this.fraisReels &&
          other.plateforme == this.plateforme);
}

class VentesCompanion extends UpdateCompanion<Vente> {
  final Value<int> id;
  final Value<int> articleId;
  final Value<double> prixReel;
  final Value<DateTime> dateVente;
  final Value<double> fraisReels;
  final Value<String> plateforme;
  const VentesCompanion({
    this.id = const Value.absent(),
    this.articleId = const Value.absent(),
    this.prixReel = const Value.absent(),
    this.dateVente = const Value.absent(),
    this.fraisReels = const Value.absent(),
    this.plateforme = const Value.absent(),
  });
  VentesCompanion.insert({
    this.id = const Value.absent(),
    required int articleId,
    required double prixReel,
    required DateTime dateVente,
    this.fraisReels = const Value.absent(),
    this.plateforme = const Value.absent(),
  }) : articleId = Value(articleId),
       prixReel = Value(prixReel),
       dateVente = Value(dateVente);
  static Insertable<Vente> custom({
    Expression<int>? id,
    Expression<int>? articleId,
    Expression<double>? prixReel,
    Expression<DateTime>? dateVente,
    Expression<double>? fraisReels,
    Expression<String>? plateforme,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (articleId != null) 'article_id': articleId,
      if (prixReel != null) 'prix_reel': prixReel,
      if (dateVente != null) 'date_vente': dateVente,
      if (fraisReels != null) 'frais_reels': fraisReels,
      if (plateforme != null) 'plateforme': plateforme,
    });
  }

  VentesCompanion copyWith({
    Value<int>? id,
    Value<int>? articleId,
    Value<double>? prixReel,
    Value<DateTime>? dateVente,
    Value<double>? fraisReels,
    Value<String>? plateforme,
  }) {
    return VentesCompanion(
      id: id ?? this.id,
      articleId: articleId ?? this.articleId,
      prixReel: prixReel ?? this.prixReel,
      dateVente: dateVente ?? this.dateVente,
      fraisReels: fraisReels ?? this.fraisReels,
      plateforme: plateforme ?? this.plateforme,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (articleId.present) {
      map['article_id'] = Variable<int>(articleId.value);
    }
    if (prixReel.present) {
      map['prix_reel'] = Variable<double>(prixReel.value);
    }
    if (dateVente.present) {
      map['date_vente'] = Variable<DateTime>(dateVente.value);
    }
    if (fraisReels.present) {
      map['frais_reels'] = Variable<double>(fraisReels.value);
    }
    if (plateforme.present) {
      map['plateforme'] = Variable<String>(plateforme.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('VentesCompanion(')
          ..write('id: $id, ')
          ..write('articleId: $articleId, ')
          ..write('prixReel: $prixReel, ')
          ..write('dateVente: $dateVente, ')
          ..write('fraisReels: $fraisReels, ')
          ..write('plateforme: $plateforme')
          ..write(')'))
        .toString();
  }
}

class $ProfilsFraisTableTable extends ProfilsFraisTable
    with TableInfo<$ProfilsFraisTableTable, ProfilsFraisTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProfilsFraisTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _plateformeMeta = const VerificationMeta(
    'plateforme',
  );
  @override
  late final GeneratedColumn<String> plateforme = GeneratedColumn<String>(
    'plateforme',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pourcentageMeta = const VerificationMeta(
    'pourcentage',
  );
  @override
  late final GeneratedColumn<double> pourcentage = GeneratedColumn<double>(
    'pourcentage',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fixeMeta = const VerificationMeta('fixe');
  @override
  late final GeneratedColumn<double> fixe = GeneratedColumn<double>(
    'fixe',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [plateforme, pourcentage, fixe];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'profils_frais_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProfilsFraisTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('plateforme')) {
      context.handle(
        _plateformeMeta,
        plateforme.isAcceptableOrUnknown(data['plateforme']!, _plateformeMeta),
      );
    } else if (isInserting) {
      context.missing(_plateformeMeta);
    }
    if (data.containsKey('pourcentage')) {
      context.handle(
        _pourcentageMeta,
        pourcentage.isAcceptableOrUnknown(
          data['pourcentage']!,
          _pourcentageMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_pourcentageMeta);
    }
    if (data.containsKey('fixe')) {
      context.handle(
        _fixeMeta,
        fixe.isAcceptableOrUnknown(data['fixe']!, _fixeMeta),
      );
    } else if (isInserting) {
      context.missing(_fixeMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {plateforme};
  @override
  ProfilsFraisTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProfilsFraisTableData(
      plateforme: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}plateforme'],
      )!,
      pourcentage: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}pourcentage'],
      )!,
      fixe: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}fixe'],
      )!,
    );
  }

  @override
  $ProfilsFraisTableTable createAlias(String alias) {
    return $ProfilsFraisTableTable(attachedDatabase, alias);
  }
}

class ProfilsFraisTableData extends DataClass
    implements Insertable<ProfilsFraisTableData> {
  final String plateforme;
  final double pourcentage;
  final double fixe;
  const ProfilsFraisTableData({
    required this.plateforme,
    required this.pourcentage,
    required this.fixe,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['plateforme'] = Variable<String>(plateforme);
    map['pourcentage'] = Variable<double>(pourcentage);
    map['fixe'] = Variable<double>(fixe);
    return map;
  }

  ProfilsFraisTableCompanion toCompanion(bool nullToAbsent) {
    return ProfilsFraisTableCompanion(
      plateforme: Value(plateforme),
      pourcentage: Value(pourcentage),
      fixe: Value(fixe),
    );
  }

  factory ProfilsFraisTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProfilsFraisTableData(
      plateforme: serializer.fromJson<String>(json['plateforme']),
      pourcentage: serializer.fromJson<double>(json['pourcentage']),
      fixe: serializer.fromJson<double>(json['fixe']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'plateforme': serializer.toJson<String>(plateforme),
      'pourcentage': serializer.toJson<double>(pourcentage),
      'fixe': serializer.toJson<double>(fixe),
    };
  }

  ProfilsFraisTableData copyWith({
    String? plateforme,
    double? pourcentage,
    double? fixe,
  }) => ProfilsFraisTableData(
    plateforme: plateforme ?? this.plateforme,
    pourcentage: pourcentage ?? this.pourcentage,
    fixe: fixe ?? this.fixe,
  );
  ProfilsFraisTableData copyWithCompanion(ProfilsFraisTableCompanion data) {
    return ProfilsFraisTableData(
      plateforme: data.plateforme.present
          ? data.plateforme.value
          : this.plateforme,
      pourcentage: data.pourcentage.present
          ? data.pourcentage.value
          : this.pourcentage,
      fixe: data.fixe.present ? data.fixe.value : this.fixe,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProfilsFraisTableData(')
          ..write('plateforme: $plateforme, ')
          ..write('pourcentage: $pourcentage, ')
          ..write('fixe: $fixe')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(plateforme, pourcentage, fixe);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProfilsFraisTableData &&
          other.plateforme == this.plateforme &&
          other.pourcentage == this.pourcentage &&
          other.fixe == this.fixe);
}

class ProfilsFraisTableCompanion
    extends UpdateCompanion<ProfilsFraisTableData> {
  final Value<String> plateforme;
  final Value<double> pourcentage;
  final Value<double> fixe;
  final Value<int> rowid;
  const ProfilsFraisTableCompanion({
    this.plateforme = const Value.absent(),
    this.pourcentage = const Value.absent(),
    this.fixe = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProfilsFraisTableCompanion.insert({
    required String plateforme,
    required double pourcentage,
    required double fixe,
    this.rowid = const Value.absent(),
  }) : plateforme = Value(plateforme),
       pourcentage = Value(pourcentage),
       fixe = Value(fixe);
  static Insertable<ProfilsFraisTableData> custom({
    Expression<String>? plateforme,
    Expression<double>? pourcentage,
    Expression<double>? fixe,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (plateforme != null) 'plateforme': plateforme,
      if (pourcentage != null) 'pourcentage': pourcentage,
      if (fixe != null) 'fixe': fixe,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProfilsFraisTableCompanion copyWith({
    Value<String>? plateforme,
    Value<double>? pourcentage,
    Value<double>? fixe,
    Value<int>? rowid,
  }) {
    return ProfilsFraisTableCompanion(
      plateforme: plateforme ?? this.plateforme,
      pourcentage: pourcentage ?? this.pourcentage,
      fixe: fixe ?? this.fixe,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (plateforme.present) {
      map['plateforme'] = Variable<String>(plateforme.value);
    }
    if (pourcentage.present) {
      map['pourcentage'] = Variable<double>(pourcentage.value);
    }
    if (fixe.present) {
      map['fixe'] = Variable<double>(fixe.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProfilsFraisTableCompanion(')
          ..write('plateforme: $plateforme, ')
          ..write('pourcentage: $pourcentage, ')
          ..write('fixe: $fixe, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DepensesTable extends Depenses with TableInfo<$DepensesTable, Depense> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DepensesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _libelleMeta = const VerificationMeta(
    'libelle',
  );
  @override
  late final GeneratedColumn<String> libelle = GeneratedColumn<String>(
    'libelle',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _montantMeta = const VerificationMeta(
    'montant',
  );
  @override
  late final GeneratedColumn<double> montant = GeneratedColumn<double>(
    'montant',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categorieMeta = const VerificationMeta(
    'categorie',
  );
  @override
  late final GeneratedColumn<String> categorie = GeneratedColumn<String>(
    'categorie',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('autre'),
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _creeLeMeta = const VerificationMeta('creeLe');
  @override
  late final GeneratedColumn<DateTime> creeLe = GeneratedColumn<DateTime>(
    'cree_le',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    libelle,
    montant,
    date,
    categorie,
    note,
    creeLe,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'depenses';
  @override
  VerificationContext validateIntegrity(
    Insertable<Depense> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('libelle')) {
      context.handle(
        _libelleMeta,
        libelle.isAcceptableOrUnknown(data['libelle']!, _libelleMeta),
      );
    } else if (isInserting) {
      context.missing(_libelleMeta);
    }
    if (data.containsKey('montant')) {
      context.handle(
        _montantMeta,
        montant.isAcceptableOrUnknown(data['montant']!, _montantMeta),
      );
    } else if (isInserting) {
      context.missing(_montantMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('categorie')) {
      context.handle(
        _categorieMeta,
        categorie.isAcceptableOrUnknown(data['categorie']!, _categorieMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('cree_le')) {
      context.handle(
        _creeLeMeta,
        creeLe.isAcceptableOrUnknown(data['cree_le']!, _creeLeMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Depense map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Depense(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      libelle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}libelle'],
      )!,
      montant: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}montant'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      categorie: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}categorie'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      )!,
      creeLe: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}cree_le'],
      )!,
    );
  }

  @override
  $DepensesTable createAlias(String alias) {
    return $DepensesTable(attachedDatabase, alias);
  }
}

class Depense extends DataClass implements Insertable<Depense> {
  final int id;
  final String libelle;
  final double montant;
  final DateTime date;
  final String categorie;
  final String note;
  final DateTime creeLe;
  const Depense({
    required this.id,
    required this.libelle,
    required this.montant,
    required this.date,
    required this.categorie,
    required this.note,
    required this.creeLe,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['libelle'] = Variable<String>(libelle);
    map['montant'] = Variable<double>(montant);
    map['date'] = Variable<DateTime>(date);
    map['categorie'] = Variable<String>(categorie);
    map['note'] = Variable<String>(note);
    map['cree_le'] = Variable<DateTime>(creeLe);
    return map;
  }

  DepensesCompanion toCompanion(bool nullToAbsent) {
    return DepensesCompanion(
      id: Value(id),
      libelle: Value(libelle),
      montant: Value(montant),
      date: Value(date),
      categorie: Value(categorie),
      note: Value(note),
      creeLe: Value(creeLe),
    );
  }

  factory Depense.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Depense(
      id: serializer.fromJson<int>(json['id']),
      libelle: serializer.fromJson<String>(json['libelle']),
      montant: serializer.fromJson<double>(json['montant']),
      date: serializer.fromJson<DateTime>(json['date']),
      categorie: serializer.fromJson<String>(json['categorie']),
      note: serializer.fromJson<String>(json['note']),
      creeLe: serializer.fromJson<DateTime>(json['creeLe']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'libelle': serializer.toJson<String>(libelle),
      'montant': serializer.toJson<double>(montant),
      'date': serializer.toJson<DateTime>(date),
      'categorie': serializer.toJson<String>(categorie),
      'note': serializer.toJson<String>(note),
      'creeLe': serializer.toJson<DateTime>(creeLe),
    };
  }

  Depense copyWith({
    int? id,
    String? libelle,
    double? montant,
    DateTime? date,
    String? categorie,
    String? note,
    DateTime? creeLe,
  }) => Depense(
    id: id ?? this.id,
    libelle: libelle ?? this.libelle,
    montant: montant ?? this.montant,
    date: date ?? this.date,
    categorie: categorie ?? this.categorie,
    note: note ?? this.note,
    creeLe: creeLe ?? this.creeLe,
  );
  Depense copyWithCompanion(DepensesCompanion data) {
    return Depense(
      id: data.id.present ? data.id.value : this.id,
      libelle: data.libelle.present ? data.libelle.value : this.libelle,
      montant: data.montant.present ? data.montant.value : this.montant,
      date: data.date.present ? data.date.value : this.date,
      categorie: data.categorie.present ? data.categorie.value : this.categorie,
      note: data.note.present ? data.note.value : this.note,
      creeLe: data.creeLe.present ? data.creeLe.value : this.creeLe,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Depense(')
          ..write('id: $id, ')
          ..write('libelle: $libelle, ')
          ..write('montant: $montant, ')
          ..write('date: $date, ')
          ..write('categorie: $categorie, ')
          ..write('note: $note, ')
          ..write('creeLe: $creeLe')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, libelle, montant, date, categorie, note, creeLe);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Depense &&
          other.id == this.id &&
          other.libelle == this.libelle &&
          other.montant == this.montant &&
          other.date == this.date &&
          other.categorie == this.categorie &&
          other.note == this.note &&
          other.creeLe == this.creeLe);
}

class DepensesCompanion extends UpdateCompanion<Depense> {
  final Value<int> id;
  final Value<String> libelle;
  final Value<double> montant;
  final Value<DateTime> date;
  final Value<String> categorie;
  final Value<String> note;
  final Value<DateTime> creeLe;
  const DepensesCompanion({
    this.id = const Value.absent(),
    this.libelle = const Value.absent(),
    this.montant = const Value.absent(),
    this.date = const Value.absent(),
    this.categorie = const Value.absent(),
    this.note = const Value.absent(),
    this.creeLe = const Value.absent(),
  });
  DepensesCompanion.insert({
    this.id = const Value.absent(),
    required String libelle,
    required double montant,
    required DateTime date,
    this.categorie = const Value.absent(),
    this.note = const Value.absent(),
    this.creeLe = const Value.absent(),
  }) : libelle = Value(libelle),
       montant = Value(montant),
       date = Value(date);
  static Insertable<Depense> custom({
    Expression<int>? id,
    Expression<String>? libelle,
    Expression<double>? montant,
    Expression<DateTime>? date,
    Expression<String>? categorie,
    Expression<String>? note,
    Expression<DateTime>? creeLe,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (libelle != null) 'libelle': libelle,
      if (montant != null) 'montant': montant,
      if (date != null) 'date': date,
      if (categorie != null) 'categorie': categorie,
      if (note != null) 'note': note,
      if (creeLe != null) 'cree_le': creeLe,
    });
  }

  DepensesCompanion copyWith({
    Value<int>? id,
    Value<String>? libelle,
    Value<double>? montant,
    Value<DateTime>? date,
    Value<String>? categorie,
    Value<String>? note,
    Value<DateTime>? creeLe,
  }) {
    return DepensesCompanion(
      id: id ?? this.id,
      libelle: libelle ?? this.libelle,
      montant: montant ?? this.montant,
      date: date ?? this.date,
      categorie: categorie ?? this.categorie,
      note: note ?? this.note,
      creeLe: creeLe ?? this.creeLe,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (libelle.present) {
      map['libelle'] = Variable<String>(libelle.value);
    }
    if (montant.present) {
      map['montant'] = Variable<double>(montant.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (categorie.present) {
      map['categorie'] = Variable<String>(categorie.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (creeLe.present) {
      map['cree_le'] = Variable<DateTime>(creeLe.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DepensesCompanion(')
          ..write('id: $id, ')
          ..write('libelle: $libelle, ')
          ..write('montant: $montant, ')
          ..write('date: $date, ')
          ..write('categorie: $categorie, ')
          ..write('note: $note, ')
          ..write('creeLe: $creeLe')
          ..write(')'))
        .toString();
  }
}

abstract class _$BaseDeDonnees extends GeneratedDatabase {
  _$BaseDeDonnees(QueryExecutor e) : super(e);
  $BaseDeDonneesManager get managers => $BaseDeDonneesManager(this);
  late final $ArticlesTable articles = $ArticlesTable(this);
  late final $VentesTable ventes = $VentesTable(this);
  late final $ProfilsFraisTableTable profilsFraisTable =
      $ProfilsFraisTableTable(this);
  late final $DepensesTable depenses = $DepensesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    articles,
    ventes,
    profilsFraisTable,
    depenses,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'articles',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('ventes', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$ArticlesTableCreateCompanionBuilder = ArticlesCompanion Function({
  Value<int> id,
  required String nom,
  Value<String> categorie,
  required DateTime dateAchat,
  required double prixAchat,
  Value<String> lieuAchat,
  Value<String> statut,
  Value<double?> prixVenteVise,
  Value<double> fraisEnvoiEstime,
  Value<double> autresFrais,
  Value<String> plateforme,
  Value<String?> photoPath,
  Value<DateTime> creeLe,
});
typedef $$ArticlesTableUpdateCompanionBuilder = ArticlesCompanion Function({
  Value<int> id,
  Value<String> nom,
  Value<String> categorie,
  Value<DateTime> dateAchat,
  Value<double> prixAchat,
  Value<String> lieuAchat,
  Value<String> statut,
  Value<double?> prixVenteVise,
  Value<double> fraisEnvoiEstime,
  Value<double> autresFrais,
  Value<String> plateforme,
  Value<String?> photoPath,
  Value<DateTime> creeLe,
});

final class $$ArticlesTableReferences
    extends BaseReferences<_$BaseDeDonnees, $ArticlesTable, Article> {
  $$ArticlesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$VentesTable, List<Vente>> _ventesRefsTable(
    _$BaseDeDonnees db,
  ) => MultiTypedResultKey.fromTable(
    db.ventes,
    aliasName: 'articles__id__ventes__article_id',
  );

  $$VentesTableProcessedTableManager get ventesRefs {
    final manager = $$VentesTableTableManager(
      $_db,
      $_db.ventes,
    ).filter((f) => f.articleId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_ventesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ArticlesTableFilterComposer
    extends Composer<_$BaseDeDonnees, $ArticlesTable> {
  $$ArticlesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nom => $composableBuilder(
    column: $table.nom,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categorie => $composableBuilder(
    column: $table.categorie,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get dateAchat => $composableBuilder(
    column: $table.dateAchat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get prixAchat => $composableBuilder(
    column: $table.prixAchat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lieuAchat => $composableBuilder(
    column: $table.lieuAchat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get statut => $composableBuilder(
    column: $table.statut,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get prixVenteVise => $composableBuilder(
    column: $table.prixVenteVise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get fraisEnvoiEstime => $composableBuilder(
    column: $table.fraisEnvoiEstime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get autresFrais => $composableBuilder(
    column: $table.autresFrais,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get plateforme => $composableBuilder(
    column: $table.plateforme,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get photoPath => $composableBuilder(
    column: $table.photoPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get creeLe => $composableBuilder(
    column: $table.creeLe,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> ventesRefs(
    Expression<bool> Function($$VentesTableFilterComposer f) f,
  ) {
    final $$VentesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.ventes,
      getReferencedColumn: (t) => t.articleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VentesTableFilterComposer(
            $db: $db,
            $table: $db.ventes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ArticlesTableOrderingComposer
    extends Composer<_$BaseDeDonnees, $ArticlesTable> {
  $$ArticlesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nom => $composableBuilder(
    column: $table.nom,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categorie => $composableBuilder(
    column: $table.categorie,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get dateAchat => $composableBuilder(
    column: $table.dateAchat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get prixAchat => $composableBuilder(
    column: $table.prixAchat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lieuAchat => $composableBuilder(
    column: $table.lieuAchat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get statut => $composableBuilder(
    column: $table.statut,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get prixVenteVise => $composableBuilder(
    column: $table.prixVenteVise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get fraisEnvoiEstime => $composableBuilder(
    column: $table.fraisEnvoiEstime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get autresFrais => $composableBuilder(
    column: $table.autresFrais,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get plateforme => $composableBuilder(
    column: $table.plateforme,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get photoPath => $composableBuilder(
    column: $table.photoPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get creeLe => $composableBuilder(
    column: $table.creeLe,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ArticlesTableAnnotationComposer
    extends Composer<_$BaseDeDonnees, $ArticlesTable> {
  $$ArticlesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nom =>
      $composableBuilder(column: $table.nom, builder: (column) => column);

  GeneratedColumn<String> get categorie =>
      $composableBuilder(column: $table.categorie, builder: (column) => column);

  GeneratedColumn<DateTime> get dateAchat =>
      $composableBuilder(column: $table.dateAchat, builder: (column) => column);

  GeneratedColumn<double> get prixAchat =>
      $composableBuilder(column: $table.prixAchat, builder: (column) => column);

  GeneratedColumn<String> get lieuAchat =>
      $composableBuilder(column: $table.lieuAchat, builder: (column) => column);

  GeneratedColumn<String> get statut =>
      $composableBuilder(column: $table.statut, builder: (column) => column);

  GeneratedColumn<double> get prixVenteVise => $composableBuilder(
    column: $table.prixVenteVise,
    builder: (column) => column,
  );

  GeneratedColumn<double> get fraisEnvoiEstime => $composableBuilder(
    column: $table.fraisEnvoiEstime,
    builder: (column) => column,
  );

  GeneratedColumn<double> get autresFrais => $composableBuilder(
    column: $table.autresFrais,
    builder: (column) => column,
  );

  GeneratedColumn<String> get plateforme => $composableBuilder(
    column: $table.plateforme,
    builder: (column) => column,
  );

  GeneratedColumn<String> get photoPath =>
      $composableBuilder(column: $table.photoPath, builder: (column) => column);

  GeneratedColumn<DateTime> get creeLe =>
      $composableBuilder(column: $table.creeLe, builder: (column) => column);

  Expression<T> ventesRefs<T extends Object>(
    Expression<T> Function($$VentesTableAnnotationComposer a) f,
  ) {
    final $$VentesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.ventes,
      getReferencedColumn: (t) => t.articleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VentesTableAnnotationComposer(
            $db: $db,
            $table: $db.ventes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ArticlesTableTableManager
    extends
        RootTableManager<
          _$BaseDeDonnees,
          $ArticlesTable,
          Article,
          $$ArticlesTableFilterComposer,
          $$ArticlesTableOrderingComposer,
          $$ArticlesTableAnnotationComposer,
          $$ArticlesTableCreateCompanionBuilder,
          $$ArticlesTableUpdateCompanionBuilder,
          (Article, $$ArticlesTableReferences),
          Article,
          PrefetchHooks Function({bool ventesRefs})
        > {
  $$ArticlesTableTableManager(_$BaseDeDonnees db, $ArticlesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ArticlesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ArticlesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ArticlesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> nom = const Value.absent(),
                Value<String> categorie = const Value.absent(),
                Value<DateTime> dateAchat = const Value.absent(),
                Value<double> prixAchat = const Value.absent(),
                Value<String> lieuAchat = const Value.absent(),
                Value<String> statut = const Value.absent(),
                Value<double?> prixVenteVise = const Value.absent(),
                Value<double> fraisEnvoiEstime = const Value.absent(),
                Value<double> autresFrais = const Value.absent(),
                Value<String> plateforme = const Value.absent(),
                Value<String?> photoPath = const Value.absent(),
                Value<DateTime> creeLe = const Value.absent(),
              }) => ArticlesCompanion(
                id: id,
                nom: nom,
                categorie: categorie,
                dateAchat: dateAchat,
                prixAchat: prixAchat,
                lieuAchat: lieuAchat,
                statut: statut,
                prixVenteVise: prixVenteVise,
                fraisEnvoiEstime: fraisEnvoiEstime,
                autresFrais: autresFrais,
                plateforme: plateforme,
                photoPath: photoPath,
                creeLe: creeLe,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String nom,
                Value<String> categorie = const Value.absent(),
                required DateTime dateAchat,
                required double prixAchat,
                Value<String> lieuAchat = const Value.absent(),
                Value<String> statut = const Value.absent(),
                Value<double?> prixVenteVise = const Value.absent(),
                Value<double> fraisEnvoiEstime = const Value.absent(),
                Value<double> autresFrais = const Value.absent(),
                Value<String> plateforme = const Value.absent(),
                Value<String?> photoPath = const Value.absent(),
                Value<DateTime> creeLe = const Value.absent(),
              }) => ArticlesCompanion.insert(
                id: id,
                nom: nom,
                categorie: categorie,
                dateAchat: dateAchat,
                prixAchat: prixAchat,
                lieuAchat: lieuAchat,
                statut: statut,
                prixVenteVise: prixVenteVise,
                fraisEnvoiEstime: fraisEnvoiEstime,
                autresFrais: autresFrais,
                plateforme: plateforme,
                photoPath: photoPath,
                creeLe: creeLe,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ArticlesTable, Article>(table),
                  $$ArticlesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({ventesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (ventesRefs) db.ventes],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (ventesRefs)
                    await $_getPrefetchedDataByColumns<
                      Article,
                      $ArticlesTable,
                      Vente,
                      $VentesTable
                    >(
                      currentTable: table,
                      referencedTable: $$ArticlesTableReferences
                          ._ventesRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$ArticlesTableReferences(db, table, p0).ventesRefs,
                      currentColumn: 'id',
                      referencedColumn: 'article_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$ArticlesTableProcessedTableManager =
    ProcessedTableManager<
      _$BaseDeDonnees,
      $ArticlesTable,
      Article,
      $$ArticlesTableFilterComposer,
      $$ArticlesTableOrderingComposer,
      $$ArticlesTableAnnotationComposer,
      $$ArticlesTableCreateCompanionBuilder,
      $$ArticlesTableUpdateCompanionBuilder,
      (Article, $$ArticlesTableReferences),
      Article,
      PrefetchHooks Function({bool ventesRefs})
    >;
typedef $$VentesTableCreateCompanionBuilder = VentesCompanion Function({
  Value<int> id,
  required int articleId,
  required double prixReel,
  required DateTime dateVente,
  Value<double> fraisReels,
  Value<String> plateforme,
});
typedef $$VentesTableUpdateCompanionBuilder = VentesCompanion Function({
  Value<int> id,
  Value<int> articleId,
  Value<double> prixReel,
  Value<DateTime> dateVente,
  Value<double> fraisReels,
  Value<String> plateforme,
});

final class $$VentesTableReferences
    extends BaseReferences<_$BaseDeDonnees, $VentesTable, Vente> {
  $$VentesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ArticlesTable _articleIdTable(_$BaseDeDonnees db) =>
      db.articles.createAlias('ventes__article_id__articles__id');

  $$ArticlesTableProcessedTableManager get articleId {
    final $_column = $_itemColumn<int>('article_id')!;

    final manager = $$ArticlesTableTableManager(
      $_db,
      $_db.articles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_articleIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$VentesTableFilterComposer
    extends Composer<_$BaseDeDonnees, $VentesTable> {
  $$VentesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get prixReel => $composableBuilder(
    column: $table.prixReel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get dateVente => $composableBuilder(
    column: $table.dateVente,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get fraisReels => $composableBuilder(
    column: $table.fraisReels,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get plateforme => $composableBuilder(
    column: $table.plateforme,
    builder: (column) => ColumnFilters(column),
  );

  $$ArticlesTableFilterComposer get articleId {
    final $$ArticlesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.articleId,
      referencedTable: $db.articles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ArticlesTableFilterComposer(
            $db: $db,
            $table: $db.articles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$VentesTableOrderingComposer
    extends Composer<_$BaseDeDonnees, $VentesTable> {
  $$VentesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get prixReel => $composableBuilder(
    column: $table.prixReel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get dateVente => $composableBuilder(
    column: $table.dateVente,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get fraisReels => $composableBuilder(
    column: $table.fraisReels,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get plateforme => $composableBuilder(
    column: $table.plateforme,
    builder: (column) => ColumnOrderings(column),
  );

  $$ArticlesTableOrderingComposer get articleId {
    final $$ArticlesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.articleId,
      referencedTable: $db.articles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ArticlesTableOrderingComposer(
            $db: $db,
            $table: $db.articles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$VentesTableAnnotationComposer
    extends Composer<_$BaseDeDonnees, $VentesTable> {
  $$VentesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<double> get prixReel =>
      $composableBuilder(column: $table.prixReel, builder: (column) => column);

  GeneratedColumn<DateTime> get dateVente =>
      $composableBuilder(column: $table.dateVente, builder: (column) => column);

  GeneratedColumn<double> get fraisReels => $composableBuilder(
    column: $table.fraisReels,
    builder: (column) => column,
  );

  GeneratedColumn<String> get plateforme => $composableBuilder(
    column: $table.plateforme,
    builder: (column) => column,
  );

  $$ArticlesTableAnnotationComposer get articleId {
    final $$ArticlesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.articleId,
      referencedTable: $db.articles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ArticlesTableAnnotationComposer(
            $db: $db,
            $table: $db.articles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$VentesTableTableManager
    extends
        RootTableManager<
          _$BaseDeDonnees,
          $VentesTable,
          Vente,
          $$VentesTableFilterComposer,
          $$VentesTableOrderingComposer,
          $$VentesTableAnnotationComposer,
          $$VentesTableCreateCompanionBuilder,
          $$VentesTableUpdateCompanionBuilder,
          (Vente, $$VentesTableReferences),
          Vente,
          PrefetchHooks Function({bool articleId})
        > {
  $$VentesTableTableManager(_$BaseDeDonnees db, $VentesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$VentesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$VentesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$VentesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> articleId = const Value.absent(),
                Value<double> prixReel = const Value.absent(),
                Value<DateTime> dateVente = const Value.absent(),
                Value<double> fraisReels = const Value.absent(),
                Value<String> plateforme = const Value.absent(),
              }) => VentesCompanion(
                id: id,
                articleId: articleId,
                prixReel: prixReel,
                dateVente: dateVente,
                fraisReels: fraisReels,
                plateforme: plateforme,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int articleId,
                required double prixReel,
                required DateTime dateVente,
                Value<double> fraisReels = const Value.absent(),
                Value<String> plateforme = const Value.absent(),
              }) => VentesCompanion.insert(
                id: id,
                articleId: articleId,
                prixReel: prixReel,
                dateVente: dateVente,
                fraisReels: fraisReels,
                plateforme: plateforme,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$VentesTable, Vente>(table),
                  $$VentesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({articleId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (articleId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.articleId,
                        referencedTable: $$VentesTableReferences
                            ._articleIdTable(db),
                        referencedColumn: $$VentesTableReferences
                            ._articleIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$VentesTableProcessedTableManager =
    ProcessedTableManager<
      _$BaseDeDonnees,
      $VentesTable,
      Vente,
      $$VentesTableFilterComposer,
      $$VentesTableOrderingComposer,
      $$VentesTableAnnotationComposer,
      $$VentesTableCreateCompanionBuilder,
      $$VentesTableUpdateCompanionBuilder,
      (Vente, $$VentesTableReferences),
      Vente,
      PrefetchHooks Function({bool articleId})
    >;
typedef $$ProfilsFraisTableTableCreateCompanionBuilder =
    ProfilsFraisTableCompanion Function({
      required String plateforme,
      required double pourcentage,
      required double fixe,
      Value<int> rowid,
    });
typedef $$ProfilsFraisTableTableUpdateCompanionBuilder =
    ProfilsFraisTableCompanion Function({
      Value<String> plateforme,
      Value<double> pourcentage,
      Value<double> fixe,
      Value<int> rowid,
    });

class $$ProfilsFraisTableTableFilterComposer
    extends Composer<_$BaseDeDonnees, $ProfilsFraisTableTable> {
  $$ProfilsFraisTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get plateforme => $composableBuilder(
    column: $table.plateforme,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get pourcentage => $composableBuilder(
    column: $table.pourcentage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get fixe => $composableBuilder(
    column: $table.fixe,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ProfilsFraisTableTableOrderingComposer
    extends Composer<_$BaseDeDonnees, $ProfilsFraisTableTable> {
  $$ProfilsFraisTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get plateforme => $composableBuilder(
    column: $table.plateforme,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get pourcentage => $composableBuilder(
    column: $table.pourcentage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get fixe => $composableBuilder(
    column: $table.fixe,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProfilsFraisTableTableAnnotationComposer
    extends Composer<_$BaseDeDonnees, $ProfilsFraisTableTable> {
  $$ProfilsFraisTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get plateforme => $composableBuilder(
    column: $table.plateforme,
    builder: (column) => column,
  );

  GeneratedColumn<double> get pourcentage => $composableBuilder(
    column: $table.pourcentage,
    builder: (column) => column,
  );

  GeneratedColumn<double> get fixe =>
      $composableBuilder(column: $table.fixe, builder: (column) => column);
}

class $$ProfilsFraisTableTableTableManager
    extends
        RootTableManager<
          _$BaseDeDonnees,
          $ProfilsFraisTableTable,
          ProfilsFraisTableData,
          $$ProfilsFraisTableTableFilterComposer,
          $$ProfilsFraisTableTableOrderingComposer,
          $$ProfilsFraisTableTableAnnotationComposer,
          $$ProfilsFraisTableTableCreateCompanionBuilder,
          $$ProfilsFraisTableTableUpdateCompanionBuilder,
          (
            ProfilsFraisTableData,
            BaseReferences<
              _$BaseDeDonnees,
              $ProfilsFraisTableTable,
              ProfilsFraisTableData
            >,
          ),
          ProfilsFraisTableData,
          PrefetchHooks Function()
        > {
  $$ProfilsFraisTableTableTableManager(
    _$BaseDeDonnees db,
    $ProfilsFraisTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProfilsFraisTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProfilsFraisTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProfilsFraisTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> plateforme = const Value.absent(),
                Value<double> pourcentage = const Value.absent(),
                Value<double> fixe = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProfilsFraisTableCompanion(
                plateforme: plateforme,
                pourcentage: pourcentage,
                fixe: fixe,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String plateforme,
                required double pourcentage,
                required double fixe,
                Value<int> rowid = const Value.absent(),
              }) => ProfilsFraisTableCompanion.insert(
                plateforme: plateforme,
                pourcentage: pourcentage,
                fixe: fixe,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ProfilsFraisTableTable, ProfilsFraisTableData>(
                    table,
                  ),
                  BaseReferences<
                    _$BaseDeDonnees,
                    $ProfilsFraisTableTable,
                    ProfilsFraisTableData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ProfilsFraisTableTableProcessedTableManager =
    ProcessedTableManager<
      _$BaseDeDonnees,
      $ProfilsFraisTableTable,
      ProfilsFraisTableData,
      $$ProfilsFraisTableTableFilterComposer,
      $$ProfilsFraisTableTableOrderingComposer,
      $$ProfilsFraisTableTableAnnotationComposer,
      $$ProfilsFraisTableTableCreateCompanionBuilder,
      $$ProfilsFraisTableTableUpdateCompanionBuilder,
      (
        ProfilsFraisTableData,
        BaseReferences<
          _$BaseDeDonnees,
          $ProfilsFraisTableTable,
          ProfilsFraisTableData
        >,
      ),
      ProfilsFraisTableData,
      PrefetchHooks Function()
    >;
typedef $$DepensesTableCreateCompanionBuilder = DepensesCompanion Function({
  Value<int> id,
  required String libelle,
  required double montant,
  required DateTime date,
  Value<String> categorie,
  Value<String> note,
  Value<DateTime> creeLe,
});
typedef $$DepensesTableUpdateCompanionBuilder = DepensesCompanion Function({
  Value<int> id,
  Value<String> libelle,
  Value<double> montant,
  Value<DateTime> date,
  Value<String> categorie,
  Value<String> note,
  Value<DateTime> creeLe,
});

class $$DepensesTableFilterComposer
    extends Composer<_$BaseDeDonnees, $DepensesTable> {
  $$DepensesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get libelle => $composableBuilder(
    column: $table.libelle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get montant => $composableBuilder(
    column: $table.montant,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categorie => $composableBuilder(
    column: $table.categorie,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get creeLe => $composableBuilder(
    column: $table.creeLe,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DepensesTableOrderingComposer
    extends Composer<_$BaseDeDonnees, $DepensesTable> {
  $$DepensesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get libelle => $composableBuilder(
    column: $table.libelle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get montant => $composableBuilder(
    column: $table.montant,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categorie => $composableBuilder(
    column: $table.categorie,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get creeLe => $composableBuilder(
    column: $table.creeLe,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DepensesTableAnnotationComposer
    extends Composer<_$BaseDeDonnees, $DepensesTable> {
  $$DepensesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get libelle =>
      $composableBuilder(column: $table.libelle, builder: (column) => column);

  GeneratedColumn<double> get montant =>
      $composableBuilder(column: $table.montant, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get categorie =>
      $composableBuilder(column: $table.categorie, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<DateTime> get creeLe =>
      $composableBuilder(column: $table.creeLe, builder: (column) => column);
}

class $$DepensesTableTableManager
    extends
        RootTableManager<
          _$BaseDeDonnees,
          $DepensesTable,
          Depense,
          $$DepensesTableFilterComposer,
          $$DepensesTableOrderingComposer,
          $$DepensesTableAnnotationComposer,
          $$DepensesTableCreateCompanionBuilder,
          $$DepensesTableUpdateCompanionBuilder,
          (Depense, BaseReferences<_$BaseDeDonnees, $DepensesTable, Depense>),
          Depense,
          PrefetchHooks Function()
        > {
  $$DepensesTableTableManager(_$BaseDeDonnees db, $DepensesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DepensesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DepensesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DepensesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> libelle = const Value.absent(),
                Value<double> montant = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<String> categorie = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<DateTime> creeLe = const Value.absent(),
              }) => DepensesCompanion(
                id: id,
                libelle: libelle,
                montant: montant,
                date: date,
                categorie: categorie,
                note: note,
                creeLe: creeLe,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String libelle,
                required double montant,
                required DateTime date,
                Value<String> categorie = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<DateTime> creeLe = const Value.absent(),
              }) => DepensesCompanion.insert(
                id: id,
                libelle: libelle,
                montant: montant,
                date: date,
                categorie: categorie,
                note: note,
                creeLe: creeLe,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DepensesTable, Depense>(table),
                  BaseReferences<_$BaseDeDonnees, $DepensesTable, Depense>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DepensesTableProcessedTableManager =
    ProcessedTableManager<
      _$BaseDeDonnees,
      $DepensesTable,
      Depense,
      $$DepensesTableFilterComposer,
      $$DepensesTableOrderingComposer,
      $$DepensesTableAnnotationComposer,
      $$DepensesTableCreateCompanionBuilder,
      $$DepensesTableUpdateCompanionBuilder,
      (Depense, BaseReferences<_$BaseDeDonnees, $DepensesTable, Depense>),
      Depense,
      PrefetchHooks Function()
    >;

class $BaseDeDonneesManager {
  final _$BaseDeDonnees _db;
  $BaseDeDonneesManager(this._db);
  $$ArticlesTableTableManager get articles =>
      $$ArticlesTableTableManager(_db, _db.articles);
  $$VentesTableTableManager get ventes =>
      $$VentesTableTableManager(_db, _db.ventes);
  $$ProfilsFraisTableTableTableManager get profilsFraisTable =>
      $$ProfilsFraisTableTableTableManager(_db, _db.profilsFraisTable);
  $$DepensesTableTableManager get depenses =>
      $$DepensesTableTableManager(_db, _db.depenses);
}
