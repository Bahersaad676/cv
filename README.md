# موقع الـ CV بتاع باهر سعد

ده موقع بسيط (صفحة واحدة) فيه الـ CV بتاعك، ومتشغّل مجانًا على GitHub Pages.

- **لينك الموقع:** https://bahersaad676.github.io/cv/
- **لينك الريبو:** https://github.com/Bahersaad676/cv
- كل الموقع في ملف واحد: `index.html` (الكلام + الألوان جوّاه).

---

## 1) إزاي تعدّل الكلام

من أي متصفح، حتى من الموبايل:

1. افتح https://github.com/Bahersaad676/cv
2. دوس على ملف `index.html`
3. دوس على علامة القلم ✏️ (Edit this file) فوق على اليمين
4. عدّل الكلام اللي بين العلامات `>` و `<` بس. متلمسش العلامات نفسها ولا الكلام الإنجليزي اللي جوّه `class="..."`
5. تحت الصفحة: دوس الزرار الأخضر **Commit changes**
6. استنى دقيقة تقريبًا، وبعدين اعمل Refresh على لينك الموقع

**مثال:** عايز تغيّر الجملة اللي تحت اسمك:

```html
<p class="role">Civil Engineer &nbsp;|&nbsp; Materials &amp; Quality Control</p>
```

تغيّر اللي بين `>` و `<` وبس، وتسبّب `&amp;` زي ما هي (دي معناها علامة &).

## 2) إزاي تضيف مشروع جديد

1. افتح `index.html` واختار Edit
2. دور على كلمة `Projects`، هتلاقي تحتها بلوك شكله كده:

```html
<article class="entry">
  <div class="entry-head">
    <span class="entry-title">اسم المشروع</span>
    <span class="entry-date">2026</span>
  </div>
  <p class="entry-sub">السوفت وير أو نوع المشروع</p>
  <ul class="bullets">
    <li>أول حاجة عملتها في المشروع.</li>
    <li>تاني حاجة.</li>
  </ul>
</article>
```

3. انسخ البلوك ده كله (من `<article class="entry">` لحد `</article>`) والصقه تحت آخر مشروع موجود
4. غيّر الكلام
5. Commit changes

## 3) إزاي تغيّر الألوان

في أول `index.html` فيه قسم اسمه `:root` فيه الألوان:

```css
:root {
  --navy: #1b3a5c;      /* لون الاسم والعناوين */
  --accent: #0f7a6c;    /* لون التمييز والخط الأخضر */
  ...
}
```

غيّر الكود اللي بعد `:` (زي `#1b3a5c`) بلون تاني، وبس. تقدر تجيب أي كود لون من موقع زي colorhunt.co أو من Google: "color picker".

## 4) إعداد GitHub Pages (لو احتاجت تظبطه تاني)

1. افتح https://github.com/Bahersaad676/cv/settings/pages
2. تحت **Build and deployment** → **Source**: اختار **Deploy from a branch**
3. **Branch**: اختار `main` والفولدر `/ (root)` وبعدين **Save**
4. استنى دقيقة أو دقيقتين، وبعدين افتح https://bahersaad676.github.io/cv/

## 5) توصيل دومين baher-saad.me بالموقع

الدومين لسه عندك في Namecheap (من GitHub Student Pack). الترتيب مهم:

**الخطوة 1 — عند جيت هاب الأول:**
1. افتح https://github.com/Bahersaad676/cv/settings/pages
2. تحت **Custom domain** اكتب `baher-saad.me` ودوس **Save**
   (ده بيعمل ملف اسمه `CNAME` في الريبو أوتوماتيك، مفيش داعي تعمله بإيدك. لو حبيت تعمله بنفسك: Add file → Create new file → اسم الملف `CNAME` → اكتب جوّاه سطر واحد `baher-saad.me` → Commit)

**الخطوة 2 — عند Namecheap:**
1. ادخل namecheap.com → **Domain List** → جنب `baher-saad.me` دوس **Manage**
2. روح تاب **Advanced DNS**
3. في **Host Records**: امسح أي سجل نوعه `A` أو `CNAME` أو `URL Redirect` موجود على `@` أو `www` (دي بتبوّظ الدومين)
4. دوس **Add New Record** وضيف السجلات دي بالظبط:

| Type | Host | Value | TTL |
|---|---|---|---|
| A Record | @ | 185.199.108.153 | Automatic |
| A Record | @ | 185.199.109.153 | Automatic |
| A Record | @ | 185.199.110.153 | Automatic |
| A Record | @ | 185.199.111.153 | Automatic |
| CNAME Record | www | bahersaad676.github.io. | Automatic |

5. دوس علامة ✔️ (Save changes). الانتشار بياخد من نص ساعة لحد 24 ساعة

**الخطوة 3 — رجوع لجيت هاب:**
1. افتح نفس صفحة Pages: https://github.com/Bahersaad676/cv/settings/pages
2. لما **DNS check** يبقى ✅، علّم على **Enforce HTTPS** (ممكن ياخد لحد 24 ساعة لحد ما يظهر)
3. جرب تفتح `https://baher-saad.me` و `https://www.baher-saad.me`

**ملاحظات:**
- الأرقام دي (185.199.108.153 وغيرها) هي أرقام GitHub Pages الرسمية، متغيرةاش.
- لو حطيت الدومين، لينك `github.io` هيفضل شغال بس هيحوّلك للدومين.
- لو الدومين ظهر على Namecheap وفيه صفحة Parking، لازم تتمسح زي ما قلنا في الخطوة 2.3.
