# رَفيق (Rafiq)

تطبيق SwiftUI (iOS 17+) يتصل بـ Gemini مباشرة بمفتاحك المحفوظ في Keychain.

## رفع المشروع وبناء الـ IPA
1. فك الضغط، وارفع كل المحتويات (ومنها مجلد `.github`) إلى فرع `main`:
   `git init -b main && git add -A && git commit -m "Rafiq" && git remote add origin https://github.com/khaled58/Rafiq.git && git push -u origin main`
2. يبدأ Build IPA تلقائياً، أو من Actions اختر Run workflow.
3. نزّل `Rafiq-unsigned.ipa` من Releases.
4. وقّعه بـ Sideloadly أو AltStore. الملف غير الموقّع لا يُثبَّت مباشرة على آيفون.

## توقيع اختياري
أضف في Settings ثم Secrets and variables ثم Actions:
`CERT_P12_BASE64` و`CERT_PASSWORD` و`PROVISION_PROFILE_BASE64` و`TEAM_ID` و`BUNDLE_ID`.
