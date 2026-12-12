#!/usr/bin/env bash
#
# Construye las imágenes de Docker del proyecto.
#
# Uso:
#   ./build.sh                              # todas las imágenes
#   ./build.sh debian-redes                 # solo una imagen
#   ./build.sh debian-redes squid-redes     # varias imágenes
#   ./build.sh --list                       # imágenes disponibles
#   ./build.sh --push                       # construye y sube al registro
#
# El script no hace login: debe estar hecho antes (por ejemplo, con
# "make login" o "docker login ghcr.io").
#
# Variables de entorno:
#   DOCKER           motor de contenedores (docker por defecto)
#   REGISTRY         registro de destino (ghcr.io por defecto)
#   IMAGE_NAMESPACE  <propietario>/<repositorio>; si no se indica, se deduce
#                    del remoto de git
#   GITHUB_REMOTE    remoto del que deducir el espacio de nombres (github)
#   TAG              etiqueta de las imágenes (latest por defecto)
#   PULL             1 para usar --pull (por defecto), 0 para no usarlo
#   PUSH             1 para subir las imágenes después de construirlas
#
# Ejemplos:
#   ./build.sh --tag 2026-12-04
#   DOCKER=podman ./build.sh --no-pull
#   ./build.sh --tag pruebas debian-redes
#   ./build.sh --push --tag 2026-12-04
#
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

IMAGES=(debian-redes mariadb-redes squid-redes)

DOCKER="${DOCKER:-docker}"
REGISTRY="${REGISTRY:-ghcr.io}"
GITHUB_REMOTE="${GITHUB_REMOTE:-github}"
TAG="${TAG:-latest}"
PULL="${PULL:-1}"
PUSH="${PUSH:-0}"
IMAGE_NAMESPACE="${IMAGE_NAMESPACE:-}"

usage() {
    cat <<'EOF'
Uso: ./build.sh [opciones] [imagen...]

Construye todas las imágenes o solo las indicadas.

Opciones:
  -t, --tag ETIQUETA       Etiqueta de las imágenes (por defecto: latest)
  -r, --registry REGISTRO  Registro de destino (por defecto: ghcr.io)
  -n, --namespace ESPACIO  <propietario>/<repositorio> en el registro
  -d, --docker COMANDO     Motor de contenedores (por defecto: docker)
      --no-pull            No pasar --pull a la construcción
      --push               Sube las imágenes después de construirlas
  -l, --list               Muestra las imágenes disponibles
  -h, --help               Muestra esta ayuda

El login en el registro debe estar hecho antes; este script no lo hace.

Variables de entorno equivalentes: DOCKER, REGISTRY, IMAGE_NAMESPACE,
GITHUB_REMOTE, TAG, PULL y PUSH.
EOF
}

selected=()

while (($# > 0)); do
    case "$1" in
        -h|--help)
            usage
            exit 0
            ;;
        -l|--list)
            printf '%s\n' "${IMAGES[@]}"
            exit 0
            ;;
        -t|--tag)
            [[ $# -ge 2 ]] || { echo "ERROR: falta la etiqueta." >&2; exit 2; }
            TAG="$2"
            shift 2
            ;;
        -r|--registry)
            [[ $# -ge 2 ]] || { echo "ERROR: falta el registro." >&2; exit 2; }
            REGISTRY="$2"
            shift 2
            ;;
        -n|--namespace)
            [[ $# -ge 2 ]] || { echo "ERROR: falta el espacio de nombres." >&2; exit 2; }
            IMAGE_NAMESPACE="$2"
            shift 2
            ;;
        -d|--docker)
            [[ $# -ge 2 ]] || { echo "ERROR: falta el comando del motor." >&2; exit 2; }
            DOCKER="$2"
            shift 2
            ;;
        --no-pull)
            PULL=0
            shift
            ;;
        --push)
            PUSH=1
            shift
            ;;
        --)
            shift
            selected+=("$@")
            break
            ;;
        -*)
            echo "ERROR: opción desconocida: $1" >&2
            usage >&2
            exit 2
            ;;
        *)
            selected+=("$1")
            shift
            ;;
    esac
done

if ((${#selected[@]} == 0)); then
    selected=("${IMAGES[@]}")
fi

for image in "${selected[@]}"; do
    found=0
    for known in "${IMAGES[@]}"; do
        if [[ $image == "$known" ]]; then
            found=1
            break
        fi
    done
    if ((!found)); then
        echo "ERROR: imagen desconocida: $image" >&2
        echo "Imágenes disponibles: ${IMAGES[*]}" >&2
        exit 2
    fi
done

if ! command -v "$DOCKER" >/dev/null 2>&1; then
    echo "ERROR: no se encontró el comando '$DOCKER'." >&2
    exit 1
fi

if [[ -z $IMAGE_NAMESPACE ]]; then
    remote_url="$(git remote get-url "$GITHUB_REMOTE" 2>/dev/null || git remote get-url origin 2>/dev/null || true)"
    IMAGE_NAMESPACE="$(printf '%s\n' "$remote_url" \
        | sed -E 's#^(ssh://git@github.com/|git@github.com:|https?://github.com/)##; s#\.git$##' \
        | tr '[:upper:]' '[:lower:]')"
fi

if [[ -z $IMAGE_NAMESPACE ]]; then
    echo "ERROR: no se pudo deducir <propietario>/<repositorio> del remoto de git." >&2
    echo "       Indícalo con --namespace o con IMAGE_NAMESPACE=..." >&2
    exit 1
fi

repo_url="https://github.com/${IMAGE_NAMESPACE}"

for image in "${selected[@]}"; do
    full_name="${REGISTRY}/${IMAGE_NAMESPACE}/${image}:${TAG}"
    local_name="${image}:${TAG}"

    build_args=(
        build
        --file "${image}/Dockerfile"
        --progress=plain
        --tag "$full_name"
        --tag "$local_name"
        --label "org.opencontainers.image.title=${image}"
        --label "org.opencontainers.image.version=${TAG}"
        --label "org.opencontainers.image.source=${repo_url}"
    )
    if [[ $PULL == 1 ]]; then
        build_args+=(--pull)
    fi

    echo ">> Construyendo ${image}"
    echo "   ${full_name}"
    "$DOCKER" "${build_args[@]}" .

    if [[ $PUSH == 1 ]]; then
        echo ">> Publicando ${full_name}"
        "$DOCKER" push "$full_name"
    fi
done

echo
if [[ $PUSH == 1 ]]; then
    echo "Imágenes construidas y publicadas:"
else
    echo "Imágenes construidas:"
fi
for image in "${selected[@]}"; do
    echo "  ${image}:${TAG}"
    echo "  ${REGISTRY}/${IMAGE_NAMESPACE}/${image}:${TAG}"
done
