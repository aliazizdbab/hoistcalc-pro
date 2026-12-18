enum AppLanguage { en, ar }

class AppStrings {
  final AppLanguage lang;

  const AppStrings(this.lang);

  bool get isAr => lang == AppLanguage.ar;

  String get appTitle => isAr ? 'حاسبة ونش الحفر والترفل' : 'HoistCalc Pro';
  String get appSubtitle =>
      isAr ? 'HoistCalc Pro • هندسة الحفر' : 'Drawworks & Traveling Block';

  // Navigation
  String get navCalculator => isAr ? 'الحاسبة' : 'Calculator';
  String get navLayers => isAr ? 'الطبقات' : 'Layers';
  String get navSimulator => isAr ? 'المحاكي' : 'Simulator';
  String get navPresets => isAr ? 'الأبراج' : 'Presets';

  // Hero Card
  String get layer1RisePerWrap => isAr
      ? 'ارتفاع البكرة المتحركة / لفة (الطبقة 1)'
      : 'LAYER 1 BLOCK RISE / WRAP';
  String get drumToRopeRatio => isAr ? 'نسبة D/d' : 'D/d RATIO';
  String get ratioSafe => isAr ? 'آمن (≥ 20)' : 'SAFE (≥ 20)';
  String get ratioWarning => isAr ? 'تحذير (16–20)' : 'WARN (16–20)';
  String get ratioCritical => isAr ? 'حرج (< 16)' : 'CRITICAL (< 16)';
  String get mechanicalAdvantage => isAr ? 'الفائدة الميكانيكية' : 'Ideal MA';
  String get speedRatio => isAr ? 'نسبة سرعة الخط السريع' : 'Fast Line Speed';
  String get fastLineLabel => isAr ? 'الخط السريع / لفة' : 'Fast Line / Wrap';

  // Drum Geometry Card
  String get drumGeometryTitle =>
      isAr ? 'هندسة أسطوانة ونش الحفر' : 'Drawworks Drum Geometry';
  String get bareCircumference =>
      isAr ? 'المحيط الفارغ (C_bare)' : 'Bare Circumference';
  String get bareDiameter => isAr ? 'القطر الفارغ (D_bare)' : 'Bare Diameter';
  String get syncedDiameter => isAr ? 'القطر المتزامن' : 'Synced Diameter';
  String get syncedCircumference =>
      isAr ? 'المحيط المتزامن' : 'Synced Circumference';

  // Drum Wraps & Capacity Card (now in both Calculator & Simulator)
  String get drumCapacityTitle =>
      isAr ? 'سعة لفات الأسطوانة (عدد اللفات لكل طبقة)' : 'Drum Spooling Capacity (Wraps / Layer)';
  String get wrapsOnLayer1 =>
      isAr ? 'عدد اللفات في الطبقة الأولى (W₁)' : 'Wraps on Layer 1 (W₁)';
  String get deadWrapsLabel =>
      isAr ? 'لفات الأمان / البداية على الطبقة 1' : 'Dead / Initial Wraps on Drum';
  String get estimatedDrumWidth =>
      isAr ? 'عرض الأسطوانة التقديري (W₁ × d)' : 'Est. Drum Barrel Width (W₁ × d)';
  String get lebusAlternatingTitle => isAr
      ? 'تناوب عدد اللفات في ليبوس (W₁ / W₁−1)'
      : 'Lebus Alternating Wraps (W₁ / W₁−1)';
  String get lebusAlternatingSubtitle => isAr
      ? 'الطبقات الزوجية تحتوي لفة أقل (مثلاً: 38 ثم 37 ثم 38)'
      : 'Even layers nest 1 fewer wrap (e.g., 38 → 37 → 38)';

  // Wire Diameter Card
  String get wireDiameterTitle =>
      isAr ? 'قطر كابل الحفر (d)' : 'Drilling Line Diameter (d)';
  String get customWireDiameter => isAr ? 'قطر مخصص' : 'Custom Diameter';

