[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

$url = "https://live.bilibili.com/888"

wsl -e bash -lic " /home/zizhengwu/git/ykdl/bin/ykdl $url -p /home/zizhengwu/bin/mpv"
