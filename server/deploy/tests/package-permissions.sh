#!/usr/bin/env bash
# Comprueba el paquete publicado con el umask restrictivo utilizado en Actions.
set -euo pipefail
source_dir=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
fixture_dir=$(mktemp -d)
trap 'rm -rf -- "$fixture_dir"' EXIT
mkdir -p "$fixture_dir/repo/server/deploy" "$fixture_dir/bin"
cp "$source_dir"/{deploy.sh,remote.sh,Dockerfile.runtime,Caddyfile.snippet,zydrosync-backup.service,zydrosync-backup.timer} "$fixture_dir/repo/server/deploy/"
git -C "$fixture_dir/repo" init -q
git -C "$fixture_dir/repo" -c user.name=Fixture -c user.email=fixture@example.test commit --allow-empty -qm fixture
cat > "$fixture_dir/bin/dotnet" <<'MOCK'
#!/usr/bin/env bash
set -euo pipefail
while (($#)); do
  if [[ "$1" == -o ]]; then
    shift
    mkdir -p "$1/static"
    printf fixture > "$1/ZydroSync.Api.runtimeconfig.json"
    printf fixture > "$1/static/file.txt"
    printf fixture > "$1/appsettings.Development.json"
  fi
  shift
done
MOCK
cat > "$fixture_dir/bin/rsync" <<'MOCK'
#!/usr/bin/env bash
set -euo pipefail
source_path=${@: -2:1}
[[ $(stat -c '%a' "$source_path/app") == 755 ]]
[[ $(stat -c '%a' "$source_path/app/static") == 755 ]]
[[ $(stat -c '%a' "$source_path/app/ZydroSync.Api.runtimeconfig.json") == 644 ]]
[[ $(stat -c '%a' "$source_path/app/static/file.txt") == 644 ]]
[[ ! -e "$source_path/app/appsettings.Development.json" ]]
printf 'Permisos del paquete de publicación: correctos.\n'
MOCK
for tool in ssh curl; do
  printf '#!/usr/bin/env bash\nexit 0\n' > "$fixture_dir/bin/$tool"
done
chmod +x "$fixture_dir/bin/"*
touch "$fixture_dir/ssh-config"
(
  umask 077
  PATH="$fixture_dir/bin:$PATH" ZS_HOST=fixture ZS_SSH_CONFIG="$fixture_dir/ssh-config" \
    bash "$fixture_dir/repo/server/deploy/deploy.sh" --skip-tests --allow-dirty --existing-only
)