  // Reeving Card
  String get reevingTitle =>
      isAr ? 'نظام التبكير وعدد الخطوط (N)' : 'Reeving / Hoisting System (N)';
  String get linesStrung => isAr ? 'عدد الخطوط' : 'Lines Strung';
  String get blockSheaves => isAr ? 'بكرات البكرة المتحركة' : 'Block Sheaves';
  String get sheavesFormulaHint => isAr
      ? 'عدد الخطوط = 2 × عدد البكرات'
      : 'Lines (N) = 2 × Traveling Block Sheaves';

  // Spooling Pattern Card
  String get spoolingPatternTitle =>
      isAr ? 'نمط اللف وأخاديد الأسطوانة' : 'Spooling Pattern (Drum Grooving)';
  String get lebusTitle =>
      isAr ? 'أخاديد ليبوس (متداخل)' : 'Lebus / Helical Nested';
  String get lebusSubtitle => isAr
      ? 'زيادة القطر الفعال = √3 × d (≈ 1.732d)'
      : 'Layer pitch increment = √3 × d (≈ 1.732d)';
  String get smoothTitle =>
      isAr ? 'أسطوانة ملساء (غير متداخل)' : 'Smooth / Non-Nested';
  String get smoothSubtitle => isAr
      ? 'زيادة القطر الفعال = 2 × d'
      : 'Layer pitch increment = 2 × d';

  // Multi-Layer Table & Engineering Proof
  String get multiLayerTitle =>
      isAr ? 'جدول الطبقات (1 إلى 6)' : 'Multi-Layer Breakdown (Layers 1–6)';
  String get colLayer => isAr ? 'الطبقة' : 'Layer';
  String get colWraps => isAr ? 'اللفات' : 'Wraps';
  String get colPitchDiam => isAr ? 'القطر الفعال' : 'Pitch Dia.';
  String get colFastLine => isAr ? 'الخط السريع' : 'Fast Line';
  String get colBlockRise => isAr ? 'ارتفاع / لفة' : 'Rise / Wrap';
  String get colFullLayerRise => isAr ? 'ارتفاع الطبقة' : 'Full Layer';
  String get colSpeedGain => isAr ? 'زيادة السرعة' : 'vs L1';
  String get layerSpeedNote => isAr
      ? 'تزداد سرعة وارتفاع البكرة المتحركة في الطبقات العليا مقارنة بالطبقة الأولى.'
      : 'Upper spooling layers increase traveling block rise & speed per drum revolution vs Layer 1.';
  String get formulaProofTitle =>
      isAr ? 'التحقق الهندسي من المعادلات (إثبات الحساب)' : 'Engineering Formula Verification';
  String get formulaProofSubtitle => isAr
      ? 'تحقق يدوياً من كل رقم مستخدم في الحسابات'
      : 'Step-by-step live equation audit for field verification';

  // 2D Visual Diagram
  String get diagramTitle => isAr
      ? 'مقطع عرضي تفاعلي لطبقات الأسطوانة'
      : 'Interactive 2D Drum Cross-Section';
  String get diagramLayersShown =>
      isAr ? 'عدد الطبقات المعروضة' : 'Active Layers Displayed';
  String get bareDrumLabel => isAr ? 'الأسطوانة الفارغة' : 'Bare Drum';
  String get layerPrefix => isAr ? 'طبقة' : 'L';

