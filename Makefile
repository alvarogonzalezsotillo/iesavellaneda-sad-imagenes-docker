# Makefile para construir y publicar las imágenes de redes.
#
# Uso rápido:
#   make            # construye todas las imágenes
#   make publish    # inicia sesión en ghcr.io y publica todas las imágenes
#   make help       # muestra la ayuda

SHELL := /bin/bash
.DEFAULT_GOAL := help

# --- Configuración ---------------------------------------------------------

REGISTRY        ?= ghcr.io
DOCKER          ?= docker
GITHUB_REMOTE   ?= github
TAG             ?= latest

# Espacio de nombres dentro del registro: <propietario>/<repositorio>.
# Se deduce del remoto de git para no tener que escribirlo a mano.
IMAGE_NAMESPACE ?= $(shell { git remote get-url $(GITHUB_REMOTE) 2>/dev/null \
                               || git remote get-url origin 2>/dev/null; } \
                     | sed -E 's#^(ssh://git@github.com/|git@github.com:|https?://github.com/)##; s#\.git$$##' \
                     | tr '[:upper:]' '[:lower:]')

IMAGES := debian-redes mariadb-redes squid-redes

# $1 = nombre corto de la imagen
image_name = $(REGISTRY)/$(IMAGE_NAMESPACE)/$(1):$(TAG)
repo_url   = https://github.com/$(IMAGE_NAMESPACE)

# --- Objetivos -------------------------------------------------------------

.PHONY: help all images check-env build push publish login clean \
        $(addprefix build-,$(IMAGES))

help: ## Muestra esta ayuda
	@echo "Objetivos disponibles:"
	@grep -E '^[a-zA-Z0-9_-]+:.*?## ' $(MAKEFILE_LIST) \
	  | sort \
	  | awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-20s\033[0m %s\n", $$1, $$2}'

all: build ## Construye todas las imágenes (alias de build)

images: check-env ## Muestra los nombres completos de las imágenes
	@for image in $(IMAGES); do \
	  echo "$(call image_name,$$image)"; \
	done

check-env: ## Comprueba que se puede deducir el espacio de nombres
	@if [ -z "$(IMAGE_NAMESPACE)" ]; then \
	  echo "ERROR: no se pudo deducir <propietario>/<repositorio> del remoto '$(GITHUB_REMOTE)'." >&2; \
	  echo "       Añade el remoto o ejecuta, por ejemplo:" >&2; \
	  echo "       make IMAGE_NAMESPACE=mi-usuario/mi-repo ..." >&2; \
	  exit 1; \
	fi

build: check-env $(addprefix build-,$(IMAGES)) ## Construye todas las imágenes

$(addprefix build-,$(IMAGES)): build-%: check-env ## Construye una imagen concreta (build-<imagen>)
	$(DOCKER) build \
	  --pull \
	  --file $*/Dockerfile \
	  --tag $(call image_name,$*) \
	  --tag $*:$(TAG) \
	  --label org.opencontainers.image.title=$* \
	  --label org.opencontainers.image.version=$(TAG) \
	  --label org.opencontainers.image.source=$(repo_url) \
	  .

login: ## Autentica docker contra el registro usando la sesión de gh
	@command -v gh >/dev/null 2>&1 || { echo "ERROR: falta el comando gh." >&2; exit 1; }
	@gh auth status >/dev/null 2>&1 || { echo "ERROR: gh no está autenticado. Ejecuta 'gh auth login'." >&2; exit 1; }
	@set -euo pipefail; \
	GH_USER="$$(gh api user --jq .login)"; \
	gh auth token | $(DOCKER) login $(REGISTRY) --username "$$GH_USER" --password-stdin

push: build login ## Construye y publica todas las imágenes en el registro
	@set -euo pipefail; \
	for image in $(IMAGES); do \
	  echo ">> Publicando $(call image_name,$$image)"; \
	  $(DOCKER) push "$(call image_name,$$image)"; \
	done

publish: push ## Alias de push (construir + publicar)

clean: ## Elimina las imágenes locales construidas
	@for image in $(IMAGES); do \
	  $(DOCKER) image rm -f "$(call image_name,$$image)" "$$image:$(TAG)" 2>/dev/null || true; \
	done
