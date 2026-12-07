# Changelog

`tools/New-ChangelogEntry.ps1 -Version <x.y.z>` drafts each release's section: the converter and
PowerStig revisions and every role's STIG version.

## [0.1.0] - 2026-12-07

### Added

- The first release: 35 roles, one per STIG PowerStig carries that DISA has not sunset. The RHEL 9 and Oracle Linux 8 and 9 roles are partial; see the README.

### Generated from

- PowerStigConverter `7b9060d9e905345c2f53eabfd057d8cc0cd3b65e`
- PowerStig `4.30.0-PSGallery`

| Role | STIG | Version |
| --- | --- | --- |
| `server_2025_dc` | WindowsServer-2025-DC | V1R1 |
| `server_2025_ms` | WindowsServer-2025-MS | V1R1 |
| `server_2022_dc` | WindowsServer-2022-DC | V2R8 |
| `server_2022_ms` | WindowsServer-2022-MS | V2R8 |
| `server_2019_dc` | WindowsServer-2019-DC | V3R8 |
| `server_2019_ms` | WindowsServer-2019-MS | V3R8 |
| `server_2016_dc` | WindowsServer-2016-DC | V2R10 |
| `server_2016_ms` | WindowsServer-2016-MS | V2R10 |
| `client_11` | WindowsClient-11 | V2R7 |
| `defender` | WindowsDefender-All | V2R8 |
| `firewall` | WindowsFirewall-All | V2R2 |
| `dotnetframework_4` | DotNetFramework-4 | V2R8 |
| `iisserver_10_0` | IISServer-10.0 | V3R7 |
| `iissite_10_0` | IISSite-10.0 | V2R15 |
| `sqlserver_2016_instance` | SqlServer-2016-Instance | V3R6 |
| `sqlserver_2022_instance` | SqlServer-2022-Instance | V1R4 |
| `ms_edge` | MS-Edge | V2R5 |
| `google_chrome` | Google-Chrome | V2R11 |
| `firefox` | FireFox-All | V6R7 |
| `internetexplorer_11` | InternetExplorer-11 | V2R6 |
| `adobe_acrobatpro` | Adobe-AcrobatPro | V2R1 |
| `adobe_acrobatreader` | Adobe-AcrobatReader | V2R1 |
| `office_365proplus` | Office-365ProPlus | V3R5 |
| `office_system2016` | Office-System2016 | V2R5 |
| `office_access2016` | Office-Access2016 | V2R1 |
| `office_excel2016` | Office-Excel2016 | V2R2 |
| `office_onenote2016` | Office-OneNote2016 | V2R1 |
| `office_outlook2016` | Office-Outlook2016 | V2R4 |
| `office_powerpoint2016` | Office-PowerPoint2016 | V2R1 |
| `office_publisher2016` | Office-Publisher2016 | V2R1 |
| `office_skype2016` | Office-Skype2016 | V2R1 |
| `office_word2016` | Office-Word2016 | V2R1 |
| `rhel_9` | RHEL-9 | V2R8 |
| `oraclelinux_9` | OracleLinux-9 | V1R1 |
| `oraclelinux_8` | OracleLinux-8 | V2R4 |
