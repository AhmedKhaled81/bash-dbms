list_db() {
  local d count=0

  echo "===== Databases ====="
  for d in "$DB_ROOT"/*/; do
    [ -d "$d" ] || continue
    basename "$d"                  ##prints the last part of the path
    count=$((count + 1))
  done

  if [ "$count" -eq 0 ]; then
    echo "No databases found."
  fi
}