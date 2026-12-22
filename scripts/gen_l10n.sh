#!/usr/bin/env bash
# Generate ARB → Dart, then strip deprecated flutter_localizations Global*
# delegates (MaterialApp wires material_ui delegates in lib/app/app.dart).
#
# pubspec keeps `generate: false` so `flutter run` / builds do not
# overwrite the patched generated files. `flutter gen-l10n` refuses to
# run with generate off, so enable it only for the generation step.
set -euo pipefail
cd "$(dirname "$0")/.."

restore_generate() {
  python3 - <<'PY'
from pathlib import Path
p = Path("pubspec.yaml")
t = p.read_text()
p.write_text(t.replace("generate: true", "generate: false"))
PY
}
trap restore_generate EXIT

python3 - <<'PY'
from pathlib import Path
p = Path("pubspec.yaml")
t = p.read_text()
assert "generate: false" in t, "expected generate: false in pubspec.yaml"
p.write_text(t.replace("generate: false", "generate: true"))
PY

flutter gen-l10n \
  --arb-dir=lib/l10n \
  --template-arb-file=app_en.arb \
  --output-localization-file=app_localizations.dart

restore_generate
trap - EXIT

python3 - <<'PY'
from pathlib import Path
import re

path = Path("lib/l10n/app_localizations.dart")
text = path.read_text()

# Drop Global* imports (only needed for the delegates list below).
# Newer gen-l10n emits material_ui + cupertino_ui alongside
# flutter_localizations; all three clash (ambiguous_import) and make the
# const delegates list non-constant.
text2 = text
for imp in (
    "flutter_localizations/flutter_localizations.dart",
    "material_ui/material_ui.dart",
    "cupertino_ui/cupertino_ui.dart",
):
    text2 = re.sub(
        r"\nimport 'package:" + re.escape(imp) + r"';",
        "",
        text2,
        count=1,
    )

# Keep only AppLocalizations.delegate — Global* come from material_ui in app.dart.
pattern = re.compile(
    r"static const List<LocalizationsDelegate<dynamic>> localizationsDelegates\s*=\s*"
    r"<LocalizationsDelegate<dynamic>>\[[\s\S]*?\];",
    re.M,
)
replacement = (
    "static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =\n"
    "      <LocalizationsDelegate<dynamic>>[\n"
    "        delegate,\n"
    "      ];"
)
text3, n = pattern.subn(replacement, text2, count=1)
if n != 1:
    raise SystemExit(f"delegates block not patched (matches={n})")

path.write_text(text3)
print("patched lib/l10n/app_localizations.dart (app-only delegate list)")
PY
