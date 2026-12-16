#!/usr/bin/env bash
# Uploads wallpaper files to your Cloudflare R2 bucket.
# Usage: R2_BUCKET=my-bucket npm run upload                  uploads every wallpaper
#        R2_BUCKET=my-bucket npm run upload -- slug1 slug2   uploads only those wallpapers
# First run: npx wrangler login
set -euo pipefail
: "${R2_BUCKET:?Set R2_BUCKET, e.g. R2_BUCKET=wowall-media npm run upload}"
cd public
if [ "$#" -gt 0 ]; then
  dirs=()
  for s in "$@"; do
    [ -d "wallpapers/$s" ] || { echo "No folder public/wallpapers/$s (run npm run process first)"; exit 1; }
    dirs+=("wallpapers/$s")
  done
else
  dirs=(wallpapers)
fi
find "${dirs[@]}" -type f | while read -r f; do
  case "$f" in
    *.jpg) type="image/jpeg" ;;
    *.webp) type="image/webp" ;;
    *) continue ;;
  esac
  echo "Uploading $f"
  npx wrangler r2 object put "$R2_BUCKET/$f" --file "$f" --content-type "$type" --remote
done
echo "Done."
