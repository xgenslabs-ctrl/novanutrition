#!/bin/bash
# Builds a clean "netlify-site" folder (and zip) with only the files the live site needs.
# Drag the folder (or the zip) onto app.netlify.com/drop, or onto the site's Deploys page.
#
# Left OUT on purpose: NOTES.md, inspiration.md (internal), assets/images/source (2K originals),
# assets/logo/original, the matte logos (unused), this script.
set -e
cd "$(dirname "$0")"
rm -rf netlify-site netlify-site.zip
mkdir -p netlify-site

# pages, code and SEO files
cp index.html robots.txt sitemap.xml llms.txt netlify-site/
cp -R css js netlify-site/

# assets: logos used by the page and the 3D labels, icons, share image, product photos
mkdir -p netlify-site/assets/logo netlify-site/assets/images
cp assets/logo/nova-logo-chrome.png assets/logo/nova-logo-chrome-mark.png assets/logo/nova-logo-chrome-wordmark.png netlify-site/assets/logo/
cp assets/og-image.jpg assets/favicon-32.png assets/favicon-192.png assets/apple-touch-icon.png netlify-site/assets/
cp assets/images/*.webp assets/images/*.jpg netlify-site/assets/images/

# caching: code must refresh on every visit (file names have no version hash), images can be cached for a week
cat > netlify-site/_headers <<'H'
/assets/*
  Cache-Control: public, max-age=604800
/*.html
  Cache-Control: public, max-age=0, must-revalidate
/js/*
  Cache-Control: public, max-age=0, must-revalidate
/css/*
  Cache-Control: public, max-age=0, must-revalidate
H

# safety check: every asset path mentioned in the code must exist in the build
missing=0
for f in $(grep -ohE "assets/[A-Za-z0-9_./-]+\.(webp|jpg|png|svg)" index.html js/*.js css/*.css | sort -u); do
  [ -f "netlify-site/$f" ] || { echo "MISSING in build: $f"; missing=1; }
done
[ "$missing" = 0 ] || { echo "Build incomplete"; exit 1; }

(cd netlify-site && zip -qr ../netlify-site.zip .)
echo "Done: netlify-site/ ($(du -sh netlify-site | cut -f1)), netlify-site.zip ($(du -sh netlify-site.zip | cut -f1))"
