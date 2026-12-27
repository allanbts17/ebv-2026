#!/usr/bin/env bash
# Importa el proyecto y ejecuta sus pruebas, de tres en tres.
# Uso: probar.sh <carpeta> [filtro | --solo-importar]   (filtro: «game/», «pairing|choice»)
# Sale con 0 solo si todo pasa. Registros en una carpeta temporal que se indica al final.
set -u
cd "${1:?Falta la carpeta del proyecto}" || exit 2
filtro=${2:-}
export G="${GODOT:-$HOME/Downloads/Godot_v4.8-stable_win64.exe/Godot_v4.8-stable_win64_console.exe}"
[ -f "$G" ] || { echo "No se encuentra Godot en $G (define GODOT)"; exit 2; }
export LOGS; LOGS=$(mktemp -d)

# La primera importación puede quejarse porque aún faltan recursos; cuenta la segunda.
for i in 1 2; do
  timeout 600 "$G" --headless --path . --import >"$LOGS/importar-$i.log" 2>&1; codigo=$?
  [ $codigo -eq 0 ] && ! grep -qE 'SCRIPT ERROR|Parse Error|^ERROR' "$LOGS/importar-$i.log" && break
done
if [ $codigo -ne 0 ] || grep -qE 'SCRIPT ERROR|Parse Error' "$LOGS/importar-$i.log"; then
  echo "FALLA la importación (código $codigo)"
  grep -E -A2 'SCRIPT ERROR|Parse Error|^ERROR' "$LOGS/importar-$i.log" | head -30
  echo "Registros: $LOGS"; exit 1
fi
echo "Importación correcta"
[ "$filtro" = "--solo-importar" ] && exit 0

una() { # escena intento
  local log="$LOGS/$(basename "$1" .tscn)-$2.log"
  timeout 300 "$G" --audio-driver Dummy --path . "res://$1" >"$log" 2>&1
  local codigo=$?
  [ $codigo -eq 0 ] && grep -q 'Resultado: TODO PASA' "$log" && ! grep -qE 'SCRIPT ERROR|Parse Error' "$log"
}
primera() { una "$1" 1 && echo "ok    $1" || { echo "falla $1"; echo "$1" >>"$LOGS/fallas"; }; }
export -f una primera

# El recorrido completo (tests/journey) solo se ejecuta si Allan lo pide: tools/run_qa.py --journey.
# Las más largas primero (contenido y flujo completo): así no queda una sola al final.
mapfile -t escenas < <(find tests -name '*_test.tscn' -not -path 'tests/journey/*' | sort | grep -E -e "$filtro" \
  | awk '{print (/contenido_|game_flow|sealed_letter/ ? 0 : 1), $0}' | sort -s -k1,1n | cut -d' ' -f2-)
[ ${#escenas[@]} -gt 0 ] || { echo "Ninguna prueba coincide con «$filtro»"; exit 2; }
printf '%s\n' "${escenas[@]}" | xargs -P3 -I{} bash -c 'primera {}'

reales=0; sueltas=0
if [ -f "$LOGS/fallas" ]; then
  while read -r e; do
    # Una segunda falla ya la confirma; solo se llega a tres repeticiones si va pasando.
    bien=0; for n in 2 3 4; do una "$e" $n </dev/null || break; bien=$((bien+1)); done
    if [ $bien -eq 3 ]; then sueltas=$((sueltas+1)); echo "ESPORÁDICA $e (sola pasa 3 de 3)"
    else
      reales=$((reales+1)); echo "FALLA REAL $e (sola volvió a fallar en la repetición $((bien+1)))"
      grep -hE -A2 'FALLA|SCRIPT ERROR|Parse Error' "$LOGS/$(basename "$e" .tscn)"-[1234].log 2>/dev/null | sort -u | head -15
    fi
  done <"$LOGS/fallas"
fi
echo "Resumen: ${#escenas[@]} pruebas, $reales fallas reales, $sueltas esporádicas · Registros: $LOGS"
[ $reales -eq 0 ]
