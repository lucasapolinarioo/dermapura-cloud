#!/bin/sh
set -eu

LABEL="${INSTANCE_LABEL:-$(hostname)}"
SAFE_LABEL="$(printf '%s' "$LABEL" | sed 's/[\\/&"]/\\&/g')"

if [ -f /usr/share/nginx/html/index.html ]; then
  sed -i "s|const INSTANCE_LABEL = \"[^\"]*\";|const INSTANCE_LABEL = \"${SAFE_LABEL}\";|g" /usr/share/nginx/html/index.html
fi

exec "$@"
