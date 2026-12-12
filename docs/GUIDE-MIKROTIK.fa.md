<div dir="rtl">

# 🧭 قدم‌به‌قدم: INFINIX WRT روی میکروتیک (آزمایشی)

‏[English](GUIDE-MIKROTIK.md) | فارسی · OpenWrt: [GUIDE-OPENWRT.fa.md](GUIDE-OPENWRT.fa.md) · ابزارها و لینک‌ها: [TOOLS.fa.md](TOOLS.fa.md)

## 📖 ۱. اول این را بخوانید

- این نسخه **کوچک‌تر و آزمایشی** است. **ترافیک وب (TCP 80 و 443)** شبکهٔ LAN را از Xray که داخل یک *کانتینر* RouterOS اجرا می‌شود عبور می‌دهد. روی میکروتیک **کیل‌سوییچ، کشور مستقیم و پنل وجود ندارد** (این‌ها فقط در OpenWrt هستند).
- فقط روی **RouterOS CHR 7.25.3 با x86_64** در ماشین مجازی تست شده. روی **سخت‌افزار واقعی میکروتیک تست نشده**. روترهای ARM به بستهٔ container نسخهٔ arm64 و ایمیج Xray برای arm64 نیاز دارند: تست‌نشده.
- نیاز: RouterOS نسخهٔ **7.x**، حدود **۲۵۰ مگابایت رم آزاد** و روتری که کانتینر را پشتیبانی کند (همهٔ مدل‌ها نه).
- تصویر کامل و محدودیت‌ها: [MIKROTIK.fa.md](MIKROTIK.fa.md).

نسخهٔ کامل را می‌خواهید؟ OpenWrt را روی یک PC کوچک x86 یا VM پشت میکروتیک بگذارید: [GUIDE-OPENWRT.fa.md](GUIDE-OPENWRT.fa.md).

## 🧭 ۲. قبل از شروع

