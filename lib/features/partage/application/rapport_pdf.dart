import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../domain/rapport_mensuel.dart';

/// Génération du rapport mensuel PDF (étape 23, V13) avec le
/// package libre `pdf` (compatible web/mobile, aucun `dart:io`) :
/// en-tête StockFripe bleu nuit, synthèse du mois, ventes listées,
/// dépenses, bénéfice net réel, compteurs DAC7 indicatifs.

String _euros(double v) => '${v.toStringAsFixed(2).replaceAll('.', ',')} €';

String _date(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')}/'
    '${d.month.toString().padLeft(2, '0')}/${d.year}';

const _bleuNuit = PdfColor.fromInt(0xFF04122B);
const _bleuRoyal = PdfColor.fromInt(0xFF1565D8);
const _cyan = PdfColor.fromInt(0xFF0E7FA8);

/// Construit les octets du PDF du rapport mensuel.
Future<Uint8List> genererRapportPdf(DonneesRapportMensuel rapport) async {
  final document = pw.Document(
    title: 'StockFripe — rapport de ${rapport.titre}',
    author: 'StockFripe',
  );
  final styleTitre = pw.TextStyle(
    fontSize: 20,
    fontWeight: pw.FontWeight.bold,
    color: PdfColors.white,
  );
  final styleSection = pw.TextStyle(
    fontSize: 13,
    fontWeight: pw.FontWeight.bold,
    color: _bleuNuit,
  );
  pw.Widget ligneSynthese(String libelle, String valeur, {bool gras = false}) {
    final style = pw.TextStyle(
      fontSize: 11,
      fontWeight: gras ? pw.FontWeight.bold : pw.FontWeight.normal,
    );
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 2),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(libelle, style: style),
          pw.Text(valeur, style: style),
        ],
      ),
    );
  }

  pw.Widget tableau(List<String> entetes, List<List<String>> lignes) {
    return pw.TableHelper.fromTextArray(
      headers: entetes,
      data: lignes,
      headerStyle: pw.TextStyle(
        fontSize: 9,
        fontWeight: pw.FontWeight.bold,
        color: PdfColors.white,
      ),
      headerDecoration: const pw.BoxDecoration(color: _bleuRoyal),
      cellStyle: const pw.TextStyle(fontSize: 9),
      cellPadding: const pw.EdgeInsets.symmetric(horizontal: 4, vertical: 3),
      border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
    );
  }

  document.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(36),
      footer: (contexte) => pw.Text(
        'StockFripe — rapport généré localement le '
        '${_date(rapport.genereLe)} · page ${contexte.pageNumber}/'
        '${contexte.pagesCount}',
        style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey600),
      ),
      build: (contexte) => [
        pw.Container(
          width: double.infinity,
          padding: const pw.EdgeInsets.all(16),
          decoration: const pw.BoxDecoration(
            color: _bleuNuit,
            borderRadius: pw.BorderRadius.all(pw.Radius.circular(10)),
          ),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text('StockFripe', style: styleTitre),
              pw.SizedBox(height: 4),
              pw.Text(
                'Rapport mensuel — ${rapport.titre}'
                '${rapport.nomBoutique.trim().isEmpty ? '' : ' · ${rapport.nomBoutique.trim()}'}',
                style: const pw.TextStyle(fontSize: 12, color: _cyan),
              ),
            ],
          ),
        ),
        pw.SizedBox(height: 18),
        pw.Text('Synthèse du mois', style: styleSection),
        pw.SizedBox(height: 6),
        ligneSynthese('Ventes', '${rapport.nombreVentes}'),
        ligneSynthese('Chiffre d’affaires', _euros(rapport.chiffreAffaires)),
        ligneSynthese('Panier moyen', _euros(rapport.panierMoyen)),
        ligneSynthese('Bénéfice des ventes', _euros(rapport.beneficeVentes)),
        ligneSynthese('Dépenses annexes', '−${_euros(rapport.totalDepenses)}'),
        ligneSynthese(
          'Bénéfice net réel',
          _euros(rapport.beneficeNetReel),
          gras: true,
        ),
        pw.SizedBox(height: 18),
        pw.Text('Ventes du mois', style: styleSection),
        pw.SizedBox(height: 6),
        if (rapport.ventes.isEmpty)
          pw.Text('Aucune vente ce mois-ci.')
        else
          tableau(
            ['Date', 'Article', 'Plateforme', 'Prix', 'Frais', 'Marge'],
            [
              for (final v in rapport.ventes)
                [
                  _date(v.date),
                  v.nom,
                  v.plateforme,
                  _euros(v.prixVente),
                  _euros(v.frais),
                  _euros(v.marge),
                ],
            ],
          ),
        pw.SizedBox(height: 18),
        pw.Text('Dépenses annexes du mois', style: styleSection),
        pw.SizedBox(height: 6),
        if (rapport.depenses.isEmpty)
          pw.Text('Aucune dépense annexe ce mois-ci.')
        else
          tableau(
            ['Date', 'Libellé', 'Catégorie', 'Montant'],
            [
              for (final d in rapport.depenses)
                [_date(d.date), d.libelle, d.categorie, _euros(d.montant)],
            ],
          ),
        pw.SizedBox(height: 18),
        pw.Text('Compteurs DAC7 (année en cours)', style: styleSection),
        pw.SizedBox(height: 6),
        if (rapport.compteursDac7.isEmpty)
          pw.Text('Aucune vente cette année pour le moment.')
        else
          tableau(
            ['Plateforme', 'Ventes / 30', 'CA / 2 000 €'],
            [
              for (final c in rapport.compteursDac7)
                [c.plateforme, '${c.nombreVentes}', _euros(c.chiffreAffaires)],
            ],
          ),
        pw.SizedBox(height: 8),
        pw.Text(
          DonneesRapportMensuel.mentionDac7,
          style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700),
        ),
      ],
    ),
  );
  return document.save();
}
