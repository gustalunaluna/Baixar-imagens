#!/usr/bin/env bash
# Envia ao IndexNow (Bing, Yandex e parceiros) as URLs do sitemap.xml.
# Rode depois de publicar. A chave fica em /a6bc609c753adebba2ecb7ca07eba440.txt na raiz do site.
# Uso:  bash scripts/indexnow.sh            (todas as URLs do sitemap)
#       bash scripts/indexnow.sh URL1 URL2  (so as URLs informadas)
set -uo pipefail
cd "$(dirname "$0")/.."
KEY="a6bc609c753adebba2ecb7ca07eba440"
HOST="www.lsconfex.com.br"
if [ "$#" -gt 0 ]; then
  urls=("$@")
else
  mapfile -t urls < <(grep -o '<loc>[^<]*</loc>' sitemap.xml | sed 's#</\?loc>##g')
fi
json=$(printf '"%s",' "${urls[@]}"); json="[${json%,}]"
code=$(curl -s -o /dev/null -w '%{http_code}' -X POST 'https://api.indexnow.org/IndexNow' \
  -H 'Content-Type: application/json; charset=utf-8' \
  -d "{\"host\":\"$HOST\",\"key\":\"$KEY\",\"keyLocation\":\"https://$HOST/$KEY.txt\",\"urlList\":$json}")
echo "IndexNow: HTTP $code para ${#urls[@]} URLs (200 ou 202 = aceito)"
