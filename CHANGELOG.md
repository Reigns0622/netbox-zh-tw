# Changelog

All notable changes to this translation pack are documented here.
The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to NetBox's release versioning where possible.

## [4.4.0] - 2026-04-30

### Added
- Initial public release of the Traditional Chinese (zh-Hant) translation pack for NetBox 4.4.x.
- `install.sh` script with backup, uninstall, and Docker-friendly file layout.
- Bilingual README (Traditional Chinese + English).

### Notes
- Translations generated from the upstream `zh` (Simplified Chinese) `django.po` using
  [OpenCC](https://github.com/BYVoid/OpenCC) profile `s2twp` (Simplified → Traditional Chinese,
  Taiwan vocabulary, with phrase conversion).
- Original Simplified-Chinese translator credits are preserved in `translations/zh/LC_MESSAGES/django.po`.
