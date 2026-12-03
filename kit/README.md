# عدّة فيديوهات «تحدي السرعة» (وكلاء التسويق والإنتاج)

التشغيل (حاوية فيها node و ffmpeg و google-chrome):
```
cd marketing/kit && npm i puppeteer-core @fontsource/ibm-plex-sans-arabic
cp ../raw/A-full-game.mp4 A.mp4   # أو B/C أو مقطع جديد
node render_promo.mjs A.json fA    # إطارات 30fps من promo.html
ffmpeg -framerate 30 -i fA/f%04d.jpg -c:v libx264 -crf 19 -pix_fmt yuv420p v.mp4
```
- إعداد كل فيديو في JSON: clip, clipStart, clipDur, hookEnd, endStart, duration, hook, badge, endLine, caps[[بداية,نهاية,نص]].
- الصوت: audio/ (music_full/daily/hour، vo_full/daily/hour، sfx_*). اخلط بـ ffmpeg مع sidechaincompress و loudnorm I=-14 (أمثلة في سجل التسويق).
- حجم رفع تيك توك من كروم ≤ 3.8MB: أعد الترميز crf 23.
- لا نص يولّده الذكاء الاصطناعي داخل الصورة؛ كل الكتابة من promo.html.

إضافات 1 ديسمبر (كلها اختيارية، والإعدادات القديمة تعمل كما هي):
- **قالب «العب مع اللاعب» (`D.json`)**: شاشة اللعب أكبر والتعليق فوقها. مفاتيح JSON الجديدة: `hookIn:0` (الخطاف ظاهر من أول إطار، وهو صورة الغلاف)، `hookOutBefore:true` (يختفي الخطاف قبل ظهور الجوال)، `brand:false`، `capTop` و`capSize`، `phone:{left,top,width,height}`، `videoTop` (يرفع المقطع داخل الشاشة ويقصّ أسفله).
- **مقطع D**: `raw/D-race-the-player.mp4` مباراة مباشرة، اللاعب يجاوب بعد 4 ثوانٍ. يُقصّ منه ترتيب المباراة بين الأسئلة قبل الرسم:
  `ffmpeg -i ../raw/D-race-the-player.mp4 -filter_complex "[0:v]trim=3.22:9.20,setpts=PTS-STARTPTS[a];[0:v]trim=10.82:17.00,setpts=PTS-STARTPTS[b];[0:v]trim=18.62:26.30,setpts=PTS-STARTPTS[c];[a][b][c]concat=n=3:v=1:a=0,fps=30[v]" -map "[v]" -c:v libx264 -crf 16 -g 1 -pix_fmt yuv420p D.mp4`
- **التثبيت داخل مجلد العدّة**: `npm i --prefix . --no-save puppeteer-core @fontsource/ibm-plex-sans-arabic` (بدون `--prefix` يثبّت npm في جذر المستودع ويعدّل `package.json` هناك).
- **متصفح آخر**: `CHROME=/path/to/chrome node render_promo.mjs …`. **رسم أسرع**: نطاق إطارات `node render_promo.mjs D.json fD 0 240` (عدة نسخ بالتوازي على نفس المجلد).
- **الصوت بدون تعليق صوتي** (موسيقى ومؤثرات فقط، كما في D): تُحدّ قمم المؤثرات قبل الخلط (`alimiter=limit=0.35`)، وتنخفض الموسيقى تحتها (`sidechaincompress`)، ثم `volume` حتى نحو ‎-14 LUFS‎ والقمة تحت ‎-1 dB‎.

