#!/usr/bin/env bash
set -e
script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
source <(sed '/#Script starts to execute stuff from this point/,$d' "${script_dir}/airgeddon.sh")
debug_print() { :; }
test_dir=$(mktemp -d /tmp/ag-test.XXXXXX)
trap 'rm -rf "$test_dir"' EXIT
system_tmpdir="$test_dir/"
AIRGEDDON_WINDOWS_HANDLING=xterm
(instance_setter; printf '%s\n' "$airgeddon_instance_name" > "$test_dir/instance1") &
(instance_setter; printf '%s\n' "$airgeddon_instance_name" > "$test_dir/instance2") &
wait
[ "$(cat "$test_dir/instance1")" != "$(cat "$test_dir/instance2")" ]
iptables_nftables=0
iptables_cmd=fake
fake-save() { printf 'original rules\n'; }
fake-restore() { cat > "$test_dir/restored"; }
save_iptables_nftables
[ "$(cat "$test_dir/$routing_tmp_file")" = 'original rules' ]
restore_iptables_nftables
[ "$(cat "$test_dir/restored")" = 'original rules' ]
fake-save() { printf 'partial'; return 1; }
if save_iptables_nftables; then exit 1; fi
[ "$(cat "$test_dir/$routing_tmp_file")" = 'original rules' ]
control_routing_status() { :; }
clean_initialize_iptables_nftables() { :; }
is_last_airgeddon_instance() { return 0; }
fake-restore() { return 1; }
if clean_routing_rules 2> /dev/null; then exit 1; fi
[ -f "$test_dir/$routing_tmp_file" ]
fake-restore() { cat > "$test_dir/restored"; }
clean_routing_rules
[ ! -e "$test_dir/$routing_tmp_file" ]
[ "$(cat "$test_dir/restored")" = 'original rules' ]
scriptfolder="$test_dir/"
language_strings_file=language.sh
language_strings_expected_version=12.10-1
urlscript_language_strings_file=ignored
printf 'old contents\n' > "$test_dir/language.sh"
download_shell_file() { printf 'if ! valid bash\n' > "$2"; return 1; }
if download_language_strings_file; then exit 1; fi
[ "$(cat "$test_dir/language.sh")" = 'old contents' ]
printf 'AIRGEDDON_AUTO_UPDATE=$(touch %s/owned)\n' "$test_dir" > "$test_dir/options"
rc_path="$test_dir/options"
unset AIRGEDDON_AUTO_UPDATE
ARRAY_ENV_VARS_ELEMENTS=(AIRGEDDON_AUTO_UPDATE)
ARRAY_ENV_BOOLEAN_VARS_ELEMENTS=(AIRGEDDON_AUTO_UPDATE)
ARRAY_ENV_NONBOOLEAN_VARS_ELEMENTS=()
declare -gA boolean_options_env_vars
boolean_options_env_vars[AIRGEDDON_AUTO_UPDATE,default_value]=false
AIRGEDDON_5GHZ_ENABLED=true
AIRGEDDON_6GHZ_ENABLED=false
env_vars_values_validation
[ ! -e "$test_dir/owned" ]
[ "$AIRGEDDON_AUTO_UPDATE" = false ]
# Check the certificate chain and private key, including non-RSA keys.
if command -v openssl > /dev/null 2>&1; then
    mkdir "$test_dir/certs"
    certs="$test_dir/certs/"
    [ "$(validate_certificates "$certs" '')" = 1 ]
    openssl req -x509 -newkey rsa:2048 -nodes -days 1 -subj '/CN=test CA' \
        -keyout "${certs}ca.key" -out "${certs}ca.pem" > /dev/null 2>&1
    openssl req -newkey rsa:2048 -nodes -subj '/CN=test server' \
        -keyout "${certs}server.key" -out "${certs}server.csr" > /dev/null 2>&1
    openssl x509 -req -in "${certs}server.csr" -CA "${certs}ca.pem" -CAkey "${certs}ca.key" \
        -CAcreateserial -days 1 -out "${certs}server.pem" > /dev/null 2>&1
    [ "$(validate_certificates "$certs" '')" = 0 ]
    openssl genpkey -algorithm RSA -pkeyopt rsa_keygen_bits:2048 -out "${certs}other.key" > /dev/null 2>&1
    cp "${certs}server.key" "${certs}original.key"
    cp "${certs}other.key" "${certs}server.key"
    [ "$(validate_certificates "$certs" '')" = 3 ]
    cp "${certs}original.key" "${certs}server.key"
    cp "${certs}ca.pem" "${certs}original-ca.pem"
    openssl req -x509 -new -key "${certs}other.key" -days 1 -subj '/CN=other CA' -out "${certs}ca.pem" > /dev/null 2>&1
    [ "$(validate_certificates "$certs" '')" = 2 ]
    cp "${certs}original-ca.pem" "${certs}ca.pem"
    openssl ecparam -name prime256v1 -genkey -noout -out "${certs}server.key"
    openssl req -new -key "${certs}server.key" -subj '/CN=EC server' -out "${certs}server.csr"
    openssl x509 -req -in "${certs}server.csr" -CA "${certs}ca.pem" -CAkey "${certs}ca.key" \
        -CAcreateserial -days 1 -out "${certs}server.pem" > /dev/null 2>&1
    [ "$(validate_certificates "$certs" '')" = 0 ]