  // Stand Travel Simulator
  String get simulatorTitle =>
      isAr ? 'محاكي ارتفاع الستاند والترفل' : 'Stand / Target Travel Simulator';
  String get activeRigBanner =>
      isAr ? 'إعدادات الحفارة النشطة في المحاكاة' : 'Active Rig Parameters Simulated';
  String get modeHeightToRevs =>
      isAr ? 'من الارتفاع ← الدورات' : 'Height → Revs';
  String get modeRevsToHeight =>
      isAr ? 'من الدورات ← الارتفاع' : 'Revs → Height';
  String get wrapsPerLayer =>
      isAr ? 'عدد اللفات في الطبقة الأولى (W₁)' : 'Wraps on Layer 1 (W₁)';
  String get deadWraps =>
      isAr ? 'لفات الأمان / البداية' : 'Dead / Initial Wraps';
  String get targetTravel =>
      isAr ? 'ارتفاع الترفل المطلوب' : 'Target Block Travel';
  String get targetRevolutions =>
      isAr ? 'عدد دورات الأسطوانة المطلوب محاكاتها' : 'Drum Revolutions to Simulate';
  String get achievedBlockTravel =>
      isAr ? 'ارتفاع البكرة المتحركة الناتج' : 'Resulting Block Travel';
  String get totalRevolutions =>
      isAr ? 'إجمالي دورات الأسطوانة' : 'Total Drum Revolutions';
  String get startEndLayer =>
      isAr ? 'موقع الكابل (بداية → نهاية)' : 'Spool Span (Start → End)';
  String get totalFastLinePulled =>
      isAr ? 'إجمالي الخط السريع المسحوب' : 'Total Fast Line Pulled';
  String get spoolingBreakdown =>
      isAr ? 'توزيع اللفات والارتفاع حسب كل طبقة' : 'Wrap-by-Wrap Layer Breakdown';
  String get wrapsUnit => isAr ? 'لفة' : 'wraps';
  String get revsUnit => isAr ? 'دورة' : 'revs';
  String get wrapShort => isAr ? 'لفة' : 'W';

  // Presets Manager
  String get presetsTitle =>
      isAr ? 'إعدادات الأبراج المحفوظة' : 'Rig Presets Manager';
  String get saveCurrentPreset =>
      isAr ? 'حفظ الإعداد الحالي' : 'Save Current Setup';
  String get presetNameHint => isAr
      ? 'مثال: برج 14 - 38 لفة - 10 خطوط - 1.5 بوصة'
      : 'e.g., Rig 14 - 38 Wraps - 10 Lines - 1.5 in';
  String get save => isAr ? 'حفظ' : 'Save';
  String get cancel => isAr ? 'إلغاء' : 'Cancel';
  String get load => isAr ? 'تحميل' : 'Load';
  String get delete => isAr ? 'حذف' : 'Delete';
  String get presetLoaded => isAr ? 'تم تحميل إعداد البرج' : 'Rig preset loaded';
  String get presetSaved =>
      isAr ? 'تم حفظ إعداد البرج محلياً' : 'Rig preset saved offline';
  String get noPresets =>
      isAr ? 'لا توجد إعدادات محفوظة بعد' : 'No saved rig presets yet';

  // Export & Share
  String get exportPdf => isAr ? 'تصدير PDF هندسي' : 'Export Engineering PDF';
  String get shareText => isAr ? 'مشاركة التقرير النصي' : 'Share Text Report';
  String get exportTitle => isAr ? 'تصدير ومشاركة النتائج' : 'Export & Share';
  String get pdfReady =>
      isAr ? 'تم إنشاء ملف PDF الهندسي' : 'Engineering PDF generated';
  String get exportFailed => isAr ? 'تعذر التصدير' : 'Export failed';
  String get offlineBadge => isAr ? 'عمل دون إنترنت 100%' : '100% OFFLINE';

  // Updates (GitHub Releases)
  String get checkUpdates =>
      isAr ? 'التحقق من التحديثات' : 'Check for Updates';
  String get checkingUpdates =>
      isAr ? 'جاري التحقق من GitHub...' : 'Checking GitHub Releases...';
  String get updateAvailableTitle =>
      isAr ? 'يتوفر إصدار جديد!' : 'New Update Available!';
  String get currentVersionLabel => isAr ? 'الإصدار الحالي' : 'Current Version';
  String get latestVersionLabel => isAr ? 'الإصدار الجديد' : 'Latest Version';
  String get downloadUpdateApk =>
      isAr ? 'تحميل وتثبيت التحديث (APK)' : 'Download Update (APK)';
  String get later => isAr ? 'لاحقاً' : 'Later';
  String get upToDateMessage => isAr
      ? 'أنت تستخدم أحدث إصدار من التطبيق'
      : 'You are on the latest version';
  String get offlineUpdateMessage => isAr
      ? 'تعذر التحقق من التحديثات — تأكد من الاتصال بالإنترنت'
      : 'Could not check updates — verify internet connection';
}
