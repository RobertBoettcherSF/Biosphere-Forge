#!/bin/sh
# Locate a GNAT driver without assuming one install layout.
# Usage: . compilers.sh && gnat_make 12
#        . compilers.sh && gnat_make 14
# GNATMAKE12 or GNATMAKE14 overrides the search.

gnat_make () {
   major=$1
   if [ "$major" = 12 ]; then
      if [ -n "${GNATMAKE12:-}" ]; then
         printf '%s\n' "$GNATMAKE12"
         return 0
      fi
      if command -v gnatmake-12 >/dev/null 2>&1; then
         command -v gnatmake-12
         return 0
      fi
      if command -v gnatmake >/dev/null 2>&1; then
         ver=$(gnatmake --version | head -n 1)
         case $ver in
            *12.3*)
               command -v gnatmake
               return 0
               ;;
         esac
      fi
      echo "GNAT 12.3 gnatmake not found (gnatmake-12 or GNATMAKE12)" >&2
      return 1
   fi
   if [ "$major" = 14 ]; then
      if [ -n "${GNATMAKE14:-}" ]; then
         printf '%s\n' "$GNATMAKE14"
         return 0
      fi
      if command -v gnatmake-14 >/dev/null 2>&1; then
         command -v gnatmake-14
         return 0
      fi
      set -- "$HOME"/.local/share/alire/toolchains/gnat_native_14.*/bin/gnatmake
      if [ -x "$1" ]; then
         printf '%s\n' "$1"
         return 0
      fi
      echo "GNAT 14 gnatmake not found (gnatmake-14, GNATMAKE14, or an Alire gnat_native 14 toolchain)" >&2
      return 1
   fi
   echo "unknown GNAT major $major" >&2
   return 1
}
