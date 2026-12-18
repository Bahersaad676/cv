# موقع باهر سعد — لعبة إكس أو (XO)

الموقع دلوقتي **صفحة واحدة بس**: لعبة إكس أو أونلاين تلعبها مع صاحبك بكود غرفة أو بلينك.

- **لينك الموقع:** https://baher-saad.me
- **لينك الريبو:** https://github.com/Bahersaad676/cv
- اللعبة كلها في ملف واحد: `index.html` (الكلام + الألوان + الكود جوّاه).
- مجلد `xo/` فيه صفحة صغيرة بتحوّل أي لينك قديم (`baher-saad.me/xo/#الكود`) على الصفحة الرئيسية من غير ما كود الغرفة يضيع.
- الـ CV القديم اتشال خلاص من الموقع (ديسمبر ٢٠٢٦)، بس تاريخ الملفات في الريبو لسه موجود لو احتجته.

---

## 1) إزاي تعدّل كلام اللعبة

من أي متصفح، حتى من الموبايل:

1. افتح https://github.com/Bahersaad676/cv
2. دوس على ملف `index.html`
3. دوس على علامة القلم ✏️ (Edit this file) فوق على اليمين
4. عدّل الكلام اللي بين العلامات `>` و `<` بس. متلمسش العلامات نفسها ولا الكلام الإنجليزي اللي جوّه `class="..."`
5. تحت الصفحة: دوس الزرار الأخضر **Commit changes**
6. استنى دقيقة تقريبًا، وبعدين اعمل Refresh على لينك الموقع

## 2) إزاي تغيّر الألوان

في أول `index.html` فيه قسم اسمه `:root` فيه الألوان:

```css
:root{
  --navy:#1b3a5c;    /* اللون الأساسي */
  --accent:#0f7a6c;  /* لون التمييز */
  ...
}
```

غيّر الكود اللي بعد `:` (زي `#1b3a5c`) بلون تاني. تقدر تجيب أي كود لون من colorhunt.co أو من Google: "color picker".

## 3) إعداد GitHub Pages (لو احتاجت تظبطه تاني)

1. افتح https://github.com/Bahersaad676/cv/settings/pages
2. **Build and deployment** → **Source**: **Deploy from a branch**
3. **Branch**: `main` والفولدر `/ (root)` وبعدين **Save**
4. استنى دقيقة أو دقيقتين، وبعدين افتح https://baher-saad.me

## 4) الدومين baher-saad.me

الدومين عندك في Namecheap (من GitHub Student Pack)، وملف `CNAME` في الريبو فيه `baher-saad.me`.

**عند جيت هاب:** https://github.com/Bahersaad676/cv/settings/pages → تحت **Custom domain** اكتب `baher-saad.me` → **Save**، وبعد ما الـ DNS check يبقى ✅ علّم على **Enforce HTTPS**.

**عند Namecheap:** namecheap.com → **Domain List** → **Manage** جنب `baher-saad.me` → تاب **Advanced DNS** → امسح أي سجل `A` أو `CNAME` أو `URL Redirect` على `@` أو `www`، وبعدين ضيف:

| Type | Host | Value | TTL |
|---|---|---|---|
| A Record | @ | 185.199.108.153 | Automatic |
| A Record | @ | 185.199.109.153 | Automatic |
| A Record | @ | 185.199.110.153 | Automatic |
| A Record | @ | 185.199.111.153 | Automatic |
| CNAME Record | www | bahersaad676.github.io. | Automatic |

الأرقام دي هي أرقام GitHub Pages الرسمية، متغيرةاش.
