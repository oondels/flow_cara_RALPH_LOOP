#!/usr/bin/env bash
# SessionStart: verifica mudancas no master que podem afetar agentes, skills ou arquitetura.
# Alerta o operador Codex sobre arquivos criticos alterados por colegas.

CRITICAL_PATTERNS="AGENTS\.md|\.codex/references/agents/|\.codex/skills/|specs/flow-care/|flow_care_api/src/models/|flow_care_api/src/config/|flowcare_app/app/components/ui/"

# Busca silenciosa — nao falha se nao houver conexao
git fetch origin --quiet 2>/dev/null || exit 0

BEHIND=$(git rev-list HEAD..origin/master --count 2>/dev/null)
[ "$BEHIND" = "0" ] || [ -z "$BEHIND" ] && exit 0

CHANGED=$(git diff HEAD..origin/master --name-only 2>/dev/null | grep -E "$CRITICAL_PATTERNS")

if [ -n "$CHANGED" ]; then
    echo "[ATENCAO: MASTER ATUALIZADO]"
    echo "Sua branch esta $BEHIND commits atras do master."
    echo "Arquivos criticos alterados por colegas:"
    echo "$CHANGED" | while read f; do echo "  - $f"; done
    echo "Recomendado: revise as mudancas antes de continuar (git diff HEAD..origin/master -- <arquivo>)."
fi

exit 0
