"""
Atualiza referencias de marca em todos os arquivos.
WB SystemCare mantem seu nome.
Eduklab e referenciado como o ecossistema/projeto educacional.
"""
import os, re

BASE = r'd:\Projetos\limpaPC'

# Mapeamento de substituicoes por arquivo
SUBSTITUTIONS = {
    'app.py': [
        # Subtitulo no header
        ("Usina da Paz Salinópolis — Sala de Tecnologia  •  Restauração & Limpeza",
         "Restauração & Limpeza  •  Parte do ecossistema Eduklab"),
        ("Usina da Paz Salinópolis — Sala de Tecnologia",
         "Parte do ecossistema Eduklab"),
        ("Usina da Paz Salinopolis — Sala de Tecnologia",
         "Parte do ecossistema Eduklab"),
        # Rodape de creditos
        ("W.B. SystemCare  •  Waldemir (@romeuwb)  •  Usina da Paz Salinópolis",
         "W.B. SystemCare  •  Waldemir (@romeuwb)  •  Eduklab"),
        ("W.B. SystemCare  •  Waldemir (@romeuwb)  •  Usina da Paz Salinopolis",
         "W.B. SystemCare  •  Waldemir (@romeuwb)  •  Eduklab"),
        # Créditos na aba atualização
        ("W.B. SystemCare — Usina da Paz Salinópolis",
         "W.B. SystemCare  •  Ecossistema Eduklab"),
        ("Usina da Paz Salinópolis — Sala de Tecnologia",
         "Ecossistema Eduklab"),
    ],
    'release.ps1': [
        ("Usina da Paz Salinopolis - Sala de Tecnologia",
         "Ecossistema Eduklab (eduklab.com.br)"),
    ],
    'README.md': [
        ("Usina da Paz Salinópolis — Sala de Tecnologia",
         "Parte do ecossistema [Eduklab](https://eduklab.com.br/)"),
        ("Usina da Paz Salinopolis - Sala de Tecnologia",
         "Ecossistema Eduklab (eduklab.com.br)"),
    ],
    'COMO_PUBLICAR.md': [
        ("Usina da Paz Salinópolis",
         "Eduklab"),
    ],
}

for fname, replacements in SUBSTITUTIONS.items():
    path = os.path.join(BASE, fname)
    if not os.path.exists(path):
        print(f"SKIP: {fname}")
        continue
    with open(path, 'r', encoding='utf-8') as f:
        content = f.read()
    original = content
    for old, new in replacements:
        content = content.replace(old, new)
    if content != original:
        with open(path, 'w', encoding='utf-8') as f:
            f.write(content)
        print(f"ATUALIZADO: {fname}")
    else:
        print(f"SEM MUDANCA: {fname}")

print("\nConcluido.")
