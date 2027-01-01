import re
import sys

# Convert a Markdown file to plain text so it can be read on the watch.
with open(sys.argv[1], "r", encoding="utf-8", errors="replace") as f:
    text = f.read()

# Remove fenced code blocks (``` ... ```)
text = re.sub(r"```.*?```", " ", text, flags=re.S)

# Replace images ![alt](url) with just their alt text
text = re.sub(r"!\[([^\]]*)\]\([^)]*\)", r"\1", text)

# Replace links [label](url) with just the link label
text = re.sub(r"\[([^\]]+)\]\([^)]*\)", r"\1", text)

# Strip heading markers (#, ##, ...) at the start of a line
text = re.sub(r"(?m)^#{1,6}\s+", "", text)

# Strip blockquote markers (>) at the start of a line
text = re.sub(r"(?m)^>\s*", "", text)

# Remove horizontal rules (---, ***, ___)
text = re.sub(r"(?m)^[-*_]{3,}\s*$", " ", text)

# Remove inline code backticks (`code` -> code)
text = re.sub(r"`([^`]+)`", r"\1", text)

# Remove bold/italic markers (*text*, **text**, _text_, __text__)
text = re.sub(r"\*{1,3}([^*]+)\*{1,3}", r"\1", text)
text = re.sub(r"_{1,3}([^_]+)_{1,3}", r"\1", text)

print(text)
