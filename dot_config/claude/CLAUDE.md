## ファイルパスの取扱い

- ここはWSL環境です
- Windowsのパスが指定されることがあります。その場合、WSLのパスに変換してからファイル読み込みしてください (e.g: `C:\Users\nico\Pictures\image.png` -> `/mnt/c/Users/nico/Pictures/image.png`)

## ファイルの置き場所

- 作業ディレクトリの外(ホーム直下、Windows側など)に、無断でファイルを作成しない。読み込みは可

## Git Rule

- 指示がなければ、コミットメッセージは日本語のConventional Commitsで書き、本文に詳細を記載すること

## Tools

- クリップボードにコピーする場合、`clip`コマンド(e.g: `echo "foo" | clip`, `clip bar.txt`) を使用すること。`clip.exe`は利用禁止
- jq: JSONの解析は必ず`jq`を使うこと。Pythonの`json`モジュールや`python3 -c`でのJSON処理は使用禁止
- rg: grepやfindの代わりに`rg`を推奨
