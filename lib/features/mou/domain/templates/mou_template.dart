import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../../core/utils/dates.dart';
import '../mou.dart';

typedef MouFonts = ({pw.Font regular, pw.Font bold});

/// Template Method pattern: [build] fixes the order and layout of every MOU;
/// subclasses fill in the parts that differ per partner type.
abstract class MouTemplate {
  const MouTemplate();

  String get title;
  String get partnerRole;
  String get purpose;

  /// Clauses that every MOU of this type must contain.
  List<String> get standardTerms;

  static const _emerald = PdfColor.fromInt(0xFF0F4C3A);
  static const _gold = PdfColor.fromInt(0xFFC8963E);
  static const _grey = PdfColor.fromInt(0xFF6B665E);

  /// The template method.
  Future<Uint8List> build(Mou mou, MouFonts fonts) {
    final document = pw.Document(title: title, author: mou.organisation);
    document.addPage(
      pw.MultiPage(
        pageTheme: pw.PageTheme(
          margin: const pw.EdgeInsets.all(48),
          theme: pw.ThemeData.withFont(base: fonts.regular, bold: fonts.bold),
          buildForeground: (_) =>
              mou.status == MouStatus.signed ? pw.SizedBox() : watermark(),
        ),
        footer: (c) => pw.Align(
          alignment: pw.Alignment.centerRight,
          child: pw.Text(
            'Page ${c.pageNumber} of ${c.pagesCount}',
            style: const pw.TextStyle(fontSize: 9, color: _grey),
          ),
        ),
        build: (_) => [
          ...header(mou),
          ...parties(mou),
          ...obligations(mou),
          ...terms(mou),
          ...signatures(mou),
        ],
      ),
    );
    return document.save();
  }

  List<pw.Widget> header(Mou mou) => [
    pw.Text(
      mou.organisation,
      style: const pw.TextStyle(
        fontSize: 12,
        color: _gold,
        fontWeight: pw.FontWeight.bold,
      ),
    ),
    pw.SizedBox(height: 4),
    pw.Text(
      title,
      style: const pw.TextStyle(
        fontSize: 20,
        color: _emerald,
        fontWeight: pw.FontWeight.bold,
      ),
    ),
    pw.Divider(color: _emerald),
    pw.SizedBox(height: 8),
  ];

  List<pw.Widget> parties(Mou mou) => [
    heading('1. Parties and purpose'),
    paragraph(
      'This Memorandum of Understanding is made between ${mou.organisation} '
      '("the Organiser") and ${mou.partnerName} ("the $partnerRole").',
    ),
    paragraph(purpose),
    if (mou.eventTitle.isNotEmpty) paragraph('Event: ${mou.eventTitle}'),
    paragraph(
      'Period: ${Dates.day(mou.startDate)} to ${Dates.day(mou.endDate)}',
    ),
  ];

  List<pw.Widget> obligations(Mou mou) => [
    if (mou.deliverables.isNotEmpty) ...[
      heading('2. Deliverables'),
      ...bullets(mou.deliverables),
    ],
    heading('3. Obligations of the Organiser'),
    ...bullets(mou.ourObligations),
    heading('4. Obligations of the $partnerRole'),
    ...bullets(mou.partnerObligations),
  ];

  List<pw.Widget> terms(Mou mou) => [
    heading('5. Terms'),
    ...bullets([...standardTerms, ...mou.terms]),
  ];

  List<pw.Widget> signatures(Mou mou) {
    pw.Widget block(String party) => pw.Expanded(
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            party,
            style: const pw.TextStyle(fontWeight: pw.FontWeight.bold),
          ),
          for (final line in ['Name', 'Designation', 'Signature', 'Date'])
            pw.Padding(
              padding: const pw.EdgeInsets.only(top: 18),
              child: pw.Text(
                '$line: ______________________',
                style: const pw.TextStyle(fontSize: 10),
              ),
            ),
        ],
      ),
    );
    return [
      heading('6. Signatures'),
      pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          block(mou.organisation),
          pw.SizedBox(width: 24),
          block(mou.partnerName),
        ],
      ),
    ];
  }

  // Shared building blocks -------------------------------------------------

  pw.Widget heading(String text) => pw.Padding(
    padding: const pw.EdgeInsets.only(top: 14, bottom: 6),
    child: pw.Text(
      text,
      style: const pw.TextStyle(
        fontSize: 13,
        color: _emerald,
        fontWeight: pw.FontWeight.bold,
      ),
    ),
  );

  pw.Widget paragraph(String text) => pw.Padding(
    padding: const pw.EdgeInsets.only(bottom: 6),
    child: pw.Text(
      text,
      style: const pw.TextStyle(fontSize: 11, lineSpacing: 3),
    ),
  );

  List<pw.Widget> bullets(List<String> items) => [
    for (final item in items)
      pw.Bullet(
        text: item,
        style: const pw.TextStyle(fontSize: 11, lineSpacing: 3),
        bulletColor: _gold,
        bulletSize: 4,
      ),
  ];

  /// On every page until the MOU is signed.
  pw.Widget watermark() => pw.Center(
    child: pw.Transform.rotate(
      angle: 0.7,
      child: pw.Opacity(
        opacity: 0.12,
        child: pw.Text(
          watermarkText,
          textAlign: pw.TextAlign.center,
          style: const pw.TextStyle(
            fontSize: 40,
            color: _emerald,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
      ),
    ),
  );

  static const watermarkText = 'Draft - review before signing';
}
