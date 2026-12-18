import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';
import '../models/hoist_models.dart';

class ReportExporter {
  /// Builds a clean formatted plain-text engineering report for instant sharing.
  static String buildFormattedTextReport(HoistCalculationResult result) {
    final c = result.config;
    final sim = result.standTravel;
    final pattern = c.spoolingPattern == SpoolingPattern.lebus
        ? 'Lebus / Helical Nested (sqrt(3)*d)'
        : 'Smooth / Non-Nested (2*d)';
    final ratioStatus = switch (result.ratioStatus) {
      DrumRatioStatus.safe => 'SAFE (>= 20)',
      DrumRatioStatus.warning => 'WARNING (16-20)',
      DrumRatioStatus.critical => 'CRITICAL (< 16)',
    };

    final buf = StringBuffer()
      ..writeln('========================================')
      ..writeln('HOISTCALC PRO - ENGINEERING DATA SHEET')
      ..writeln('========================================')
      ..writeln(
        'Bare Drum Circumference : ${c.bareDrumCircumferenceFeet.toStringAsFixed(3)} ft (${c.bareDrumCircumferenceMeters.toStringAsFixed(3)} m)',
      )
      ..writeln(
        'Bare Drum Diameter      : ${c.bareDrumDiameterInches.toStringAsFixed(3)} in (${c.bareDrumDiameterMm.toStringAsFixed(1)} mm)',
      )
      ..writeln(
        'Drilling Line Diameter  : ${c.wireDiameterInches.toStringAsFixed(3)} in (${c.wireDiameterMm.toStringAsFixed(2)} mm)',
      )
      ..writeln(
        'Lines Strung (N)        : ${c.linesStrung} (${c.travelingBlockSheaves} block sheaves)',
      )
      ..writeln('Spooling Pattern        : $pattern')
      ..writeln(
        'Drum-to-Rope Ratio (D/d): ${result.drumToRopeRatio.toStringAsFixed(2)} [$ratioStatus]',
      )
      ..writeln(
        'Mechanical Advantage    : ${result.idealMechanicalAdvantage}:1 | Fast Line Speed = ${result.speedRatio}x Block',
      )
      ..writeln('')
      ..writeln('--- MULTI-LAYER BREAKDOWN (LAYERS 1-6) ---')
      ..writeln('Layer | Pitch(in) | FastLine(ft) | BlockRise(ft / in / cm) | vs L1');

    for (final l in result.layers) {
      final pct = l.layerNumber == 1
          ? 'BASE'
          : '+${l.percentIncreaseOverLayer1.toStringAsFixed(1)}%';
      buf.writeln(
        '  L${l.layerNumber}  | ${l.pitchDiameterInches.toStringAsFixed(2).padLeft(9)} | '
        '${l.fastLineFeetPerWrap.toStringAsFixed(3).padLeft(12)} | '
        '${l.blockRiseFeetPerWrap.toStringAsFixed(3)} ft / '
        '${l.blockRiseInchesPerWrap.toStringAsFixed(2)} in / '
        '${l.blockRiseCmPerWrap.toStringAsFixed(1)} cm | $pct',
      );
    }

    buf
      ..writeln('')
      ..writeln('--- STAND / TARGET TRAVEL SIMULATION ---')
      ..writeln(
        'Target Travel           : ${sim.targetTravelFeet.toStringAsFixed(1)} ft (${sim.targetTravelMeters.toStringAsFixed(2)} m)',
      )
      ..writeln(
        'Wraps/Layer / Dead Wraps: ${c.wrapsPerLayer} / ${c.deadWraps}',
      )
      ..writeln(
        'Total Drum Revolutions  : ${sim.totalRevolutions.toStringAsFixed(2)} revs',
      )
      ..writeln(
        'Layer Span              : Layer ${sim.startingLayer} -> Layer ${sim.endingLayer}',
      )
      ..writeln(
        'Total Fast Line Pulled  : ${sim.totalFastLineFeet.toStringAsFixed(1)} ft (${sim.totalFastLineMeters.toStringAsFixed(2)} m)',
      )
      ..writeln('========================================');

    return buf.toString();
  }

