<p align="center">
  <img src="assets/icon.png" alt="ไอคอน VibeQuickPDF" width="96" />
</p>

<h1 align="center">VibeQuickPDF</h1>

<p align="center">
  <strong>แอปพลิเคชัน Android ที่เรียบง่ายและรวดเร็วสำหรับแปลงรูปภาพเป็นไฟล์ PDF พร้อมรองรับการแชร์ตรงจากแอปอื่น</strong>
</p>

<p align="center">
  <a href="README.md">English</a> | <strong>ภาษาไทย</strong>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/release-v1.5.0%20(Final)-blue" alt="เวอร์ชันสุดท้าย v1.5.0" />
  <img src="https://img.shields.io/badge/status-archived-lightgrey" alt="เก็บถาวรแล้ว" />
  <img src="https://img.shields.io/badge/framework-Flutter-02569B?logo=flutter" alt="Flutter" />
  <img src="https://img.shields.io/badge/license-MIT-green" alt="สัญญาอนุญาต" />
</p>

> [!IMPORTANT]
> **สถานะโปรเจกต์: เก็บถาวร (Archived) — เวอร์ชันสุดท้าย `v1.5.0`**
>
> เวอร์ชัน `v1.5.0` คือการปล่อยเวอร์ชันสุดท้ายก่อนเก็บถาวรโปรเจกต์ (อัปเดตจาก `v1.4.0`) โดยไม่มีแผนพัฒนาฟีเจอร์เพิ่มเติม แต่ซอร์สโค้ดยังคงเปิดให้ใช้งาน อ้างอิง Fork และบิลด์ใช้งานเองได้ตามปกติ

---

## ภาพรวม

**VibeQuickPDF** (`com.jittiponpannak.quick_vibe_pdf`) เป็นแอปพลิเคชัน Flutter สำหรับแปลงรูปภาพเป็นไฟล์ PDF อย่างรวดเร็ว พร้อมการแสดงตัวอย่างไฟล์ แตกไฟล์บีบอัด และรับไฟล์ที่แชร์มาจากแอปอื่นบน Android รองรับทั้งหน้าจอแบบ **Modern UI** และ **Legacy UI** พร้อม **Simple Mode** สำหรับการทำงานแบบเร่งด่วน โหมดสว่าง/มืด และรองรับสองภาษา (อังกฤษและไทย)

### ฟีเจอร์หลัก

- **สลับหน้าจอ Modern และ Legacy UI:** รองรับทั้งรูปแบบอินเทอร์เฟซใหม่ (`modern_home_view`, `modern_conversion_view`) และรูปแบบเดิม (`legacy_home_view`, `legacy_conversion_view`)
- **Simple Mode:** โหมดหน้าหลักแบบกระชับเพื่อเลือกและแปลงไฟล์ได้รวดเร็วขึ้น
- **จัดการไฟล์และไฟล์บีบอัด:** รองรับการลงทะเบียนไฟล์ แสดงตัวอย่าง และแตกไฟล์บีบอัดผ่าน `ArchiveService` และ `FileService`
- **รับไฟล์ที่แชร์จากแอปอื่น:** แสดงกล่องโต้ตอบ `SharedMediaDialog` เพื่อจัดการไฟล์ที่ส่งผ่าน Android Share Intent
- **เชื่อมต่อพื้นที่จัดเก็บข้อมูล Android แบบ Native:** จัดการสิทธิ์และการเข้าถึงไฟล์ผ่าน `MainActivity.kt` (ดูรายละเอียดที่ [คู่มือระบบจัดเก็บไฟล์ Android](docs/ANDROID_STORAGE.md))
- **รองรับ 2 ภาษา (EN / TH):** แปลข้อความภายในแอปครบถ้วนผ่าน `lib/l10n/app_localizations.dart`
- **สลับธีมและหน้าแสดงสัญญาอนุญาต:** ปุ่มเปลี่ยนโหมดสว่าง/มืด (`ThemeToggleButton`) และหน้าแสดง Open Source Licenses (`LicensesScreen`)

---

## ตัวอย่างหน้าจอ

| หน้าหลัก (Default) | โหมดกระชับ (Simple Mode) | หน้าแปลงไฟล์ (Conversion) |
| :---: | :---: | :---: |
| ![หน้าหลัก Default](assets/examples/home_default.png) | ![โหมด Simple](assets/examples/home_simple.png) | ![หน้าแปลงไฟล์](assets/examples/convert.png) |

---

## เอกสารประกอบโปรเจกต์