1. اگر لازم است RouterOS را به 7.x ارتقا دهید (*System → Packages → Check for updates*).
2. **برای `admin` رمز بگذارید** (*System → Password*). روتر نو رمز ندارد.
3. از روتر نسخهٔ پشتیبان بگیرید. سریع: در Winbox *Files → Backup*، یا اسکریپت ما (پایین، «پشتیبان‌گیری»).
4. ‏[Winbox](https://mikrotik.com/download) را روی کامپیوتر نصب کنید ([طرز استفاده](TOOLS.fa.md#استفاده-از-winbox-میکروتیک)).
5. **اینترفیس LAN** (همان که دستگاه‌های شما استفاده می‌کنند، معمولاً `bridge` یا `ether2`) و **اینترفیس WAN** (اینترنت‌دار، معمولاً `ether1`) را در لیست *Interfaces* پیدا کنید و اسم‌ها را یادداشت کنید.

## 📦 ۳. نصب بستهٔ container

1. در *System → Resource* مقدار **Architecture** (`x86` یا `arm64`) و **Version** دقیق را ببینید.
2. بستهٔ مناسب را از میکروتیک دانلود کنید (اگر نسخهٔ شما فرق دارد عددش را عوض کنید):
‏   [container، x86](https://download.mikrotik.com/routeros/7.25.3/container-7.25.3.npk) ·
‏   [container، arm64](https://download.mikrotik.com/routeros/7.25.3/container-7.25.3-arm64.npk) ·
   نسخه‌ها و پردازنده‌های دیگر: [mikrotik.com/download](https://mikrotik.com/download) → *Extra packages*.
   **نسخهٔ بسته باید دقیقاً برابر نسخهٔ RouterOS شما باشد.**
3. در Winbox منوی *Files* را باز کنید و فایل `.npk` را داخل پنجره بکشید.
4. ‏*System → Reboot*. بعد از ریبوت در *System → Packages* باید **container** دیده شود.
5. ‏container mode را روشن کنید. در *New Terminal* بنویسید:

   ```
   /system/device-mode/update container=yes
   ```

   حالا RouterOS از شما می‌خواهد **ظرف ۵ دقیقه** با یک کار فیزیکی تأیید کنید: یک بار دکمهٔ reset/mode روتر را بزنید، یا **برق را قطع و وصل کنید** (روی ماشین مجازی: خاموش کنید و دوباره روشن کنید؛ ریبوت معمولی کافی نیست). بعد از آن `/system/device-mode/print` باید `container: yes` نشان بدهد. بیشتر: [راهنمای container میکروتیک](https://help.mikrotik.com/docs/spaces/ROS/pages/84901929/Container).

## ⚙️ ۴. نصب INFINIX

1. این دو فایل را روی کامپیوتر دانلود کنید (راست‌کلیک ← *Save link as*):
‏   [infinix-install.rsc](https://github.com/KEVIN-BN79/INFINIX-WRT/releases/latest/download/infinix-install.rsc) و [infinix-remove.rsc](https://github.com/KEVIN-BN79/INFINIX-WRT/releases/latest/download/infinix-remove.rsc)
   (همه‌چیز در [صفحهٔ ریلیز](https://github.com/KEVIN-BN79/INFINIX-WRT/releases/latest) هم هست).
2. ‏`infinix-install.rsc` را با Notepad باز کنید. بالای فایل دو اسم را با اسم‌های خودتان عوض کنید:

   ```
   :local lanIf "ether2"      # اینترفیس LAN شما
   :local wanIf "ether1"      # اینترفیس اینترنت شما
   ```

3. هر دو فایل را با Winbox آپلود کنید (*Files*، کشیدن و رها کردن).
4. در *New Terminal* اجرا کنید:

   ```
   /import infinix-install.rsc
   ```

   ایمیج Xray (حدود ۵۵ مگابایت) را از `ghcr.io` (رجیستری GitHub) می‌گیرد؛ اگر اینترنت شما آن را ببندد دانلود شکست می‌خورد و باید اتصال دیگری داشته باشید؛ ممکن است چند دقیقه طول بکشد. در پایان `INFINIX: done` چاپ می‌شود. اجرای دوباره بی‌خطر است.
5. چک کنید: منوی *Container* باید `xray` را **running** نشان بدهد.

## 🔑 ۵. نود خودتان را بگذارید

اسکریپت Xray را با خروجی **مستقیم** (بدون پروکسی) راه می‌اندازد که فقط ثابت می‌کند ریدایرکت کار می‌کند. برای استفاده از نود خودتان:

1. فایل `infinix/config.json` را باز کنید (*Files*، دابل‌کلیک یا دانلود، ویرایش، آپلود دوباره).
2. بخش `outbounds` را با نود خودتان عوض کنید. نمونه برای نود VLESS + TLS (مقدارها را از ارائه‌دهنده بگیرید):

   ```json
   "outbounds": [{
     "tag": "proxy", "protocol": "vless",
     "settings": {"vnext": [{"address": "node.example.com", "port": 443,
        "users": [{"id": "YOUR-UUID", "encryption": "none"}]}]},
     "streamSettings": {"network": "tcp", "security": "tls",
        "tlsSettings": {"serverName": "node.example.com"}}
   }]
   ```

   دو بخش `inbounds` را دست نزنید. بقیهٔ انواع نود در مستندات Xray است: [xtls.github.io](https://xtls.github.io/en/config/outbounds/).
3. کانتینر را ری‌استارت کنید: منوی *Container* → `xray` را انتخاب کنید ← *Stop* و بعد *Start*.
4. روی یک دستگاه LAN سایت «IP من چیست» را باز کنید: باید کشور نود را نشان دهد.

‏`config.json` اطلاعات محرمانهٔ نود شماست؛ آن را به کسی ندهید.

## 💾 ۶. پشتیبان‌گیری، نصب مجدد، حذف

**پشتیبان‌گیری روی کامپیوتر خودتان** (قبل از هر نصب مجدد). در ویندوز از *Git Bash* ([TOOLS.fa.md](TOOLS.fa.md)) استفاده کنید؛ اول [ix-backup.sh](https://github.com/KEVIN-BN79/INFINIX-WRT/releases/latest/download/ix-backup.sh) را دانلود کنید:

<div dir="ltr">

```sh
bash ix-backup.sh admin@192.168.88.1 ./my-backup
```

</div>

برای رمزنگاری بکاپ رمزی می‌پرسد (حفظش کنید) و بکاپ، تنظیمات خروجی‌گرفته‌شده و فایل‌های INFINIX را در پوشهٔ `my-backup` ذخیره می‌کند.

**نصب مجدد RouterOS:**
- *روتر میکروتیک:* از [Netinstall](https://help.mikrotik.com/docs/spaces/ROS/pages/24805390/Netinstall) استفاده کنید (از [mikrotik.com/download](https://mikrotik.com/download) → *Tools* دانلود کنید). بعد با `/import ix-export.rsc` یا `/system/backup/load` (همان مدل و نسخه) برگردانید و مرحله ۳ و ۴ را دوباره انجام دهید.
- *سرور اجاره‌ای (VPS) به‌عنوان RouterOS CHR:* [ix-reinstall-chr.sh](https://github.com/KEVIN-BN79/INFINIX-WRT/releases/latest/download/ix-reinstall-chr.sh) را دانلود کنید. **کل دیسک پاک می‌شود**: اول اسنپ‌شات بگیرید.

  ```sh
  lsblk                       # دیسک سیستم را پیدا کنید، مثلاً /dev/vda
  sudo bash ix-reinstall-chr.sh --confirm-wipe /dev/vda --restore my-backup/ix-export.rsc
  ```

  رمز `admin` که چاپ می‌شود را کپی کنید (فقط یک بار). CHR رایگان تا خرید لایسنس به ۱ مگابیت بر ثانیه محدود است.

**حذف INFINIX:** `infinix-remove.rsc` را آپلود کنید و `/import infinix-remove.rsc` را بزنید.

## 🛠️ مشکلات

| مشکل | کار |
|---|---|
| `container package is not installed` | مرحلهٔ ۳.۱ تا ۳.۴: نسخهٔ بسته باید با RouterOS یکی باشد. |
| `container mode is off` | مرحلهٔ ۳.۵: با قطع و وصل برق یا دکمه تأیید کنید. |
| دانلود ایمیج می‌ایستد / `extract layer failed` | رم یا فضا کافی نیست. ایمیج حدود ۲۵۰ مگابایت می‌خواهد. |
| سایت‌ها از LAN باز نمی‌شوند | اسم `lanIf` / `wanIf` را چک کنید و اینکه کانتینر *running* باشد. |
| فقط بعضی سایت‌ها از نود می‌روند | طراحی همین است: فقط TCP 80/443 با نام سایت قابل‌خواندن (بدون UDP/QUIC). |

</div>
