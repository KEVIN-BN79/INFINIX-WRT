<div dir="rtl">

# 🧭 قدم‌به‌قدم: INFINIX WRT روی OpenWrt

‏[English](GUIDE-OPENWRT.md) | فارسی · میکروتیک: [GUIDE-MIKROTIK.fa.md](GUIDE-MIKROTIK.fa.md) · ابزارها و لینک‌ها: [TOOLS.fa.md](TOOLS.fa.md)

## 🤔 ۱. شما چه دارید؟

‏INFINIX WRT **روی OpenWrt** اجرا می‌شود. بسته‌ها فقط برای **x86_64** ساخته شده‌اند (PC یا مینی‌PC، ماشین مجازی یا سرور). حالت خود را پیدا کنید:

| وضعیت شما | بروید به |
|---|---|
| PC / مینی‌PC / ماشین مجازی که از قبل OpenWrt 25.12 دارد | [حالت A](#حالت-a-openwrt-از-قبل-نصب-است) |
| PC یا مینی‌PC با x86_64 که هنوز OpenWrt ندارد | [حالت B](#حالت-b-اول-openwrt-را-روی-pc-نصب-کنید) و بعد حالت A |
| سرور اجاره‌ای (VPS) و می‌خواهید همه‌چیز خودکار انجام شود | [حالت C](#حالت-c-vps-با-یک-دستور-کل-سیستم-را-عوض-می‌کند) |
| روتر خانگی معمولی (پردازندهٔ ARM یا MIPS) | هنوز منتشر نشده. بسته‌ها باید برای پردازندهٔ شما ساخته شوند: [INSTALL.fa.md](INSTALL.fa.md) |

لازم دارید: دستگاه، اینترنت روی آن، و یک کامپیوتر در همان شبکه ([کلاینت SSH](TOOLS.fa.md)).

## حالت A: OpenWrt از قبل نصب است

**1️⃣ ترمینال روتر را باز کنید.** روی کامپیوتر PowerShell (ویندوز) یا Terminal را باز کنید و بنویسید:

<div dir="ltr">

```sh
ssh root@192.168.1.1
```

</div>

(192.168.1.1 پیش‌فرض OpenWrt است؛ آدرس روتر خودتان را بگذارید.) اگر OpenWrt تازه است هنوز رمز ندارد: همین حالا `passwd` را بزنید و رمز بگذارید.

**2️⃣ اینترنت روتر را چک کنید:**

<div dir="ltr">

```sh
ping -c 2 downloads.openwrt.org
```

</div>

باید جواب ببینید. اگر نه، اول اینترنت روتر را درست کنید (در صفحهٔ وب: *Network → Interfaces*).

**3️⃣ دو بسته و فهرست هش را دانلود کنید** (لینک‌ها به آخرین ریلیز می‌روند):

<div dir="ltr">

```sh
cd /tmp
wget https://github.com/KEVIN-BN79/INFINIX-WRT/releases/latest/download/infinixwrt-0.0.4-r1.apk
wget https://github.com/KEVIN-BN79/INFINIX-WRT/releases/latest/download/luci-app-infinixwrt-0.0.4-r1.apk
wget https://github.com/KEVIN-BN79/INFINIX-WRT/releases/latest/download/SHA256SUMS
sha256sum -c SHA256SUMS --ignore-missing
```

</div>

دستور آخر باید برای هر دو فایل `OK` چاپ کند. اگر `FAILED` دید فایل‌ها را پاک کنید و دوباره دانلود کنید.

💡 **اگر `wget` گیر کرد یا timeout داد** (در بعضی اینترنت‌ها GitHub بسته یا کند است): روش B. روی کامپیوتر خودتان سه فایل را از [صفحهٔ ریلیز](https://github.com/KEVIN-BN79/INFINIX-WRT/releases/latest) دانلود کنید (با هر روشی که برایتان کار می‌کند) و بعد روی روتر کپی کنید. در PowerShell، داخل پوشه‌ای که فایل‌ها آنجاست:

<div dir="ltr">

```sh
scp -O infinixwrt-0.0.4-r1.apk luci-app-infinixwrt-0.0.4-r1.apk SHA256SUMS root@192.168.1.1:/tmp/
```

</div>

(یا با [WinSCP](TOOLS.fa.md) به پوشهٔ `/tmp` بکشید.) سپس از `cd /tmp` و خط `sha256sum` بالا ادامه دهید. اگر `wget` گفت HTTPS ندارد، اول `apk add ca-bundle` را بزنید.

**4️⃣ نصب:**

<div dir="ltr">

```sh
apk add --allow-untrusted ./infinixwrt-0.0.4-r1.apk ./luci-app-infinixwrt-0.0.4-r1.apk
/etc/init.d/infinixwrt enable
/etc/init.d/infinixwrt start
/etc/init.d/rpcd restart
```

</div>

‏`--allow-untrusted` لازم است چون بسته‌ها امضای پروژهٔ OpenWrt را ندارند (هش‌ها را در مرحلهٔ ۳ چک کردید). `apk` وابستگی‌ها (`kmod-nft-tproxy`، `ip-full`، `curl`) را خودش دانلود می‌کند.

**5️⃣ پنل را باز کنید.** در مرورگر بروید به `http://192.168.1.1` و با `root` وارد شوید (اگر از قبل وارد بودید، خارج و دوباره وارد شوید). منوی **Services → INFINIX WRT**. (زبان پنل: کادر *Language* بالا سمت راست: English، فارسی، 中文.)

**6️⃣ اولین استفاده** (تب‌ها از چپ به راست):

1. ‏**Core Update** → *Check* را بزنید ← **Xray** را نصب کنید. (هسته از ریلیز رسمی GitHub دانلود و بررسی می‌شود.)
2. ‏**Node List** یا **Node Subscribe** ← لینک `vless://`، `vmess://`، `trojan://` یا `ss://` یا آدرس اشتراک را پیست کنید.
3. ‏**Basic Settings** → **Start**. وضعیت باید *RUNNING* شود.
4. روی گوشی یا PC متصل به همین روتر یک سایت «IP من چیست» باز کنید: باید کشور نود را نشان بدهد.
5. اختیاری: تب **Auto Switch**: کشور مستقیم (ایران / چین مستقیم بروند)، *Kill switch* (پیش‌فرض روشن)، *Strict mode*. سوییچ خودکار و دستی **تا وقتی آنجا روشن نکنید خاموش‌اند**.

🛑 **کیل‌سوییچ پیش‌فرض روشن است.** اگر پروکسی قطع شود، دستگاه‌های پشت روتر اینترنت را از دست می‌دهند و آدرس واقعی لو نمی‌رود. برای برگشت اینترنت در *Basic Settings* **Stop** را بزنید.

## حالت B: اول OpenWrt را روی PC نصب کنید

1. ایمیج **`openwrt-25.12.6-x86-64-generic-ext4-combined.img.gz`** (PC با BIOS معمولی) یا فایلی که **`-efi`** در نامش دارد (PC با UEFI) را از [downloads.openwrt.org](https://downloads.openwrt.org/releases/25.12.6/targets/x86/64/) دانلود کنید.
2. فایل `.gz` را با [7-Zip](https://www.7-zip.org/download.html) باز کنید؛ یک فایل `.img` می‌گیرید.
3. با [Rufus](https://rufus.ie) روی فلش بنویسید (فایل `.img` را انتخاب کنید، حالت *DD Image*). **فلش پاک می‌شود.**
4. ‏PC را از فلش بوت کنید. OpenWrt از فلش اجرا می‌شود (یا روی دیسک PC کپی‌اش کنید: [راهنمای OpenWrt](https://openwrt.org/docs/guide-quick-start/start)).
5. اولین پورت شبکهٔ PC را به شبکه‌تان وصل کنید و به OpenWrt اینترنت بدهید؛ آدرس LAN آن 192.168.1.1 است. بعد حالت A.

## حالت C: VPS با یک دستور (کل سیستم را عوض می‌کند)

برای سرور اجاره‌ای Debian/Ubuntu (x86_64). اسکریپت سرور را به OpenWrt تبدیل می‌کند، INFINIX WRT را نصب می‌کند و برای دامنهٔ شما گواهی HTTPS می‌گیرد.

🚨 **کل دیسک سرور پاک می‌شود.** فقط روی سروری انجام دهید که می‌توانید از دست بدهید.

1. در پنل هاستینگ از سرور **اسنپ‌شات** (بکاپ) بگیرید.
2. در سایت ثبت دامنه یک **رکورد A** بسازید: `panel.example.com` ← آدرس IP سرور. چند دقیقه صبر کنید.
3. در فایروال پنل هاستینگ (security group) پورت‌های TCP **22، 80، 443** را باز کنید.
4. با SSH به سرور وصل شوید (`ssh root@SERVER-IP`) و اجرا کنید:

<div dir="ltr">

```sh
curl -fsSLO https://github.com/KEVIN-BN79/INFINIX-WRT/releases/latest/download/infinix-wrt-install.sh
lsblk                      # دیسک سیستم را پیدا کنید، مثلاً /dev/vda
sudo bash infinix-wrt-install.sh --domain panel.example.com --email you@example.com --confirm-wipe /dev/vda
```

</div>

5. **رمز root که چاپ می‌شود را کپی کنید** (فقط یک بار نمایش داده می‌شود). بعد از ۱۰ ثانیه سرور با OpenWrt ریبوت می‌شود.
6. حدود ۵ دقیقه صبر کنید (بسته‌ها نصب و گواهی گرفته می‌شود)، بعد `https://panel.example.com` را باز کنید و با `root` وارد شوید. پیشرفت در `/root/infinix-install.log` است (اگر کلید SSH داشتید با آن وارد شوید).

جزئیات و محدودیت‌ها: [INSTALL.fa.md](INSTALL.fa.md). روی ایمیج VM تست شده؛ نوشتن نهایی دیسک روی سرور واقعی تست نشده.

## 🛠️ مشکلات

| مشکل | کار |
|---|---|
| `apk` می‌گوید *UNTRUSTED signature* | `--allow-untrusted` را فراموش کرده‌اید. |
| `apk` وابستگی‌ها را دانلود نمی‌کند | روتر اینترنت یا DNS درست ندارد: `ping downloads.openwrt.org`. |
| منوی **INFINIX WRT** نیست | `/etc/init.d/rpcd restart`، خروج و ورود، و Ctrl+F5 در مرورگر. |
| در پنل *Daemon unreachable* | `/etc/init.d/infinixwrt restart`؛ `logread \| grep infinix` را ببینید. |
| دانلود هسته شکست می‌خورد | فلش روتر کم است: از USB استفاده کنید، [INSTALL.fa.md](INSTALL.fa.md). |
| بعد از قطع پروکسی اینترنت نیست | این همان کیل‌سوییچ است. *Basic Settings → Stop* یا *Strict mode* را خاموش کنید. |
| رم کمتر از ۱۲۸ مگابایت | جا نمی‌شود: در تست ما ۶۴ مگابایت حافظه کم آورد. |

## 🔄 به‌روزرسانی و حذف

<div dir="ltr">

```sh
apk del luci-app-infinixwrt infinixwrt          # حذف (نودهای شما در /etc/infinixwrt می‌مانند)
```

</div>

برای به‌روزرسانی مرحله ۳ و ۴ را با فایل‌های جدید [ریلیزها](https://github.com/KEVIN-BN79/INFINIX-WRT/releases) تکرار کنید.

</div>
