# Contenedores: solo si el binario existe.
if (( $+commands[docker] )); then
  alias d='docker'
  alias dc='docker compose'
fi
if (( $+commands[podman] )); then
  alias pod='podman'
fi
