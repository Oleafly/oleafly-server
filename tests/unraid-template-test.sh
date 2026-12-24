#!/bin/sh
set -u

here=$(cd "$(dirname "$0")" && pwd)
repo=$(cd "$here/.." && pwd)
workflow=$repo/.github/workflows/unraid-template.yml
work=$(mktemp -d)
FIX=$work/fix
export FIX
passed=0
failed=0
failures=
status=

if ! python3 -c 'import yaml' 2>/dev/null; then
	apt-get update -qq >/dev/null
	DEBIAN_FRONTEND=noninteractive apt-get install -y -qq python3-yaml >/dev/null 2>&1
fi

python3 - "$workflow" >"$work/check.sh" <<'PY' || {
import sys
import yaml

workflow = yaml.safe_load(open(sys.argv[1]))
for step in workflow["jobs"]["check"]["steps"]:
    if step.get("name") == "Compare the template with the settings in env.example":
        sys.stdout.write(step["run"])
        sys.exit(0)
sys.exit(1)
PY
	echo "the workflow has no 'Compare the template with the settings in env.example' step"
	exit 1
}

config() {
	printf '  <Config Name="%s" Target="%s" Default="" Mode="" Description="d" Type="Variable" Display="advanced" Required="false" Mask="false"/>\n' "$1" "$1"
}

template() {
	mkdir -p "$FIX/checkout/unraid"
	{
		printf '<?xml version="1.0"?>\n<Container version="2">\n  <Name>oleafly-server</Name>\n'
		printf '  <Config Name="Port" Target="8080" Default="8080" Mode="tcp" Description="d" Type="Port" Display="always" Required="true" Mask="false"/>\n'
		printf '  <Config Name="Data" Target="/data" Default="/mnt/user/appdata/oleafly-server" Mode="rw" Description="d" Type="Path" Display="always" Required="true" Mask="false"/>\n'
		for name in OLEAFLY_PUBLIC_URL OLEAFLY_BEHIND_PROXY "$@"; do
			config "$name"
		done
		printf '</Container>\n'
	} >"$FIX/checkout/unraid/oleafly-server.xml"
}

release() {
	tag=$1
	shift
	printf '%s\n' "$tag" >"$FIX/latest"
	mkdir -p "$FIX/assets/$tag"
	printf '%s\n' "$@" >"$FIX/assets/$tag/env.example"
}

begin() {
	scenario=$1
	scenario_failed=0
	rm -rf "$FIX"
	mkdir -p "$FIX"
	: >"$FIX/log"
}

run_check() {
	(cd "$FIX/checkout" && env PATH="$here/stubs:$PATH" FIX="$FIX" GH_TOKEN=token REPO=Oleafly/oleafly-server \
		GITHUB_STEP_SUMMARY="$FIX/summary" bash "$work/check.sh") >"$work/out" 2>&1
	status=$?
}

expect() {
	description=$1
	shift
	if ! "$@"; then
		scenario_failed=1
		printf '    expected: %s\n' "$description"
	fi
}

out_has() {
	grep -qF -- "$1" "$work/out"
}

finish() {
	if [ "$scenario_failed" = 0 ]; then
		passed=$((passed + 1))
		printf 'ok   %s\n' "$scenario"
	else
		failed=$((failed + 1))
		failures="$failures
  $scenario"
		printf 'FAIL %s\n' "$scenario"
		sed 's/^/    | /' "$work/out"
	fi
}

released_settings='OLEAFLY_DOMAIN=collab.example.org
OLEAFLY_SERVER_NAME=Example Lab
OLEAFLY_GITHUB_CLIENT_ID=
OLEAFLY_MAX_PROJECT_MB=200
# OLEAFLY_WEB_CONNECT_SRC=https://mirrors.oleafly.com
OLEAFLY_IPV6=
LITESTREAM_REGION='

