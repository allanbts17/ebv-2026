#!/usr/bin/env bash
# Inventario de las ramas de corrección frente a main (nunca qa/audit). Solo lee; no cambia ramas ni archivos.
# Uso: ramas.sh [base]   (por defecto: main)
set -u
base=${1:-main}
git rev-parse -q --verify "$base^{commit}" >/dev/null || { echo "No existe la base $base"; exit 1; }

# El nombre solo propone candidatas; el contenido decide (ver SKILL.md, paso 2).
tipo() {
  local n=${1,,}
  case $n in main|master|head|origin|qa/audit|integrar-qa) echo omitir; return ;; esac
  [[ $n =~ ^(feat|feature|exp|docs?|chore|release)[/_-] ]] && { echo otra; return; }
  [[ $n =~ (^|[/_-])(qa|(hot|bug)?fix(es|ed)?|bugs?|issues?|hallazgos?|arregl[a-z]*|corr[ei][a-z]*|repar[a-z]*|solucion[a-z]*|[hml][0-9]{2})([/_-]|$) ]] \
    && echo candidata || echo otra
}

refs=(); otras=()
anotar() { case $(tipo "$1") in candidata) refs+=("$2") ;; otra) otras+=("$2") ;; esac; }
while read -r r; do anotar "${r#origin/}" "$r"; done \
  < <(git for-each-ref --format='%(refname:short)' refs/remotes/origin)

# Ramas locales sin subir, o con commits que faltan en GitHub.
while read -r r; do
  if ! git rev-parse -q --verify "origin/$r" >/dev/null; then
    anotar "$r" "$r"
    [ "$(tipo "$r")" = candidata ] && echo "AVISO: $r solo existe en este equipo"
  elif [ "$(tipo "$r")" = candidata ] && [ "$(git rev-list --count "origin/$r..$r")" -gt 0 ]; then
    echo "AVISO: $r tiene commits locales sin subir"
  fi
done < <(git for-each-ref --format='%(refname:short)' refs/heads)

echo "Base: $base $(git rev-parse --short "$base") · origin/main $(git rev-parse --short origin/main)"
echo "Ramas candidatas a corrección: ${#refs[@]}"

for r in "${refs[@]}"; do
  echo; echo "=== $r"
  if git merge-base --is-ancestor "$r" "$base"; then echo "YA INTEGRADA: $base la contiene"; continue; fi
  mb=$(git merge-base "$base" "$r") || { echo "SIN HISTORIAL COMÚN con $base"; continue; }
  echo "Nace de $(git log -1 --format='%h (%ad)' --date=short "$mb") · $base avanzó $(git rev-list --count "$mb..$base") commits · último cambio $(git log -1 --format=%ar "$r")"
  for o in "${refs[@]}"; do
    [ "$o" = "$r" ] && continue
    git merge-base --is-ancestor "$o" "$r" && echo "Contiene a: $o"
  done
  echo "Commits (- = mismo cambio ya en $base; los merges no se listan aquí):"
  git cherry -v "$base" "$r" | sed 's/^/  /'
  m=$(git log --merges --format='  %h %s' "$base..$r"); [ -n "$m" ] && { echo "Merges:"; echo "$m"; }
  salida=$(git merge-tree --write-tree --name-only --no-messages "$base" "$r"); estado=$?
  case $estado in
    0) [ "$(head -1 <<<"$salida")" = "$(git rev-parse "$base^{tree}")" ] \
         && echo "SIN EFECTO: fusionarla no cambiaría ningún archivo" || echo "Conflictos: ninguno" ;;
    1) echo "CONFLICTOS:"; tail -n +2 <<<"$salida" | sed '/^$/d;s/^/  /' ;;
    *) echo "No se pudo simular el merge (código $estado)" ;;
  esac
  ambos=$(comm -12 <(git diff --name-only "$mb" "$base" | sort) <(git diff --name-only "$mb" "$r" | sort))
  [ -n "$ambos" ] && { echo "Cambiados en ambos lados (revisar aunque no haya conflicto):"; sed 's/^/  /' <<<"$ambos"; }
  git diff --shortstat "$mb" "$r"
done

echo; echo "=== Otras ramas sin integrar (por el nombre no parecen correcciones)"
for r in "${otras[@]}"; do
  git merge-base --is-ancestor "$r" "$base" && continue
  echo "$r · $(git rev-list --count "$base..$r") commits:"
  git log -5 --format='  %h %s' "$base..$r"
done
