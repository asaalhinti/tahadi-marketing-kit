#!/bin/bash
# صيغة v2 (قرار المالك ٦ ديسمبر): سؤال oneq من الإطار الأول (0–6.8ث) + 2.2ث لعب حقيقي من raw/ مع «العبها ضد ربعك».
# الاستخدام (من مجلد kit بعد تعديل oneq.html):  bash make_v2.sh <out.mp4> [gameplay.mp4] [start_sec] [voice.mp3]
set -e
OUT=$1; GP=${2:-../raw/A-full-game.mp4}; SS=${3:-8.6}; VO=$4; A=audio
rm -rf /tmp/v2f && node render_oneq.mjs /tmp/v2f 6.8 >/dev/null
node render_overlay.mjs gp_overlay.html /tmp/v2_ov.png
ffmpeg -v error -y -framerate 30 -i /tmp/v2f/f%04d.jpg -c:v libx264 -crf 18 -pix_fmt yuv420p /tmp/v2_q.mp4
ffmpeg -v error -y -ss $SS -t 2.2 -i "$GP" -i /tmp/v2_ov.png -filter_complex "[0]scale=1350:-2,crop=1080:1920:135:200,fps=30,setsar=1[g];[g][1]overlay=0:0,format=yuv420p" -an -c:v libx264 -crf 18 /tmp/v2_g.mp4
ffmpeg -v error -y -i /tmp/v2_q.mp4 -i /tmp/v2_g.mp4 -filter_complex "[0][1]concat=n=2:v=1:a=0" -c:v libx264 -crf 18 -pix_fmt yuv420p /tmp/v2_v.mp4
# الصوت: موسيقى + تك كل ثانية 1–5 + دنق عند الكشف 6.0 + ووش عند اللعب 6.8 (+ صوت بشري اختياري من 0.2ث)
TICKS=""; for s in 1 2 3 4 5; do TICKS="$TICKS -i $A/sfx_tick.mp3"; done
VOIN=""; VOMIX=""; N=8
if [ -n "$VO" ]; then VOIN="-i $VO"; VOMIX="[8]adelay=200|200,volume=1.6[vo];"; N=9; fi
ffmpeg -v error -y -i /tmp/v2_v.mp4 -i $A/music_full.mp3 $TICKS -i $A/sfx_ding.mp3 $VOIN -i $A/sfx_whoosh.mp3 -filter_complex "\
[1]atrim=0:9,volume=$([ -n "$VO" ] && echo 0.25 || echo 0.5),afade=t=out:st=8.4:d=0.6[m];\
[2]adelay=1000|1000,volume=0.5[t1];[3]adelay=2000|2000,volume=0.5[t2];[4]adelay=3000|3000,volume=0.5[t3];[5]adelay=4000|4000,volume=0.5[t4];[6]adelay=5000|5000,volume=0.5[t5];\
[7]adelay=6000|6000,volume=0.8[d];$VOMIX[$((N))]adelay=6800|6800,volume=0.6[w];\
[m][t1][t2][t3][t4][t5][d]$([ -n "$VO" ] && echo "[vo]")[w]amix=inputs=$((N)):normalize=0,alimiter,loudnorm=I=-14[a]" \
-map 0:v -map "[a]" -c:v libx264 -crf 23 -pix_fmt yuv420p -c:a aac -b:a 160k -ar 48000 -t 9 "$OUT"
echo "done $OUT $(du -h "$OUT"|cut -f1)"