fi
# Paths passed through command strings must remain single literal arguments.
language_strings() { :; }
aircrack-ng() { printf '%s\n' "$@" > "$test_dir/aircrack-args"; }
tmpdir="$test_dir/"
aircrack_pot_tmp=pot
bssid=AA:BB:CC:DD:EE:FF
colorize=""
enteredpath="\$(touch ${test_dir}/owned) capture.cap"
DICTIONARY="\$(touch ${test_dir}/owned) words.txt"
exec_aircrack_dictionary_attack
[ ! -e "$test_dir/owned" ]
grep -Fx -- "$enteredpath" "$test_dir/aircrack-args" > /dev/null
grep -Fx -- "$DICTIONARY" "$test_dir/aircrack-args" > /dev/null
hashcat() { printf '%s\n' "$@" > "$test_dir/hashcat-args"; }
hashcatenterpriseenteredpath="$enteredpath"
RULES="\$(touch ${test_dir}/owned) rules.txt"
hashcat_enterprise_cracking_plugin=5500
hashcat_cmd_fix=""
hashcat_pot_tmp=hash-pot
hashcat_output_file=hash-output
exec_hashcat_rulebased_attack enterprise > /dev/null
[ ! -e "$test_dir/owned" ]
grep -Fx -- "$hashcatenterpriseenteredpath" "$test_dir/hashcat-args" > /dev/null
grep -Fx -- "$DICTIONARY" "$test_dir/hashcat-args" > /dev/null
grep -Fx -- "$RULES" "$test_dir/hashcat-args" > /dev/null
# The updater must keep both installed files when either download fails.
printf 'original script\n' > "$test_dir/installed.sh"
printf 'original language\n' > "$test_dir/language.sh"
scriptname=installed.sh
urlscript_directlink=script
rewrite_script_with_custom_beef() { :; }
language_strings() { :; }
download_shell_file() {
    if [ "$1" = script ]; then
        printf 'language_strings_expected_version="new"\nfunction main() { :; }\n' > "$2"
        return 0
    fi
    printf 'partial' > "$2"
    return 1
}
download_last_version
[ "$(cat "$test_dir/installed.sh")" = 'original script' ]
[ "$(cat "$test_dir/language.sh")" = 'original language' ]
# A valid matching language file can be installed on its own.
download_shell_file() {
    printf 'function set_language_strings_version() {\n language_strings_version="12.10-1"\n}\nfunction initialize_language_strings() { :; }\n' > "$2"
}
download_language_strings_file
set_language_strings_version
[ "$language_strings_version" = '12.10-1' ]
# Successful updates install matching script and language files together.
download_shell_file() {
    if [ "$1" = script ]; then
        printf 'language_strings_expected_version="12.10-1"\nfunction main() { :; }\n' > "$2"
    else
        printf 'function set_language_strings_version() {\n language_strings_version="12.10-1"\n}\nfunction initialize_language_strings() { :; }\n' > "$2"
    fi
}
get_current_permanent_language() { current_permanent_language=ENGLISH; }
download_pins_database_file() { :; }
update_options_config_file() { :; }
download_options_config_file() { :; }
exec() { :; }
beef_custom_path=""
download_last_version
grep -q 'function main()' "$test_dir/installed.sh"
grep -q 'function initialize_language_strings()' "$test_dir/language.sh"
printf 'airgeddon isolated checks passed\n'
