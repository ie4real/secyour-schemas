#!/usr/bin/env bash
# Every type in README's table must have a JSON schema + JSON-LD context whose
# $metadata.type / title / context key all agree, and whose context URL points
# at the sibling .jsonld. Fails on the first mismatch.
set -euo pipefail
cd "$(dirname "$0")/.."
status=0
for f in Vehicle PurchaseReceipt ProfileIdentity ProfileContact ProfileContact-v2 ProfileWork ProfileWork-v2 ProfileSocial ProfileGovernmentIds VerifiedHuman VerifiedHuman-v2 Passport DrivingLicence ProofOfAddress; do
  t="${f%-v2}"  # a second version keeps the type name; only the file name and context URL change
  j="schemas/$f.json"; l="schemas/$f.jsonld"
  [ -f "$j" ] && [ -f "$l" ] || { echo "MISSING $f"; status=1; continue; }
  python3 - "$t" "$j" "$l" "$f" <<'PY' || status=1
import json, sys
t, j, l, f = sys.argv[1:]
s = json.load(open(j)); c = json.load(open(l))
assert s["$metadata"]["type"] == t and s["title"] == t, f"{t}: type/title mismatch"
assert s["$metadata"]["uris"]["jsonLdContext"].endswith(f"/schemas/{f}.jsonld"), f"{f}: context url"
ctx = c["@context"][0][t]["@context"]
props = s["properties"]["credentialSubject"]["properties"]
claims = {k for k in props if k != "id"}
assert claims == {k for k in ctx if not k.startswith("@") and k not in ("secyour-vocab", "xsd")}, f"{t}: claims differ between schema and context"
print(f"ok {f}: {sorted(claims)}")
PY
done
exit $status
