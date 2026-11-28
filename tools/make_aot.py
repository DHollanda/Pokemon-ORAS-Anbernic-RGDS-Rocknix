#!/usr/bin/env python3
"""make_aot.py <saida vs_aot_gen.cpp> <dump1> [dump2 ...]: junta as funções que o jogo gravou com GPU_VS_AOT_DUMP
(no PC ou no RG DS) num arquivo só, sem repetir chaves, com a tabela chave -> função. Mantém as funções que já estavam
no arquivo de saída (um dump novo só acrescenta)."""
import sys, re, os

out = sys.argv[1]
funcs = {}
order = []

def take(text):
    for m in re.finditer(r"// vs_aot key=([0-9a-f]{16})\n(static void vs_aot_[0-9a-f]{16}\(ShaderUnit &u\) \{\n.*?\n\}\n)",
                         text, re.S):
        k = m.group(1)
        if k not in funcs:
            funcs[k] = m.group(2)
            order.append(k)

if os.path.exists(out):
    take(open(out).read())
for d in sys.argv[2:]:
    if os.path.exists(d):
        take(open(d).read())

with open(out, "w") as f:
    f.write("// Vertex programs do Pokémon Omega Ruby traduzidos para C++ (GPU_VS_AOT_DUMP + ambiente/make_aot.py).\n")
    f.write("// Gerado: não editar à mão. %d funções.\n" % len(order))
    f.write('#include "gpu/vs_aot_rt.h"\n\nnamespace gpu {\n\n')
    for k in order:
        f.write("// vs_aot key=%s\n%s\n" % (k, funcs[k]))
    f.write("const VsAotEntry vs_aot_table[] = {\n")
    for k in order:
        f.write("    {0x%sull, vs_aot_%s},\n" % (k, k))
    f.write("    {0, nullptr}};\n")
    f.write("const u32 vs_aot_count = %d;\n\n}  // namespace gpu\n" % len(order))
print("%d funções em %s" % (len(order), out))