begin "passes when the template has every setting of the latest release"
release server-v0.1.3 "$released_settings"
template OLEAFLY_SERVER_NAME OLEAFLY_GITHUB_CLIENT_ID OLEAFLY_MAX_PROJECT_MB
run_check
expect "exit 0, got $status" [ "$status" = 0 ]
expect "it reads the latest release's env.example" grep -qF 'gh release download server-v0.1.3 --repo Oleafly/oleafly-server' "$FIX/log"
expect "the summary names the release" grep -qF 'The template has every setting in env.example from server-v0.1.3.' "$FIX/summary"
finish

begin "fails when a release adds a setting the template doesn't have"
release server-v0.2.0 "$released_settings" 'OLEAFLY_NEW_LIMIT=10'
template OLEAFLY_SERVER_NAME OLEAFLY_GITHUB_CLIENT_ID OLEAFLY_MAX_PROJECT_MB
run_check
expect "a failure, got $status" [ "$status" != 0 ]
expect "the setting is named" out_has '::error file=unraid/oleafly-server.xml::server-v0.2.0 has OLEAFLY_NEW_LIMIT in env.example, but the template has no Config for it.'
finish

begin "fails when the template sets something the release doesn't have"
release server-v0.2.0 "$released_settings"
template OLEAFLY_SERVER_NAME OLEAFLY_GITHUB_CLIENT_ID OLEAFLY_MAX_PROJECT_MB OLEAFLY_OLD_LIMIT
run_check
expect "a failure, got $status" [ "$status" != 0 ]
expect "the setting is named" out_has "::error file=unraid/oleafly-server.xml::The template sets OLEAFLY_OLD_LIMIT, which server-v0.2.0 doesn't have in env.example."
finish

begin "reports a missing setting and an unknown one in the same run"
release server-v0.2.0 "$released_settings" 'OLEAFLY_NEW_LIMIT=10'
template OLEAFLY_SERVER_NAME OLEAFLY_GITHUB_CLIENT_ID OLEAFLY_MAX_PROJECT_MB OLEAFLY_OLD_LIMIT
run_check
expect "a failure, got $status" [ "$status" != 0 ]
expect "the new one is named" out_has 'OLEAFLY_NEW_LIMIT'
expect "the old one is named" out_has 'OLEAFLY_OLD_LIMIT'
finish

begin "fails on a template that isn't valid XML"
release server-v0.1.3 "$released_settings"
template OLEAFLY_SERVER_NAME OLEAFLY_GITHUB_CLIENT_ID OLEAFLY_MAX_PROJECT_MB
printf '<Config Name="Broken & bare"/>\n' >>"$FIX/checkout/unraid/oleafly-server.xml"
run_check
expect "a failure, got $status" [ "$status" != 0 ]
expect "it says so" out_has "::error file=unraid/oleafly-server.xml::unraid/oleafly-server.xml can't be read:"
finish

begin "fails on a Config without all nine attributes"
release server-v0.1.3 "$released_settings"
template OLEAFLY_SERVER_NAME OLEAFLY_GITHUB_CLIENT_ID OLEAFLY_MAX_PROJECT_MB
sed -i 's/ Mask="false"\/>/\/>/' "$FIX/checkout/unraid/oleafly-server.xml"
run_check
expect "a failure, got $status" [ "$status" != 0 ]
expect "the entry and attribute are named" out_has "'OLEAFLY_SERVER_NAME' has no Mask"
finish

begin "fails when the root element isn't a version 2 container"
release server-v0.1.3 "$released_settings"
template OLEAFLY_SERVER_NAME OLEAFLY_GITHUB_CLIENT_ID OLEAFLY_MAX_PROJECT_MB
sed -i 's/<Container version="2">/<Container>/' "$FIX/checkout/unraid/oleafly-server.xml"
run_check
expect "a failure, got $status" [ "$status" != 0 ]
expect "it says why" out_has 'the root element must be <Container version="2">'
finish

rm -rf "$work"
printf '\n%s passed, %s failed\n' "$passed" "$failed"
if [ "$failed" -gt 0 ]; then
	printf 'Failed:%s\n' "$failures"
	exit 1
fi
