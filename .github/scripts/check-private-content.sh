#!/usr/bin/env bash
# O código tem licença MIT; o conteúdo dos cursos é privado.
# O .gitignore já o exclui; isto apanha o que entrar por engano (ex.: git add -f).
set -euo pipefail

pattern='(^|/)App_Data/'
pattern+='|(^|/)course\.json$'
pattern+='|^utils/FluentFlow\.CourseImporter/(Input|Output)/'
pattern+='|\.(mp4|m4v|mkv|webm|mov|mp3|m4a|wav|ogg|pdf|zip|rar|7z)$'

found=$(git -c core.quotePath=false ls-files | grep -iE "$pattern" || true)

if [ -n "$found" ]; then
  echo "::error::Ficheiros privados ou de media no repositorio. Retire-os com 'git rm --cached' antes de continuar."
  echo "$found"
  exit 1
fi

echo "Sem conteudo privado."
