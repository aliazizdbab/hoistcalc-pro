enum AppLanguage { en, ar }

class AppStrings {
  final AppLanguage lang;

  const AppStrings(this.lang);

  bool get isAr => lang == AppLanguage.ar;

  String get appTitle => isAr ? 'حاسبة ونش الحفر والترفل' : 'HoistCalc Pro';
  String get appSubtitle => isAr ? 'HoistCalc Pro • هندسة الحفر' : 'Drawworks & Traveling Block';

  // Navigation
  String get navCalculator => isAr ? 'الحاسبة' : 'Calculator';
  String get navLayers => isAr ? 'الطبقات' : 'Layers';
  String get navSimulator => isAr ? 'المحاكي' : 'Simulator';
  String get navPresets => isAr ? 'الأبراج' : 'Presets';

  // Hero Card
  String get layer1RisePerWrap => isAr ? 'ارتفاع البكرة المتحركة / لفة (الطبقة 1)' : 'LAYER 1 BLOCK RISE / WRAP';
  String get drumToRopeRatio => isAr ? 'نسبة D/d' : 'D/d RATIO';
  String get ratioSafe => isAr ? 'آمن (≥ 20)' : 'SAFE (≥ 20)';
  String get ratioWarning => isAr ? 'تحذير (16–20)' : 'WARN (16–20)';
  String get ratioCritical => isAr ? 'حرج (< 16)' : 'CRITICAL (< 16)';
  String get mechanicalAdvantage => isAr ? 'الفائدة الميكانيكية' : 'Ideal MA';
  String get speedRatio => isAr ? 'نسبة سرعة الخط السريع' : 'Fast Line Speed';
  String get fastLineLabel => isAr ? 'الخط السريع / لفة' : 'Fast Line / Wrap';

  // Drum Geometry Card
  String get drumGeometryTitle => isAr ? 'هندسة أسطوانة ونش الحفر' : 'Drawworks Drum Geometry';
  String get bareCircumference => isAr ? 'المحيط الفارغ (C_bare)' : 'Bare Circumference';
  String get bareDiameter => isAr ? 'القطر الفارغ (D_bare)' : 'Bare Diameter';
  String get syncedDiameter => isAr ? 'القطر المتزامن' : 'Synced Diameter';
  String get syncedCircumference => isAr ? 'المحيط المتزامن' : 'Synced Circumference';

  // Wire Diameter Card
  String get wireDiameterTitle => isAr ? 'قطر كابل الحفر (d)' : 'Drilling Line Diameter (d)';
  String get customWireDiameter => isAr ? 'قطر مخصص' : 'Custom Diameter';

  // Reeving Card
  String get reevingTitle => isAr ? 'نظام التبكير وعدد الخطوط (N)' : 'Reeving / Hoisting System (N)';
  String get linesStrung => isAr ? 'عدد الخطوط' : 'Lines Strung';
  String get blockSheaves => isAr ? 'بكرات البكرة المتحركة' : 'Block Sheaves';
  String get sheavesFormulaHint => isAr ? 'عدد الخطوط = 2 × عدد البكرات' : 'Lines (N) = 2 × Traveling Block Sheaves';

  // Spooling Pattern Card
  String get spoolingPatternTitle => isAr ? 'نمط اللف وأخاديد الأسطوانة' : 'Spooling Pattern (Drum Grooving)';
  String get lebusTitle => isAr ? 'أخاديد ليبوس (متداخل)' : 'Lebus / Helical Nested';
  String get lebusSubtitle => isAr ? 'زيادة القطر الفعال = √3 × d (≈ 1.732d)' : 'Layer pitch increment = √3 × d (≈ 1.732d)';
  String get smoothTitle => isAr ? 'أسطوانة ملساء (غير متداخل)' : 'Smooth / Non-Nested';
  String get smoothSubtitle => isAr ? 'زيادة القطر الفعال = 2 × d' : 'Layer pitch increment = 2 × d';

