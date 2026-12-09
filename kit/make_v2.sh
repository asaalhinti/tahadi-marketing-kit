#!/bin/bash
# صيغة v2 (قرار المالك ٦ ديسمبر): سؤال oneq من الإطار الأول (0–6.8ث) + 2.6ث لعب حقيقي من raw/ داخل بطاقة اللعبة الكاملة (خلفية ثابتة + لقطة اللعب مصغّرة في الوسط + الاسم والأيقونة) — وضع الطوارئ ٩ ديسمبر.
# الاستخدام (من مجلد kit بعد تعديل oneq.html أو flash.html مع TPL=flash.html):  bash make_v2.sh <out.mp4> [gameplay.mp4] [start_sec] [voice.mp3]
set -e
OUT=$1; GP=${2:-../raw/A-full-game.mp4}; SS=${3:-8.6}; VO=$4; A=audio
rm -rf /tmp/v2f && node render_oneq.mjs /tmp/v2f 6.8 >/dev/null
node render_overlay.mjs gp_overlay.html /tmp/v2_ov.png
ffmpeg -v error -y -framerate 30 -i /tmp/v2f/f%04d.jpg -c:v libx264 -crf 18 -pix_fmt yuv420p /tmp/v2_q.mp4
ffmpeg -v error -y -ss $SS -t ${GPT:-2.6} -i "$GP" -loop 1 -t ${GPT:-2.6} -i /tmp/v2_ov.png -filter_complex "[0]scale=378:820,fps=30,setsar=1[g];[1]scale=1080:1920,fps=30,setsar=1[b];[b][g]overlay=351:440:shortest=1,format=yuv420p" -an -c:v libx264 -crf 18 /tmp/v2_g.mp4
ffmpeg -v error -y -i /tmp/v2_q.mp4 -i /tmp/v2_g.mp4 -filter_complex "[0][1]concat=n=2:v=1:a=0" -c:v libx264 -crf 18 -pix_fmt yuv420p /tmp/v2_v.mp4
# الصوت: موسيقى + تك (TICK_AT، افتراضي 1..5) + دنق عند الكشف 6.0 + ووش عند اللعب 6.8 (+ صوت بشري اختياري من 0.2ث)
# قالب «ركّز»: TPL=flash.html TICK_AT="0.9 3.4 4.27 5.13" bash make_v2.sh ...
TICK_AT=${TICK_AT:-"1 2 3 4 5"}
IN=""; F=""; L=""; i=2
for s in $TICK_AT; do ms=$(awk "BEGIN{print int($s*1000)}"); IN="$IN -i $A/sfx_tick.mp3"; F="$F[$i]adelay=$ms|$ms,volume=0.5[t$i];"; L="$L[t$i]"; i=$((i+1)); done
IN="$IN -i $A/sfx_ding.mp3"; F="$F[$i]adelay=6000|6000,volume=0.8[d];"; L="$L[d]"; i=$((i+1))
if [ -n "$VO" ]; then IN="$IN -i $VO"; F="$F[$i]adelay=200|200,volume=1.6[vo];"; L="$L[vo]"; i=$((i+1)); MV=0.25; else MV=0.5; fi
IN="$IN -i $A/sfx_whoosh.mp3"; F="$F[$i]adelay=6800|6800,volume=0.6[w];"; L="$L[w]"; i=$((i+1))
ffmpeg -v error -y -i /tmp/v2_v.mp4 -i $A/music_full.mp3 $IN -filter_complex "[1]atrim=0:9.4,volume=$MV,afade=t=out:st=8.8:d=0.6[m];$F[m]${L}amix=inputs=$((i-1)):normalize=0,alimiter,loudnorm=I=-14[a]" \
-map 0:v -map "[a]" -c:v libx264 -crf 23 -pix_fmt yuv420p -c:a aac -b:a 160k -ar 48000 -t 9.4 "$OUT"
echo "done $OUT $(du -h "$OUT"|cut -f1)"
