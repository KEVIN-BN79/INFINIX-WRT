<div dir="rtl">

# 📦 نصب روی OpenWrt

‏[English](INSTALL.md) | فارسی · میکروتیک: [MIKROTIK.fa.md](MIKROTIK.fa.md)

روی OpenWrt 25.12 (x86_64، مدیر بستهٔ `apk`) تست شده است. به SSH روتر و اینترنت روی روتر نیاز دارید.

**سخت‌افزار:** ۱۲۸ مگابایت رم کار می‌کند (تست‌شده: دیمون ۵ مگابایت، xray ۲۹ مگابایت، حدود ۲۲ مگابایت آزاد)؛ با ۶۴ مگابایت هنگام بوت حافظه تمام شد. حدود ۱۱ مگابایت فلش برای بسته‌ها و ۳۰ تا ۸۰ مگابایت برای هر هسته (اگر فلش کوچک است از USB استفاده کنید). فعلاً فقط بستهٔ x86_64 منتشر شده.

## ۱. کپی بسته‌ها

دو فایل در پوشهٔ [`release/`](../release) هستند. با `SHA256SUMS` چک کنید و روی روتر کپی کنید:

<div dir="ltr">

```sh
sha256sum -c SHA256SUMS
scp infinixwrt-0.0.4-r1.apk luci-app-infinixwrt-0.0.4-r1.apk root@192.168.1.1:/tmp/
```

</div>

## 📦 ۲. نصب

روی روتر:

<div dir="ltr">

```sh
apk add --allow-untrusted /tmp/infinixwrt-0.0.4-r1.apk /tmp/luci-app-infinixwrt-0.0.4-r1.apk
/etc/init.d/infinixwrt enable
/etc/init.d/infinixwrt start
/etc/init.d/rpcd restart
```

</div>

‏`--allow-untrusted` لازم است چون بسته‌ها امضای پروژهٔ OpenWrt را ندارند. وابستگی‌ها (`kmod-nft-tproxy`، `ip-full`، `curl`) از مخزن OpenWrt نصب می‌شوند.

دوباره وارد LuCI شوید. **Services → INFINIX WRT** با شش تب ظاهر می‌شود.

## 🎯 ۳. اولین استفاده

1. تب **Core Update**: *Check* را بزنید و **Xray** (یا sing-box) را نصب کنید. هسته‌ها از ریلیز رسمی GitHub دانلود و با SHA-256 چک می‌شوند.
2. تب **Node List** یا **Node Subscribe**: لینک یا آدرس اشتراک اضافه کنید.
3. تب **Auto Switch** (بخش مدیر): برای تست و سوییچ نودها *Manual mode* و برای سوییچ خودکار *Automatic mode* را روشن کنید. هر دو پیش‌فرض خاموش‌اند.
4. ‏**Basic Settings**: **Start** را بزنید.

کیل‌سوییچ پیش‌فرض روشن است. اگر پروکسی قطع شود، دستگاه‌های LAN اینترنت را از دست می‌دهند و آدرس واقعی لو نمی‌رود. برای آزادکردن **Stop** را بزنید (یا اگر *Strict mode* را روشن کرده‌اید آن را خاموش کنید).

## فلش کوچک؟ هسته‌ها را روی USB ببرید

هر هسته ۳۰ تا ۸۰ مگابایت است. یک فلش را ext4 فرمت کنید، با اجازهٔ اجرا (نه vfat یا `noexec`) mount کنید و فایل `/etc/infinixwrt/config.json` را بسازید:

<div dir="ltr">

```json
{ "core_dir": "/mnt/usb/infinixwrt/cores" }
```

</div>

سپس `/etc/init.d/infinixwrt restart`. هسته‌های نصب‌شده خودکار منتقل نمی‌شوند؛ از تب Core Update دوباره نصب کنید.

## ‏⚙️ config.json (همهٔ کلیدها اختیاری)