| เอกสาร | รายละเอียด |
| --- | --- |
| [README.md](README.md) | เอกสารหลักของโปรเจกต์ (ภาษาอังกฤษ) |
| [README.th.md](README.th.md) | เอกสารรองของโปรเจกต์ (ภาษาไทย) |
| [ARCHITECTURES.md](ARCHITECTURES.md) | สถาปัตยกรรมระบบ โครงสร้างหน้าจอ และการเชื่อมต่อแพลตฟอร์ม |
| [AGENTS.md](AGENTS.md) | คู่มือสำหรับ AI Coding Agents และผู้พัฒนาอัตโนมัติ |
| [CHANGELOG.md](CHANGELOG.md) | บันทึกการเปลี่ยนแปลงทั้งหมดจนถึงเวอร์ชัน `v1.5.0` |
| [docs/USER_GUIDE.md](docs/USER_GUIDE.md) | คู่มือการใช้งานสำหรับผู้ใช้ทั่วไป |
| [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) | บันทึกรายละเอียดสถาปัตยกรรมภายใน |
| [docs/ANDROID_STORAGE.md](docs/ANDROID_STORAGE.md) | การทำงานของ Android Scoped Storage และ Native Bridge |
| [docs/DEVELOPMENT.md](docs/DEVELOPMENT.md) | คู่มือการตั้งค่าและพัฒนาโปรเจกต์ |

---

## การติดตั้งและรันโปรเจกต์

### สิ่งที่ต้องมี

- Flutter SDK (ตรวจสอบเวอร์ชันที่กำหนดไว้ใน `pubspec.yaml`)
- Dart SDK (ติดตั้งมาพร้อมกับ Flutter)
- Android Studio / Android SDK สำหรับการบิลด์บน Android (แพลตฟอร์มหลัก)
- เครื่องมือของแพลตฟอร์มเป้าหมายเพิ่มเติม หากต้องการบิลด์สำหรับ Windows, macOS, Linux, iOS หรือ Web

### ขั้นตอนการติดตั้ง

```bash
# 1. โคลนโปรเจกต์
git clone [https://github.com/jittiponpannak/vibequickpdf.git](https://github.com/jittiponpannak/vibequickpdf.git)
cd vibequickpdf

# 2. ดาวน์โหลดแพ็กเกจทั้งหมด
flutter pub get

# 3. รันแอปพลิเคชัน
flutter run
```

### การบิลด์แอปพลิเคชัน

บน Windows สามารถเรียกใช้สคริปต์ที่เตรียมไว้ได้ทันที:

```bat
build.bat
```

หรือสั่งบิลด์ผ่าน Flutter CLI โดยตรง:

```bash
flutter build apk --release
```

---

## การทดสอบระบบ

โปรเจกต์มีชุดทดสอบ Unit Test และ Widget Test ครอบคลุมการแตกไฟล์บีบอัด ระบบลงทะเบียนไฟล์ การแสดงตัวอย่าง Simple Mode การสลับ UI และหน้า Licenses:

```bash
flutter analyze
flutter test
```

---

## โครงสร้างโปรเจกต์

```text
vibequickpdf/
├── android/               # โค้ด Native Android และ MainActivity.kt สำหรับจัดการไฟล์/Intent
├── assets/                # ไอคอนแอปและภาพตัวอย่างสำหรับ README
├── docs/                  # คู่มือผู้ใช้ เอกสาร Android Storage สถาปัตยกรรม และคู่มือพัฒนา
├── ios/ linux/ macos/     # โครงสร้างรันเนอร์ข้ามแพลตฟอร์มของ Flutter
├── windows/ web/          # โครงสร้างรันเนอร์สำหรับ Windows และ Web
├── lib/
│   ├── l10n/              # ระบบแปลภาษาอังกฤษและไทย
│   ├── models/            # โมเดลข้อมูล (pdf_file.dart)
│   ├── screens/           # หน้าจอ Home, Conversion และ Licenses
│   ├── services/          # บริการ PDF, File และ Archive
│   ├── theme/             # การตั้งค่าธีมสว่างและมืด
│   └── widgets/           # วิดเจ็ต Modern/Legacy UI, กล่องรับไฟล์แชร์ และปุ่มสลับธีม
├── test/                  # ชุดทดสอบจำนวน 9 ไฟล์
├── ARCHITECTURES.md       # เอกสารสถาปัตยกรรมระบบ
├── AGENTS.md              # คู่มือสำหรับ AI Agents
├── CHANGELOG.md           # ประวัติการอัปเดต (เวอร์ชันสุดท้าย v1.5.0)
├── README.md              # README ภาษาอังกฤษ (ค่าเริ่มต้น)
└── README.th.md           # README ภาษาไทย (ภาษารอง)
```

---

## สถานะการปล่อยเวอร์ชัน (`v1.5.0`)

- **เวอร์ชันสุดท้าย:** `v1.5.0` *(อัปเดตจาก `v1.4.0` ก่อนเก็บถาวรโปรเจกต์)*
- **รายละเอียดการเปลี่ยนแปลง:** ดูรายการทั้งหมดใน [CHANGELOG.md](CHANGELOG.md)

---

## การพัฒนาแบบ Vibe-Coding พร้อมการตรวจสอบโดยมนุษย์

| เวอร์ชัน | โมเดลที่ใช้ |
| :---: | :---: |
| v1.0.0 – v1.2.2 | Gemini 3.1 Pro |
| v1.3.0 – v1.3.2 | Gemini 3.8 Flash |
| v1.4.0 – v1.5.0 | Gemini 4 Hydrogen |

---

## สัญญาอนุญาต (License)

โปรเจกต์นี้เผยแพร่ภายใต้เงื่อนไขในไฟล์ [LICENSE](LICENSE)