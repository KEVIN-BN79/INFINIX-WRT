<div dir="rtl">

# ⬇️ ابزارهایی که ممکن است لازم داشته باشید (لینک دانلود)

‏[English](TOOLS.md) | فارسی

لازم نیست همه را داشته باشید. هر راهنما می‌گوید کدام ابزار را استفاده می‌کند.

| ابزار | کاربرد | دانلود |
|---|---|---|
| **کلاینت SSH** | تایپ دستور روی روتر یا سرور. ویندوز ۱۰/۱۱، مک و لینوکس از قبل دارند: *PowerShell* (ویندوز) یا *Terminal* را باز کنید و `ssh` بزنید. | ویندوز: [فعال‌کردن OpenSSH](https://learn.microsoft.com/windows-server/administration/openssh/openssh_install_firstuse) · یا [PuTTY](https://www.chiark.greenend.org.uk/~sgtatham/putty/latest.html) |
| **WinSCP** (اختیاری) | کشیدن و رها کردن فایل روی روتر یا سرور در ویندوز. لازم نیست؛ راهنماها به‌جایش از `wget` روی روتر استفاده می‌کنند. | [winscp.net](https://winscp.net/eng/download.php) |
| **Git for Windows** | *Git Bash* می‌دهد؛ فقط برای اجرای فایل‌های `.sh` (مثل `ix-backup.sh`) روی ویندوز لازم است. | [git-scm.com](https://git-scm.com/download/win) |
| **Rufus** و **7-Zip** | نوشتن ایمیج OpenWrt روی فلش در ویندوز (فقط اگر OpenWrt را روی یک PC نصب می‌کنید). | [Rufus](https://rufus.ie) · [7-Zip](https://www.7-zip.org/download.html) |
| **ایمیج‌های OpenWrt** | سیستم‌عامل، اگر دستگاهتان هنوز OpenWrt ندارد (PC با x86_64 یا ماشین مجازی). | [downloads.openwrt.org (x86/64)](https://downloads.openwrt.org/releases/25.12.6/targets/x86/64/) · [شروع سریع](https://openwrt.org/docs/guide-quick-start/start) |
| **Winbox** | برنامهٔ مدیریت خود میکروتیک (ویندوز). | [mikrotik.com/download](https://mikrotik.com/download) ← *WinBox* |
| **Netinstall** | نصب مجدد RouterOS روی روتر میکروتیک (ویندوز). | [mikrotik.com/download](https://mikrotik.com/download) ← *Tools* · [راهنما](https://help.mikrotik.com/docs/spaces/ROS/pages/24805390/Netinstall) |
| **بستهٔ RouterOS** | بستهٔ `container` برای میکروتیک (پردازندهٔ خود را انتخاب کنید: `x86` یا `arm64`). | [x86](https://download.mikrotik.com/routeros/7.25.3/container-7.25.3.npk) · [arm64](https://download.mikrotik.com/routeros/7.25.3/container-7.25.3-arm64.npk) |
| **ایمیج RouterOS CHR** | RouterOS به‌صورت ماشین مجازی یا ایمیج سرور. | [chr-7.25.3.img.zip](https://download.mikrotik.com/routeros/7.25.3/chr-7.25.3.img.zip) |

## استفاده از SSH (نسخهٔ ۳۰ ثانیه‌ای)

1. ‏*PowerShell* را باز کنید (ویندوز: کلید ویندوز را بزنید و `powershell` تایپ کنید).
2. بنویسید `ssh root@192.168.1.1` (آدرس روتر خودتان) و Enter بزنید. به سؤال اول جواب `yes` بدهید.
3. رمز را تایپ کنید. **هنگام تایپ چیزی نمایش داده نمی‌شود؛ طبیعی است.**
4. حالا روی روتر هستید. دستورها را با راست‌کلیک (PowerShell) یا `Ctrl+Shift+V` (ترمینال لینوکس) پیست کنید.
5. برای خروج `exit` بزنید.

در PuTTY: آدرس را در *Host Name* بنویسید، پورت 22، *Open* را بزنید و با `root` وارد شوید.

## 📡 استفاده از Git Bash (فقط برای اسکریپت بکاپ میکروتیک)

‏*Git for Windows* را نصب کنید، از منوی Start برنامهٔ *Git Bash* را باز کنید، به پوشهٔ فایل بروید (`cd /c/Users/you/Downloads`) و اجرا کنید: `bash ix-backup.sh admin@192.168.88.1 ./my-backup`.

## استفاده از Winbox (میکروتیک)

1. کامپیوتر را به یکی از پورت‌های LAN روتر وصل کنید. Winbox را باز کنید، تب *Neighbors* را بزنید، روتر را انتخاب کنید و *Connect* بزنید (کاربر `admin`، روی روتر نو رمز خالی است؛ **فوراً رمز بگذارید**: *System ← Password*).
2. **فایل‌ها:** منوی *Files*؛ فایل را از ویندوز به همین پنجره بکشید تا آپلود شود.
3. **دستورها:** منوی *New Terminal*؛ دستور را پیست کنید و Enter بزنید.

</div>