| کلید | پیش‌فرض | معنی |
|---|---|---|
| `socket` | `/var/run/infinixwrt.sock` | سوکت کنترل، فقط root |
| `data_dir` | `/etc/infinixwrt` | نودها، تنظیمات، لاگ (کوچک، روی فلش) |
| `core_dir` | `<data_dir>/cores` | هسته‌های دانلودشده (مسیر مطلق تمیز) |
| `core` | `xray` | هسته‌ای که پروکسی با آن شروع می‌شود |
| `lan_ifaces` | `["br-lan"]` | اینترفیس‌هایی که ترافیکشان پروکسی می‌شود |
| `tproxy_port` / `dns_port` | 12345 / 5353 | پورت‌های هسته |

## پردازنده‌های دیگر (arm، mips، aarch64)

فقط بستهٔ x86_64 منتشر شده. برای پردازندهٔ دیگر هر دو بسته را با OpenWrt SDK همان هدف بسازید:

<div dir="ltr">

```sh
git clone <this repository> && cd INFINIX-WRT
ln -s $PWD/package/infinixwrt <sdk>/package/infinixwrt
ln -s $PWD/luci-app-infinixwrt <sdk>/package/luci-app-infinixwrt
cd <sdk>
./scripts/feeds update packages luci && ./scripts/feeds install golang luci-base
make package/golang/host/compile
make package/infinixwrt/compile package/luci-app-infinixwrt/compile
```

</div>

از یک چک‌اوت روی لینوکس بسازید تا دسترسی فایل‌ها حفظ شود. فایل‌های `.apk` در `bin/packages/<arch>/base/` ظاهر می‌شوند.

## 🔄 به‌روزرسانی و حذف

<div dir="ltr">

```sh
apk add --allow-untrusted /tmp/infinixwrt-<new>.apk /tmp/luci-app-infinixwrt-<new>.apk
apk del luci-app-infinixwrt infinixwrt
```

</div>

نودها و تنظیمات در `/etc/infinixwrt` هنگام به‌روزرسانی حفظ می‌شوند.

## 📦 نصب‌کنندهٔ یک‌دستوری روی سرور (کل سیستم‌عامل را عوض می‌کند)

برای یک سرور x86_64 تازهٔ Debian/Ubuntu (VPS)، فایل `install/infinix-wrt-install.sh` سرور را به OpenWrt تبدیل می‌کند، INFINIX WRT را نصب می‌کند و دامنه را با HTTPS (Let's Encrypt) تنظیم می‌کند.

🚨 **کل دیسک پاک می‌شود.** اول از سرور اسنپ‌شات بگیرید و رکورد A دامنه را به سرور بزنید.

<div dir="ltr">

```sh
curl -fsSLO https://raw.githubusercontent.com/KEVIN-BN79/INFINIX-WRT/main/install/infinix-wrt-install.sh
sudo bash infinix-wrt-install.sh --domain panel.example.com --email you@example.com --confirm-wipe /dev/vda
```

</div>

- ‏`--confirm-wipe` باید دقیقاً دیسک سیستمی باشد که اسکریپت تشخیص می‌دهد، وگرنه اجرا نمی‌شود.
- دانلودها چک می‌شوند: ایمیج OpenWrt با `sha256sums` رسمی و بسته‌های INFINIX با هش ثابت داخل اسکریپت.
- پورت‌های TCP 22، 80 و 443 باز می‌شوند (در `ufw`/`iptables` سیستم قبلی هم). فایروال شرکت هاستینگ هم باید آن‌ها را اجازه بدهد.
- ‏`/root/.ssh/authorized_keys` شما حفظ می‌شود و با وجود کلید، ورود SSH با رمز خاموش می‌شود. یک رمز تصادفی root برای پنل وب فقط یک بار چاپ می‌شود؛ ذخیره کنید.
- بعد از ریبوت حدود ۵ دقیقه صبر کنید. بار اول بسته‌ها نصب و گواهی گرفته می‌شود؛ تا موفقیت، پنل گواهی خودامضا دارد. سپس `https://دامنهٔ-شما`. پیشرفت: `/root/infinix-install.log`.
- محدودیت: دیسک root فقط ۲ گیگابایت است، فقط IPv4، روی ایمیج VM تست شده و هنوز روی VPS واقعی نه.

</div>
