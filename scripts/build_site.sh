#!/usr/bin/env bash
# Build the GitHub Pages site into ./site exactly as CI does; with --serve, also preview it.
#   scripts/build_site.sh            build only (used by .github/workflows/pages.yml)
#   scripts/build_site.sh --serve    build, then serve on http://localhost:8000
set -euo pipefail
cd "$(dirname "$0")/.."
rm -rf site dist
python -m build --wheel
mkdir -p site
cp web/*.html site/
cp dist/*.whl site/
cp -r examples site/examples
# Results for the sample portfolios, so the dashboard shows before Python has loaded.
mkdir -p site/samples
for name in portfolio-review portfolio-review-premium; do
  python -m cardwise review "examples/$name.json" --json > "site/samples/$name.json"
done
wheel=$(basename dist/*.whl)
version=$(python -c "import cardwise; print(cardwise.__version__)")
printf '{"wheel": "%s", "version": "%s"}\n' "$wheel" "$version" > site/manifest.json
ls -la site
if [[ "${1:-}" == "--serve" ]]; then
  port="${PORT:-8000}"
  echo
  echo "Workbench: http://localhost:${port}/"
  echo "Ctrl-C to stop."
  python -m http.server "$port" --directory site
fi
