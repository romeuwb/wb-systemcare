import re

path = r'd:\Projetos\limpaPC\docs\index.html'
ver  = '1.6.6'

with open(path, 'r', encoding='utf-8') as f:
    c = f.read()

# Mostra todas as ocorrencias de versao antes
print('=== ANTES ===')
for m in re.finditer(r'v[\d]+\.[\d]+[\d.]*', c):
    print(f'  pos {m.start()}: {m.group()}')

# Atualiza badge
c = re.sub(r'(<span class="badge">)v[\d.]+(<\/span>)', r'\g<1>v' + ver + r'\2', c)

# Atualiza link de download
c = re.sub(r'releases/download/v[\d.]+/WB_SystemCare\.exe',
           f'releases/download/v{ver}/WB_SystemCare.exe', c)

# Atualiza titulo da pagina se tiver versao
c = re.sub(r'(W\.B\. SystemCare) v[\d.]+', r'\1 v' + ver, c)

with open(path, 'w', encoding='utf-8') as f:
    f.write(c)

print('=== DEPOIS ===')
with open(path, 'r', encoding='utf-8') as f:
    c2 = f.read()
for m in re.finditer(r'v[\d]+\.[\d]+[\d.]*', c2):
    print(f'  pos {m.start()}: {m.group()}')
print('Concluido.')