  // Multi-Layer Table
  String get multiLayerTitle => isAr ? 'جدول الطبقات (1 إلى 6)' : 'Multi-Layer Breakdown (Layers 1–6)';
  String get colLayer => isAr ? 'الطبقة' : 'Layer';
  String get colPitchDiam => isAr ? 'القطر الفعال' : 'Pitch Dia.';
  String get colFastLine => isAr ? 'الخط السريع' : 'Fast Line';
  String get colBlockRise => isAr ? 'ارتفاع البكرة' : 'Block Rise';
  String get colSpeedGain => isAr ? 'زيادة السرعة' : 'vs L1';
  String get layerSpeedNote => isAr
      ? 'تزداد سرعة وارتفاع البكرة المتحركة في الطبقات العليا مقارنة بالطبقة الأولى.'
      : 'Upper spooling layers increase traveling block rise & speed per drum revolution vs Layer 1.';

  // 2D Visual Diagram
  String get diagramTitle => isAr ? 'مقطع عرضي تفاعلي لطبقات الأسطوانة' : 'Interactive 2D Drum Cross-Section';
  String get diagramLayersShown => isAr ? 'عدد الطبقات المعروضة' : 'Active Layers Displayed';
  String get bareDrumLabel => isAr ? 'الأسطوانة الفارغة' : 'Bare Drum';
  String get layerPrefix => isAr ? 'طبقة' : 'L';

  // Stand Travel Simulator
  String get simulatorTitle => isAr ? 'محاكي ارتفاع الستاند والترفل' : 'Stand / Target Travel Simulator';
  String get wrapsPerLayer => isAr ? 'اللفات لكل طبقة (W_layer)' : 'Wraps per Layer';
  String get deadWraps => isAr ? 'لفات الأمان على الطبقة 1' : 'Dead Wraps (Layer 1)';
  String get targetTravel => isAr ? 'ارتفاع الترفل المطلوب' : 'Target Block Travel';
  String get totalRevolutions => isAr ? 'إجمالي دورات الأسطوانة' : 'Total Drum Revolutions';
  String get startEndLayer => isAr ? 'الطبقة (البداية → النهاية)' : 'Layer Span (Start → End)';
  String get totalFastLinePulled => isAr ? 'إجمالي الخط السريع المسحوب' : 'Total Fast Line Pulled';
  String get spoolingBreakdown => isAr ? 'توزيع اللفات حسب الطبقة' : 'Wrap-by-Wrap Layer Breakdown';
  String get wrapsUnit => isAr ? 'لفة' : 'wraps';
  String get revsUnit => isAr ? 'دورة' : 'revs';

  // Presets Manager
  String get presetsTitle => isAr ? 'إعدادات الأبراج المحفوظة' : 'Rig Presets Manager';
  String get saveCurrentPreset => isAr ? 'حفظ الإعداد الحالي' : 'Save Current Setup';
  String get presetNameHint => isAr ? 'مثال: برج 14 - 10 خطوط - 1.5 بوصة' : 'e.g., Rig 14 - 10 Lines - 1.5 in';
  String get save => isAr ? 'حفظ' : 'Save';
  String get cancel => isAr ? 'إلغاء' : 'Cancel';
  String get load => isAr ? 'تحميل' : 'Load';
  String get delete => isAr ? 'حذف' : 'Delete';
  String get presetLoaded => isAr ? 'تم تحميل إعداد البرج' : 'Rig preset loaded';
  String get presetSaved => isAr ? 'تم حفظ إعداد البرج محلياً' : 'Rig preset saved offline';
  String get noPresets => isAr ? 'لا توجد إعدادات محفوظة بعد' : 'No saved rig presets yet';

  // Export & Share
  String get exportPdf => isAr ? 'تصدير PDF هندسي' : 'Export Engineering PDF';
  String get shareText => isAr ? 'مشاركة التقرير النصي' : 'Share Text Report';
  String get exportTitle => isAr ? 'تصدير ومشاركة النتائج' : 'Export & Share';
  String get pdfReady => isAr ? 'تم إنشاء ملف PDF الهندسي' : 'Engineering PDF generated';
  String get exportFailed => isAr ? 'تعذر التصدير' : 'Export failed';
  String get offlineBadge => isAr ? 'عمل دون إنترنت 100%' : '100% OFFLINE';
}
