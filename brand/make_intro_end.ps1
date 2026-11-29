# 生成片头 / 片尾 mp4（需要 ffmpeg + Consolas 字体）
# 用法：把 4 张 png 和本脚本放在同一目录，运行 pwsh .\make_intro_end.ps1

$ErrorActionPreference = "Continue"
Set-Location $PSScriptRoot

# 片头 9:16：缓推 1.06 -> 1.00，淡入，标识淡入
$f1 = @'
[0:v]scale=1620:2880,zoompan=z='1.06-0.06*on/90':x='(iw-iw/zoom)/2':y='(ih-ih/zoom)/2':d=90:s=1080x1920:fps=30,drawtext=fontfile='C\:/Windows/Fonts/consola.ttf':text='YWGF88':fontcolor=0x9BFFD6:fontsize=24:x=w-tw-56:y=56:alpha='clip((t-0.8)/0.45,0,1)',fade=t=in:st=0:d=0.5,format=yuv420p
'@
Set-Content -LiteralPath "f_intro_916.txt" -Value $f1 -Encoding utf8NoBOM

# 片头 16:9
$f2 = @'
[0:v]scale=2880:1620,zoompan=z='1.06-0.06*on/90':x='(iw-iw/zoom)/2':y='(ih-ih/zoom)/2':d=90:s=1920x1080:fps=30,drawtext=fontfile='C\:/Windows/Fonts/consola.ttf':text='YWGF88':fontcolor=0x9BFFD6:fontsize=26:x=w-tw-64:y=64:alpha='clip((t-0.8)/0.45,0,1)',fade=t=in:st=0:d=0.5,format=yuv420p
'@
Set-Content -LiteralPath "f_intro_169.txt" -Value $f2 -Encoding utf8NoBOM

# 片尾 9:16：静止，淡入 + 结尾淡出
$f3 = @'
[0:v]scale=1080:1920,drawtext=fontfile='C\:/Windows/Fonts/consola.ttf':text='YWGF88':fontcolor=0x9BFFD6:fontsize=22:x=w-tw-56:y=56:alpha='clip((t-0.6)/0.4,0,1)',fade=t=in:st=0:d=0.4,fade=t=out:st=3.4:d=0.6,format=yuv420p
'@
Set-Content -LiteralPath "f_end_916.txt" -Value $f3 -Encoding utf8NoBOM

# 片尾 16:9
$f4 = @'
[0:v]scale=1920:1080,drawtext=fontfile='C\:/Windows/Fonts/consola.ttf':text='YWGF88':fontcolor=0x9BFFD6:fontsize=26:x=w-tw-64:y=64:alpha='clip((t-0.6)/0.4,0,1)',fade=t=in:st=0:d=0.4,fade=t=out:st=3.4:d=0.6,format=yuv420p
'@
Set-Content -LiteralPath "f_end_169.txt" -Value $f4 -Encoding utf8NoBOM

& ffmpeg -y -loop 1 -i "cover-9x16.png" -filter_complex_script "f_intro_916.txt" -t 3 -r 30 -c:v libx264 -crf 18 -pix_fmt yuv420p -an "片头-9x16.mp4" 2>&1 | Select-Object -Last 3
& ffmpeg -y -loop 1 -i "cover-16x9.png" -filter_complex_script "f_intro_169.txt" -t 3 -r 30 -c:v libx264 -crf 18 -pix_fmt yuv420p -an "片头-16x9.mp4" 2>&1 | Select-Object -Last 3
& ffmpeg -y -loop 1 -i "endcard-9x16.png" -filter_complex_script "f_end_916.txt" -t 4 -r 30 -c:v libx264 -crf 18 -pix_fmt yuv420p -an "片尾-9x16.mp4" 2>&1 | Select-Object -Last 3
& ffmpeg -y -loop 1 -i "endcard-16x9.png" -filter_complex_script "f_end_169.txt" -t 4 -r 30 -c:v libx264 -crf 18 -pix_fmt yuv420p -an "片尾-16x9.mp4" 2>&1 | Select-Object -Last 3

Get-ChildItem *.mp4 | Select-Object Name, Length
