#!/bin/bash

rm -rf out/ 1>/dev/null 2>/dev/null
mkdir -p out/conf/
touch out/conf/.keep # They ignore empty dirs...

for file in ../../personal/books/*; do
    if [ ! -d "$file" ] && [[ "$file" =~ \.(epub|pdf|md|txt)$ ]]; then
        file_name="${file##*/}"
        echo "Processing file: $file_name"
        file_no_ext="${file_name%.*}"
        ext="${file_name##*.}"
        file_no_ext=$(echo -n $file_no_ext | python3 -c "import sys; from unidecode import unidecode; print(unidecode(sys.stdin.read().strip()))")
        file_no_ext="${file_no_ext// /_}" # Remove spaces to be sure
        if [[ "$ext" =~ ^(epub|pdf)$ ]]; then
            mutool convert -F text -o "out/$file_no_ext" "$file"
        elif [ "$ext" = "md" ]; then
            python3 -c '
import re, sys
text = open(sys.argv[1], "r", encoding="utf-8", errors="replace").read()
text = re.sub(r"```.*?```", " ", text, flags=re.S)
text = re.sub(r"!\[([^\]]*)\]\([^)]*\)", r"\1", text)
text = re.sub(r"\[([^\]]+)\]\([^)]*\)", r"\1", text)
text = re.sub(r"(?m)^#{1,6}\s+", "", text)
text = re.sub(r"(?m)^>\s*", "", text)
text = re.sub(r"(?m)^[-*_]{3,}\s*$", " ", text)
text = re.sub(r"`([^`]+)`", r"\1", text)
text = re.sub(r"\*{1,3}([^*]+)\*{1,3}", r"\1", text)
text = re.sub(r"_{1,3}([^_]+)_{1,3}", r"\1", text)
print(text)
' "$file" > "out/$file_no_ext"
        else
            cp "$file" "out/$file_no_ext"
        fi
        sed -i ':a;N;$!ba;s/\n/ /g;s/ \+/ /g' "out/$file_no_ext"
        cat "out/$file_no_ext" | python3 -c "import sys; from unidecode import unidecode; print(unidecode(sys.stdin.read().strip()))" > "out/tmp"
        mv "out/tmp" "out/$file_no_ext"
    fi
done

rm -rf ../fs/littlefs/book 1>/dev/null 2>/dev/null
mv out/ ../fs/littlefs/book/