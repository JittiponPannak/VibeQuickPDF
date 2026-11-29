import 'package:flutter/material.dart';

/// Global notifier for switching application language at runtime.
/// `null` represents system default locale.
final ValueNotifier<Locale?> appLocaleNotifier = ValueNotifier<Locale?>(null);

class AppLocalizations {
  final Locale locale;
  AppLocalizations(this.locale);

  static const LocalizationsDelegate<AppLocalizations> delegate =
      AppLocalizationsDelegate();

  static const List<Locale> supportedLocales = [
    Locale('th'),
    Locale('en'),
  ];

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations) ??
        AppLocalizations(const Locale('th'));
  }

  bool get isThai => locale.languageCode == 'th';

  // Common / App
  String get appTitle => 'VibeQuickPDF';
  String get refresh => isThai ? 'รีเฟรช' : 'Refresh';
  String get cancel => isThai ? 'ยกเลิก' : 'Cancel';
  String get delete => isThai ? 'ลบ' : 'Delete';
  String get clear => isThai ? 'ล้าง' : 'Clear';
  String get clearAll => isThai ? 'ล้างทั้งหมด' : 'Clear All';
  String get retry => isThai ? 'ลองใหม่' : 'Retry';
  String get share => isThai ? 'แชร์' : 'Share';
  String get shareWatermark =>
      isThai ? 'สร้างด้วย VibeQuickPDF' : 'Created with VibeQuickPDF';
  String get changeLanguage => isThai ? 'เปลี่ยนภาษา' : 'Change Language';
  String get languageThai => 'ภาษาไทย (Thai)';
  String get languageEnglish => 'English';
  String get languageSystem => isThai ? 'ตามระบบ' : 'System Default';
  String get themeLight =>
      isThai ? 'เปลี่ยนเป็นโหมดสว่าง' : 'Switch to Light Mode';
  String get themeDark => isThai ? 'เปลี่ยนเป็นโหมดมืด' : 'Switch to Dark Mode';
  String get themeSystem => isThai ? 'ตามระบบ' : 'System Default';
  String get simpleMode => isThai ? 'โหมดใช้งานง่าย' : 'Simple Mode';
  String get legacyUi => isThai ? 'ใช้หน้าตาแบบเดิม' : 'Legacy UI';
  String get switchedToLegacyUi =>
      isThai ? 'เปลี่ยนเป็นหน้าตาแบบเดิมแล้ว' : 'Switched to Legacy UI';
  String get switchedToModernUi =>
      isThai ? 'เปลี่ยนเป็นหน้าตาแบบใหม่แล้ว' : 'Switched to New Easy UI';
  String get github => 'GitHub';
  String get cannotOpenGithub =>
      isThai ? 'ไม่สามารถเปิดลิงก์ GitHub ได้' : 'Unable to open GitHub link';
  String get licenses => isThai ? 'สัญญาอนุญาต' : 'Licenses';
  String get openSourceLicenses =>
      isThai ? 'สัญญาอนุญาตโอเพนซอร์ส' : 'Open Source Licenses';
  String get searchDependencies => isThai
      ? 'ค้นหาไลบรารีหรือแพ็กเกจ...'
      : 'Search libraries or packages...';
  String get allLibraries => isThai ? 'ทั้งหมด' : 'All';
  String get directDependencies => isThai ? 'ไลบรารีหลัก' : 'Direct';
  String get directDependencyBadge => isThai ? 'ไลบรารีหลัก' : 'Direct';
  String librariesUsedCount(int count) => isThai
      ? 'ไลบรารีและแพ็กเกจที่ใช้งาน ($count)'
      : 'Libraries & Dependencies ($count)';
  String licenseEntriesCount(int count) => isThai
      ? '$count สัญญาอนุญาต'
      : (count == 1 ? '1 license' : '$count licenses');
  String get noMatchingLibraries => isThai
      ? 'ไม่พบไลบรารีที่ตรงกับการค้นหา'
      : 'No matching libraries found';
  String get noLicensesAvailable =>
      isThai ? 'ไม่พบข้อมูลสัญญาอนุญาต' : 'No license information available';
  String get failedToLoadLicenses => isThai
      ? 'ไม่สามารถโหลดข้อมูลสัญญาอนุญาตได้'
      : 'Failed to load licenses';
  String get appLicenseSummary => isThai
      ? 'เผยแพร่ภายใต้สัญญาอนุญาต MIT'
      : 'Released under the MIT License';

  // Home Screen
  String get emptyPdfListMessage => isThai
      ? 'ยังไม่มี PDF ที่สร้างขึ้น\nแตะที่ปุ่มด้านล่างเพื่อสร้างใหม่!'
      : 'No PDFs created yet\nTap the button below to create one!';
  String get startCreatingSection =>
      isThai ? 'เริ่มสร้างเอกสารใหม่' : 'Start Creating';
  String get takePhotoTileSubtitle =>
      isThai ? 'เปิดกล้องถ่ายเอกสาร' : 'Open camera to scan';
  String get pickPhotosTileSubtitle =>
      isThai ? 'เลือกรูปภาพจากเครื่อง' : 'Choose from gallery';
  String get importPdfShort => isThai ? 'นำเข้า PDF' : 'Import PDF';
  String get simpleCreatePdfSubtitle => isThai
      ? 'เลือกรูปภาพแล้วแปลงเป็น PDF ทันที'
      : 'Pick photos to convert & save directly';
  String yourDocumentsCount(int count) =>
      isThai ? 'เอกสารของคุณ ($count)' : 'Your Documents ($count)';
  String get emptyModernTitle =>
      isThai ? 'ยังไม่มีเอกสารที่บันทึกไว้' : 'No documents saved yet';
  String get emptyModernHint => isThai
      ? 'แตะ "ถ่ายรูป" หรือ "เลือกจากคลัง" ด้านบนเพื่อเริ่มสร้าง'
      : 'Tap "Camera" or "Gallery" above to start creating';
  String get emptyModernSimpleHint => isThai
      ? 'แตะปุ่มด้านบนเพื่อเลือกรูปภาพและสร้าง PDF ทันที'
      : 'Tap the button above to pick images and save a PDF';
  String get openFile => isThai ? 'เปิดดู' : 'Open';
  String get createPdf => isThai ? 'สร้าง PDF' : 'Create PDF';
  String get createZip => isThai ? 'สร้าง ZIP' : 'Create ZIP';
  String get simpleCreatePdf =>
      isThai ? 'เลือกรูปภาพเป็น PDF' : 'Select Images to PDF';
  String get importPdfFromFile =>
      isThai ? 'นำเข้า PDF จากไฟล์' : 'Import PDF From File';
  String get importedBadge => isThai ? 'นำเข้า' : 'Imported';
  String get pdfImportedSuccess =>
      isThai ? 'นำเข้าไฟล์ PDF เข้าสู่รายการแล้ว' : 'PDF imported to list';
  String get pdfAlreadyRegistered => isThai
      ? 'ไฟล์ PDF นี้อยู่ในรายการแล้ว'
      : 'This PDF is already in the list';
  String get importPdfUnsupported => isThai
      ? 'ไม่รองรับการนำเข้าไฟล์ PDF บนแพลตฟอร์มนี้'
      : 'Importing PDF files is not supported on this platform';
  String cannotImportPdf(dynamic e) =>
      isThai ? 'ไม่สามารถนำเข้าไฟล์ PDF ได้: $e' : 'Unable to import PDF: $e';
  String get deletePdfTitle => isThai ? 'ลบ PDF' : 'Delete PDF';
  String deletePdfConfirm(String name) => isThai
      ? 'คุณแน่ใจหรือไม่ว่าต้องการลบ $name?'
      : 'Are you sure you want to delete $name?';
  String get deleteImportedPdfTitle =>
      isThai ? 'จัดการ PDF ที่นำเข้า' : 'Remove Imported PDF';
  String deleteImportedPdfConfirm(String name) => isThai
      ? 'คุณต้องการนำ "$name" ออกจากรายการเท่านั้น หรือลบไฟล์ออกจากเครื่องด้วย?'
      : 'Do you want to remove "$name" from the list only, or also delete the file from your device?';
  String get removeFromListOnly =>
      isThai ? 'นำออกจากรายการ' : 'Remove from List';
  String get deleteFileFromDevice =>
      isThai ? 'ลบไฟล์ออกจากเครื่อง' : 'Delete File';
  String get cannotDeleteFile => isThai
      ? 'ไม่สามารถลบไฟล์ต้นฉบับได้ (อาจเป็นไฟล์แบบอ่านอย่างเดียว)'
      : 'Unable to delete the original file (it may be read-only)';
  String get shareFailedTitle => isThai ? 'การแชร์ไม่สำเร็จ' : 'Share Failed';
  String get shareFailedMessage => isThai
      ? 'ดูเหมือนว่าการแชร์จะไม่สมบูรณ์ คุณต้องการลองอีกครั้งหรือไม่?'
      : 'The share appears to be incomplete. Would you like to try again?';

  // Conversion Screen - Source Selection
  String get takePhoto => isThai ? 'ถ่ายรูป' : 'Camera';
  String get chooseFromGallery => isThai ? 'เลือกจากคลัง' : 'Gallery';
  String get addImagesTitle => isThai ? 'เพิ่มรูปภาพ' : 'Add Images';
  String get takePhotoOptionTitle =>
      isThai ? 'ถ่ายรูปด้วยกล้อง' : 'Take Photo with Camera';
  String get takePhotoOptionSubtitle =>
      isThai ? 'ถ่ายภาพเอกสารใหม่' : 'Capture a new document photo';
  String get galleryOptionTitle =>
      isThai ? 'เลือกจากคลังรูปภาพ' : 'Select from Gallery';
  String get galleryOptionSubtitle =>
      isThai ? 'เลือกภาพถ่ายหลายภาพพร้อมกัน' : 'Pick multiple photos at once';
  String get addPhotoTile => isThai ? 'เพิ่มรูป' : 'Add Photo';

  // Conversion Screen - Empty State Hub
  String get emptyStateHubTitle => isThai
      ? 'เพิ่มรูปภาพเพื่อเริ่มต้นสร้าง PDF'
      : 'Add images to start creating PDF';
  String get emptyStateHubSubtitle => isThai
      ? 'ถ่ายภาพเอกสารใหม่ หรือเลือกรูปภาพจากคลังรูปภาพของคุณ'
      : 'Capture new document photos or select images from your gallery';

  // Conversion Screen - Image Grid Header & Confirmations
  String selectedImagesCount(int count) =>
      isThai ? 'รูปภาพที่เลือก ($count)' : 'Selected Images ($count)';
  String get reorderHint => isThai
      ? 'กดค้างแล้วลากเพื่อจัดลำดับหน้า'
      : 'Press & drag to reorder pages';
  String pageNumber(int index) =>
      isThai ? 'หน้า $index' : 'Page $index';
  String get movePrevious => isThai ? 'ย้ายไปก่อนหน้า' : 'Move Previous';
  String get moveNext => isThai ? 'ย้ายไปถัดไป' : 'Move Next';
  String get moveToFirst => isThai ? 'ย้ายไปหน้าแรกสุด' : 'Move to First';
  String get moveToLast => isThai ? 'ย้ายไปหน้าท้ายสุด' : 'Move to Last';
  String get reorderOptionsTitle =>
      isThai ? 'จัดลำดับหน้า' : 'Reorder Page';
  String get clearAllConfirmTitle =>
      isThai ? 'ล้างรูปภาพทั้งหมด' : 'Clear All Images';
  String get clearAllConfirmMessage => isThai
      ? 'คุณแน่ใจหรือไม่ว่าต้องการลบรูปภาพทั้งหมดที่เลือกไว้?'
      : 'Are you sure you want to remove all selected images?';

  // Conversion Screen - Settings
  String get fileNameLabel => isThai ? 'ชื่อไฟล์ PDF' : 'PDF File Name';
  String get zipFileNameLabel => isThai ? 'ชื่อไฟล์ ZIP' : 'ZIP File Name';
  String get exportFormatLabel => isThai ? 'รูปแบบไฟล์ส่งออก' : 'Export Format';
  String get exportFormatPdf => 'PDF';
  String get exportFormatZip => 'ZIP';
  String get defaultFileName => isThai ? 'เอกสาร' : 'Document';
  String get mergeSingleTitle =>
      isThai ? 'รวมเป็น PDF ไฟล์เดียว' : 'Merge into single PDF';
  String mergeSingleSubtitle(int count) => count > 0
      ? (isThai
          ? 'รวมรูปภาพ $count รูปไว้ใน 1 ไฟล์ PDF เดียว'
          : 'Combine $count images into 1 PDF document')
      : (isThai
          ? 'รูปภาพทั้งหมดจะรวมอยู่ในไฟล์ PDF เดียว'
          : 'All images will be merged into a single PDF');
  String splitSubtitle(int count) => count > 0
      ? (isThai
          ? 'แยกสร้าง $count ไฟล์ PDF (1 ไฟล์ต่อ 1 รูปภาพ)'
          : 'Create $count separate PDF files (1 file per image)')
      : (isThai
          ? 'แต่ละรูปภาพจะถูกแยกเป็น PDF คนละไฟล์'
          : 'Each image will be saved as an individual PDF');
  String get mergeSingleZipTitle =>
      isThai ? 'รวมเป็น ZIP ไฟล์เดียว' : 'Merge into single ZIP';
  String mergeSingleZipSubtitle(int count) => count > 0
      ? (isThai
          ? 'รวมรูปภาพ $count รูปไว้ใน 1 ไฟล์ ZIP เดียว'
          : 'Combine $count images into 1 ZIP archive')
      : (isThai
          ? 'รูปภาพทั้งหมดจะรวมอยู่ในไฟล์ ZIP เดียว'
          : 'All images will be merged into a single ZIP');
  String splitZipSubtitle(int count) => count > 0
      ? (isThai
          ? 'แยกสร้าง $count ไฟล์ ZIP (1 ไฟล์ต่อ 1 รูปภาพ)'
          : 'Create $count separate ZIP files (1 file per image)')
      : (isThai
          ? 'แต่ละรูปภาพจะถูกแยกเป็น ZIP คนละไฟล์'
          : 'Each image will be saved as an individual ZIP');
  String get quickPdfTitle => 'Quick PDF';
  String get quickPdfSubtitle => isThai
      ? 'สร้างและแชร์ PDF ทันทีหลังจากเลือกรูปภาพ'
      : 'Automatically create and share PDF immediately after picking images';
  String get combineOneFile => isThai ? 'รวมเป็น 1 ไฟล์' : '1 Combined File';
  String get separateFiles => isThai ? 'แยกรูปละไฟล์' : 'Separate Files';
  String outputSummary(int count, String format, bool merged) {
    if (isThai) {
      return merged
          ? '$count รูป • รวม 1 ไฟล์ $format'
          : '$count รูป • แยก $count ไฟล์ $format';
    }
    final photoWord = count == 1 ? 'photo' : 'photos';
    if (merged) {
      return '$count $photoWord • 1 $format file';
    }
    final fileWord = count == 1 ? 'file' : 'files';
    return '$count $photoWord • $count $format $fileWord';
  }
  String get addMorePhotosTile => isThai ? 'เพิ่มรูปภาพ' : 'Add Photos';

  // Conversion Screen - Actions
  String get previewPdf => isThai ? 'ดูตัวอย่าง' : 'Preview';
  String get previewPdfTitle => isThai ? 'ดูตัวอย่าง PDF' : 'PDF Preview';
  String get previewTempNotice => isThai
      ? 'กำลังเปิดดูตัวอย่างไฟล์ชั่วคราว ไฟล์จะถูกลบเมื่อปิด'
      : 'Temporary preview active. File will be deleted when closed.';
  String get closePreview => isThai ? 'ปิดตัวอย่าง' : 'Close Preview';
  String get reopenPreview => isThai ? 'เปิดดูอีกครั้ง' : 'Re-open';
  String get previewClosedCleaned => isThai
      ? 'ปิดการดูตัวอย่างและลบไฟล์ชั่วคราวแล้ว'
      : 'Preview closed and temporary file deleted';
  String get saveToDisk => isThai ? 'บันทึกในเครื่อง' : 'Save to Device';
  String get generatingPdfWait => isThai
      ? 'กำลังสร้าง PDF กรุณารอสักครู่...'
      : 'Generating PDF, please wait...';
  String get generatingZipWait => isThai
      ? 'กำลังสร้าง ZIP กรุณารอสักครู่...'
      : 'Generating ZIP, please wait...';
  String get preparingPreviewWait => isThai
      ? 'กำลังเตรียมไฟล์ตัวอย่าง...'
      : 'Preparing preview...';

  // Shared Media Application Dialog
  String get sharedMediaTitle =>
      isThai ? 'ได้รับรูปภาพที่แชร์มา' : 'Shared Images Received';
  String sharedMediaQuestion(int count) => isThai
      ? 'ต้องการจัดการรูปภาพ $count รูปที่ได้รับอย่างไร?'
      : 'How would you like to handle the $count shared images?';
  String get appendCurrentList =>
      isThai ? 'เพิ่มต่อท้ายรายการเดิม' : 'Append to current list';
  String get appendCurrentListSubtitle => isThai
      ? 'เพิ่มรูปภาพต่อท้ายรายการรูปภาพเดิมที่มีอยู่'
      : 'Add these images to the end of the current list';
  String get createNewListFirst => isThai
      ? 'สร้างรายการใหม่ (แทรกเป็นรูปแรก)'
      : 'Create new list (insert as first element)';
  String get createNewListFirstSubtitle => isThai
      ? 'เริ่มรายการใหม่โดยวางรูปภาพนี้เป็นลำดับแรก'
      : 'Start a fresh list with these images as the first elements';
  String get quickPdfShareTitle =>
      isThai ? 'สร้างและแชร์ PDF ทันที (Quick PDF)' : 'Quick PDF & Share';
  String get quickPdfShareSubtitle => isThai
      ? 'แปลงเป็น PDF และเปิดหน้าต่างแชร์ทันทีโดยไม่ต้องเข้าหน้าแก้ไข'
      : 'Create and share PDF immediately without opening the editor';
  String get quickPdfSimpleSubtitle => isThai
      ? 'แปลงเป็น PDF และเปิดหน้าต่างแชร์ทันที'
      : 'Make a quick PDF and share immediately';
  String get convertAndSaveTitle =>
      isThai ? 'แปลงเป็น PDF และบันทึก' : 'Convert to PDF & Save';
  String get convertAndSaveSubtitle => isThai
      ? 'แปลงรูปภาพที่ได้รับเป็น PDF และบันทึกลงในเครื่อง'
      : 'Convert received images to PDF and save to device';
  String get replaceExisting => isThai ? 'แทนที่รูปเดิม' : 'Replace existing';
  String get appendToEnd => isThai ? 'เพิ่มต่อท้าย' : 'Append to list';

  // Messages & Snackbars
  String imagesAddedSuccess(int count) => isThai
      ? 'เพิ่มรูปภาพ $count รูปเรียบร้อยแล้ว'
      : 'Added $count images successfully';
  String imagesReplacedSuccess(int count) => isThai
      ? 'สร้างรายการใหม่ด้วย $count รูปภาพแล้ว'
      : 'Created new list with $count images';
  String get extractingArchive => isThai
      ? 'กำลังแตกไฟล์และดึงรูปภาพ...'
      : 'Extracting images from archive...';
  String get noImagesInArchive => isThai
      ? 'ไม่พบรูปภาพในไฟล์บีบอัด'
      : 'No images found in the archive';
  String cannotPickImages(dynamic e) =>
      isThai ? 'ไม่สามารถเลือกรูปภาพได้: $e' : 'Unable to select images: $e';
  String cannotOpenCamera(dynamic e) =>
      isThai ? 'ไม่สามารถเปิดกล้องได้: $e' : 'Unable to open camera: $e';
  String get selectAtLeastOneImage => isThai
      ? 'กรุณาเลือกรูปภาพอย่างน้อยหนึ่งรูป'
      : 'Please select at least one image';
  String get pdfCreatedSuccess =>
      isThai ? 'สร้าง PDF สำเร็จแล้ว!' : 'PDF created successfully!';
  String get zipCreatedSuccess =>
      isThai ? 'สร้าง ZIP สำเร็จแล้ว!' : 'ZIP created successfully!';
  String get pdfSharedSuccess =>
      isThai ? 'แชร์ PDF สำเร็จแล้ว!' : 'PDF shared successfully!';
  String get zipSharedSuccess =>
      isThai ? 'แชร์ ZIP สำเร็จแล้ว!' : 'ZIP shared successfully!';
  String cannotCreatePdf(dynamic e) =>
      isThai ? 'ไม่สามารถสร้าง PDF ได้: $e' : 'Failed to create PDF: $e';
  String cannotCreateZip(dynamic e) =>
      isThai ? 'ไม่สามารถสร้าง ZIP ได้: $e' : 'Failed to create ZIP: $e';
  String errorOccurred(dynamic e) =>
      isThai ? 'เกิดข้อผิดพลาด: $e' : 'An error occurred: $e';
}

class AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) =>
      ['th', 'en'].contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(AppLocalizationsDelegate old) => false;
}