  /// Generates an offline Engineering PDF Sheet and returns the saved file path.
  static Future<File> generatePdfEngineeringSheet(
    HoistCalculationResult result,
  ) async {
    final pdf = pw.Document();
    final c = result.config;
    final sim = result.standTravel;

    final ratioColor = switch (result.ratioStatus) {
      DrumRatioStatus.safe => PdfColors.green700,
      DrumRatioStatus.warning => PdfColors.amber700,
      DrumRatioStatus.critical => PdfColors.red700,
    };

    final ratioLabel = switch (result.ratioStatus) {
      DrumRatioStatus.safe => 'SAFE (>= 20)',
      DrumRatioStatus.warning => 'WARNING (16 - 20)',
      DrumRatioStatus.critical => 'CRITICAL (< 16)',
    };

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(28),
        build: (context) => [
          pw.Container(
            padding: const pw.EdgeInsets.all(14),
            decoration: pw.BoxDecoration(
              color: PdfColor.fromHex('#0F1419'),
              borderRadius: pw.BorderRadius.circular(6),
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'HOISTCALC PRO',
                      style: pw.TextStyle(
                        color: PdfColor.fromHex('#06B6D4'),
                        fontSize: 18,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.SizedBox(height: 2),
                    pw.Text(
                      'Drawworks & Traveling Block Engineering Sheet',
                      style: const pw.TextStyle(
                        color: PdfColors.white,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
                pw.Container(
                  padding: const pw.EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: pw.BoxDecoration(
                    color: ratioColor,
                    borderRadius: pw.BorderRadius.circular(4),
                  ),
                  child: pw.Text(
                    'D/d: ${result.drumToRopeRatio.toStringAsFixed(2)} ($ratioLabel)',
                    style: pw.TextStyle(
                      color: PdfColors.white,
                      fontSize: 10,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 16),
          pw.Text(
            '1. RIG & DRAWWORKS SPECIFICATIONS',
            style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 6),
          pw.TableHelper.fromTextArray(
            headerStyle: pw.TextStyle(
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.white,
              fontSize: 9,
            ),
            headerDecoration: pw.BoxDecoration(
              color: PdfColor.fromHex('#1A222C'),
            ),
            cellStyle: const pw.TextStyle(fontSize: 9),
            headers: ['Parameter', 'Imperial', 'Metric'],
            data: [
              [
                'Bare Drum Circumference (C_bare)',
                '${c.bareDrumCircumferenceFeet.toStringAsFixed(3)} ft',
                '${c.bareDrumCircumferenceMeters.toStringAsFixed(3)} m',
              ],
              [
                'Bare Drum Diameter (D_bare)',
                '${c.bareDrumDiameterInches.toStringAsFixed(3)} in',
                '${c.bareDrumDiameterMm.toStringAsFixed(1)} mm',
              ],
              [
                'Drilling Line Diameter (d)',
                '${c.wireDiameterInches.toStringAsFixed(3)} in',
                '${c.wireDiameterMm.toStringAsFixed(2)} mm',
              ],
              [
                'Lines Strung (N) / Sheaves',
                '${c.linesStrung} lines',
                '${c.travelingBlockSheaves} block sheaves',
              ],
              [
                'Spooling Pattern',
                c.spoolingPattern == SpoolingPattern.lebus
                    ? 'Lebus / Helical Nested'
                    : 'Smooth / Non-Nested',
                c.spoolingPattern == SpoolingPattern.lebus
                    ? 'sqrt(3) * d'
                    : '2 * d',
              ],
              [
                'Mechanical Advantage / Speed Ratio',
                'MA = ${result.idealMechanicalAdvantage}:1',
                'Fast Line = ${result.speedRatio}x Block',
              ],
            ],
          ),
          pw.SizedBox(height: 16),
          pw.Text(
            '2. MULTI-LAYER TRAVELING BLOCK BREAKDOWN (LAYERS 1 - 6)',
            style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 6),
          pw.TableHelper.fromTextArray(
            headerStyle: pw.TextStyle(
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.white,
              fontSize: 8.5,
            ),
            headerDecoration: pw.BoxDecoration(
              color: PdfColor.fromHex('#1A222C'),
            ),
            cellStyle: const pw.TextStyle(fontSize: 8.5),
            headers: [
              'Layer',
              'Pitch Dia (in / mm)',
              'Fast Line / Wrap (ft / m)',
              'Block Rise (ft)',
              'Block Rise (in)',
              'Block Rise (cm)',
              'vs L1',
            ],
            data: result.layers.map((l) {
              return [
                'L${l.layerNumber}',
                '${l.pitchDiameterInches.toStringAsFixed(2)}" / ${l.pitchDiameterMm.toStringAsFixed(1)}',
                '${l.fastLineFeetPerWrap.toStringAsFixed(3)} / ${l.fastLineMetersPerWrap.toStringAsFixed(3)}',
                l.blockRiseFeetPerWrap.toStringAsFixed(3),
                l.blockRiseInchesPerWrap.toStringAsFixed(2),
                l.blockRiseCmPerWrap.toStringAsFixed(2),
                l.layerNumber == 1
                    ? 'BASE'
                    : '+${l.percentIncreaseOverLayer1.toStringAsFixed(1)}%',
              ];
            }).toList(),
          ),
          pw.SizedBox(height: 16),
          pw.Text(
            '3. STAND / TARGET TRAVEL SIMULATION',
            style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 6),
          pw.TableHelper.fromTextArray(
            headerStyle: pw.TextStyle(
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.white,
              fontSize: 9,
            ),
            headerDecoration: pw.BoxDecoration(
              color: PdfColor.fromHex('#1A222C'),
            ),
            cellStyle: const pw.TextStyle(fontSize: 9),
            headers: ['Simulation Metric', 'Value'],
            data: [
              [
                'Target Block Travel',
                '${sim.targetTravelFeet.toStringAsFixed(1)} ft (${sim.targetTravelMeters.toStringAsFixed(2)} m)',
              ],
              [
                'Wraps per Layer / Dead Wraps (L1)',
                '${c.wrapsPerLayer} wraps / ${c.deadWraps} dead wraps',
              ],
              [
                'Total Drum Revolutions Required',
                '${sim.totalRevolutions.toStringAsFixed(2)} revolutions',
              ],
              [
                'Layer Span (Start -> End)',
                'Layer ${sim.startingLayer} -> Layer ${sim.endingLayer}',
              ],
              [
                'Total Fast Line Pulled',
                '${sim.totalFastLineFeet.toStringAsFixed(1)} ft (${sim.totalFastLineMeters.toStringAsFixed(2)} m)',
              ],
            ],
          ),
          pw.SizedBox(height: 18),
          pw.Text(
            'Generated offline by HoistCalc Pro • Verify against rig-specific OEM drawworks charts.',
            style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey600),
          ),
        ],
      ),
    );

    final dir = await getTemporaryDirectory();
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final file = File('${dir.path}/HoistCalc_Pro_Sheet_$timestamp.pdf');
    await file.writeAsBytes(await pdf.save());
    return file;
  }

  static Future<void> sharePdf(HoistCalculationResult result) async {
    final file = await generatePdfEngineeringSheet(result);
    await Share.shareXFiles(
      [XFile(file.path, mimeType: 'application/pdf')],
      subject: 'HoistCalc Pro - Engineering Sheet',
    );
  }

  static Future<void> shareFormattedText(HoistCalculationResult result) async {
    final text = buildFormattedTextReport(result);
    await Share.share(text, subject: 'HoistCalc Pro - Calculation Report');
  }
}
