Get-ChildItem -Path . -Recurse -Filter *.md  | Select-String -Pattern "https://kb.amnpardaz.com/2018/305/" | Select-Object Path, LineNumber
