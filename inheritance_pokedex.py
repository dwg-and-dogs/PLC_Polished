"""
Write inheritance_pokedex.txt: one readable entry per Pokemon (and form)
with its type, abilities, evolution method and moves, read straight from
the assembly data.

Run from anywhere:  python inheritance_pokedex.py [output.txt]
or in IPython:      %run inheritance_pokedex.py
"""

import re
import sys
from pathlib import Path

try:
    ROOT = Path(__file__).resolve().parent
except NameError:
    ROOT = Path.cwd()

OUTPUT = Path(sys.argv[1]) if len(sys.argv) > 1 else ROOT / "inheritance_pokedex.txt"
WRAP = 78


def read(path):
    """File text with if DEF(...)/else/endc resolved for the default build
    (no -D flags, so DEF(X) is false and !DEF(X) is true)."""
    text = (ROOT / path).read_text(encoding="utf-8", errors="replace")
    out, stack = [], []
    for line in text.splitlines():
        code = line.split(";", 1)[0].strip()
        m = re.match(r"if\s+(!?)DEF\(\w+\)$", code)
        if m:
            stack.append(bool(m.group(1)))
            continue
        if code.startswith("if ") or code == "if":
            stack.append(True)
            continue
        if code == "else" and stack:
            stack[-1] = not stack[-1]
            continue
        if code == "endc" and stack:
            stack.pop()
            continue
        if all(stack):
            out.append(line)
    return "\n".join(out)


def code_lines(path):
    """Lines of an asm file with comments and surrounding whitespace removed."""
    for line in read(path).splitlines():
        line = line.split(";", 1)[0].strip()
        if line:
            yield line


def parse_consts(path, stop=None):
    """Map constant name -> value for a const_def block, plus EQU aliases."""
    values, value, aliases = {}, 0, {}
    for line in code_lines(path):
        if stop and line.startswith(stop):
            break
        m = re.match(r"const_def\s*(\S+)?", line)
        if m:
            value = int(m.group(1).replace("$", "0x"), 0) if m.group(1) else 0
            continue
        m = re.match(r"const_next\s+(\S+)", line)
        if m:
            value = int(m.group(1).replace("$", "0x"), 0)
            continue
        if line.startswith("const_skip"):
            value += 1
            continue
        m = re.match(r"const\s+(\w+)$", line)
        if m:
            values.setdefault(m.group(1), value)
            value += 1
            continue
        m = re.match(r"(\w+)\s+EQU\s+(\w+)$", line)
        if m:
            aliases[m.group(1)] = m.group(2)
    for alias, target in aliases.items():
        if target in values:
            values.setdefault(alias, values[target])
    return values


def clean_text(s):
    return s.replace("@", "").replace("¯", " ").strip()


def list_names(path):
    """Strings from a list_start / li table, in order."""
    return [clean_text(m) for m in re.findall(r'^\s*li\s+"([^"]*)"', read(path), re.M)]


def pointer_names(path, table):
    """Strings from a 'dw Label' table whose labels are 'Label: db "Text@"'."""
    text = read(path)
    body = text[text.index(table):]
    labels = re.findall(r"^\s*dw\s+(\w+)", body, re.M)
    strings = dict(re.findall(r'^(\w+):\s*(?:raw)?(?:char|db)\s+"([^"]*)"', text, re.M))
    return [clean_text(strings.get(label, label)) for label in labels]


def by_value(consts, names):
    return {c: names[v] for c, v in consts.items() if 0 <= v < len(names)}


# --- lookup tables -----------------------------------------------------------

MOVE = by_value(parse_consts("constants/move_constants.asm", "NUM_ATTACKS"),
                list_names("data/moves/names.asm"))
ITEM = by_value(parse_consts("constants/item_constants.asm", "NUM_ITEMS"),
                list_names("data/items/names.asm"))
ABILITY = by_value(parse_consts("constants/ability_constants.asm"),
                   pointer_names("data/abilities/names.asm", "AbilityNames"))
TYPE = by_value(parse_consts("constants/type_constants.asm"),
                pointer_names("data/types/names.asm", "TypeNames"))

landmark_labels = re.findall(r"^\s*landmark\s+\S+,\s*\S+,\s*(\w+)", read("data/maps/landmarks.asm"), re.M)
landmark_strings = dict(re.findall(r'^(\w+):\s*(?:raw)?(?:char|db)\s+"([^"]*)"', read("data/maps/landmarks.asm"), re.M))
LANDMARK = by_value(parse_consts("constants/landmark_constants.asm", "NUM_LANDMARKS"),
                    [clean_text(landmark_strings.get(l, l)) for l in landmark_labels])

TMNUM = {}
for kind, prefix in (("add_tm", "TM"), ("add_hm", "HM"), ("add_mt", "Tutor")):
    for name in re.findall(rf"^\s*{kind}\s+(\w+)", read("constants/tmhm_constants.asm"), re.M):
        TMNUM[name] = (prefix, len(TMNUM))
if "ROCK_SMASH" in TMNUM:
    TMNUM.setdefault("BRICK_BREAK", TMNUM["ROCK_SMASH"])


def move_name(c):
    return MOVE.get(c) or MOVE.get(c + "_M") or c.replace("_", " ").title()


def item_name(c):
    return ITEM.get(c, c.replace("_", " ").title())


def ability_name(c):
    return ABILITY.get(c, c.replace("_", " ").title())


# --- species, forms and their data tables -------------------------------------

species_consts = []
for line in code_lines("constants/pokemon_constants.asm"):
    m = re.match(r"const\s+(\w+)$", line)
    if m:
        species_consts.append(m.group(1))
        if m.group(1) == "EGG":
            break

species_names = [clean_text(s) for s in
                 re.findall(r'^\s*rawchar\s+"([^"]*)"', read("data/pokemon/names.asm"), re.M)]

evos_labels = re.findall(r"^\s*dw\s+(\w+)EvosAttacks", read("data/pokemon/evos_attacks_pointers.asm"), re.M)
base_stat_files = re.findall(r'^\s*INCLUDE\s+"(data/pokemon/base_stats/[^"]+)"',
                             read("data/pokemon/base_stats.asm"), re.M)
evo_move_table = []
for line in code_lines("data/pokemon/evolution_moves.asm"):
    m = re.match(r"db\s+(\w+)$", line)
    if m:
        evo_move_table.append(m.group(1))
egg_pointer_labels = re.findall(r"^\s*dw\s+(\w+)", read("data/pokemon/egg_move_pointers.asm"), re.M)

vf = read("data/pokemon/variant_forms.asm")
vf = vf[vf.index("VariantSpeciesAndFormTable"):vf.index("ExtSpeciesTable")]
variant_forms = [(s, f) for s, f in re.findall(r"^\s*dp\s+(\w+),\s*(\w+)", vf, re.M)]

egg_index = evos_labels.index("Egg")

entries = []  # in pointer order, skipping the Egg
LABEL_FOR = {}  # (species const, form const) -> evos label
for i, label in enumerate(evos_labels):
    if i == egg_index:
        continue
    if i < egg_index:
        const, form = species_consts[i], "PLAIN_FORM"
        name = species_names[i + 1]
    else:
        const, form = variant_forms[i - egg_index - 1]
        base_name = species_names[species_consts.index(const) + 1]
        suffix = label.split("_", 1)[1] if "_" in label else form.replace("_FORM", "").title()
        name = f"{base_name} ({suffix})"
    LABEL_FOR[(const, form)] = label
    entries.append({
        "index": i, "label": label, "const": const, "form": form, "name": name,
        "base_stats": base_stat_files[i],
        "evo_move": evo_move_table[i] if i < len(evo_move_table) else "NO_MOVE",
        "egg_label": egg_pointer_labels[i] if i < len(egg_pointer_labels) else "NoEggMoves",
    })
NAME_FOR_LABEL = {e["label"]: e["name"] for e in entries}

# Species whose item evolutions pick a form: Odd Souvenir gives the listed
# form, any other item gives the plain form (ChangeFormOnItemEvolution).
ITEM_FORM_SPECIES = {}
evolve_asm = read("engine/pokemon/evolve.asm")
block = evolve_asm[evolve_asm.index("ChangeFormOnItemEvolution:"):evolve_asm.index("UpdateSpeciesNameIfNotNicknamed:")]
pending = []
for raw in block.splitlines():
    line = raw.split(";", 1)[0].strip()
    m = re.match(r"cp\s+(\w+)$", line)
    if m and m.group(1) != "ODD_SOUVENIR":
        pending.append(m.group(1))
    m = re.match(r"jp\s+z,\s*\.ok_(\w+)", line) or re.match(r"\.ok_(\w+)", line)
    if m and pending:
        form = {"alolan": "ALOLAN_FORM", "galarian": "GALARIAN_FORM",
                "hisuiain": "HISUIAN_FORM", "hisuian": "HISUIAN_FORM",
                "other": "OTHER_FORM"}[m.group(1)]
        for s in pending:
            ITEM_FORM_SPECIES[s] = form
        pending = []
    if line.startswith(".ok_"):
        break

# --- evos_attacks.asm ----------------------------------------------------------

EVOS, LEARNSET = {}, {}
current, phase = None, 0
for raw in read("data/pokemon/evos_attacks.asm").splitlines():
    m = re.match(r"^(\w+)EvosAttacks:", raw)
    if m:
        current, phase = m.group(1), 0
        EVOS[current], LEARNSET[current] = [], []
        continue
    line = raw.split(";", 1)[0].strip()
    if current is None or not line.startswith("db"):
        continue
    args = [a.strip() for a in line[2:].split(",")]
    if args == ["0"]:
        phase += 1
    elif phase == 0:
        EVOS[current].append(args)
    elif phase == 1:
        LEARNSET[current].append((int(args[0]), args[1]))

# --- egg moves -----------------------------------------------------------------

EGG_MOVES, labels_here = {}, []
for line in code_lines("data/pokemon/egg_moves.asm"):
    m = re.match(r"(\w+)::?$", line)
    if m:
        labels_here.append(m.group(1))
        EGG_MOVES[m.group(1)] = []
        continue
    m = re.match(r"db\s+(\$?\w+)$", line)
    if m and labels_here:
        if m.group(1).lower() == "$ff":
            labels_here = []
        else:
            for label in labels_here:
                EGG_MOVES[label].append(m.group(1))


# --- formatting ------------------------------------------------------------------

def base_stats(entry):
    text = read(entry["base_stats"])
    types = ["???", "???"]
    for line in code_lines(entry["base_stats"]):
        m = re.match(r"db\s+(\w+)\s*,\s*(\w+)$", line)
        if m and m.group(1) in TYPE and m.group(2) in TYPE:
            types = [m.group(1), m.group(2)]
            break
    abil = re.search(r"abilities_for\s+\w+\s*,\s*(\w+)\s*,\s*(\w+)\s*,\s*(\w+)", text)
    abil = list(abil.groups()) if abil else []
    tm = re.search(r"^\s*tmhm\b(.*)$", text, re.M)
    tm = [t.strip() for t in tm.group(1).split(";")[0].split(",") if t.strip()] if tm else []
    return types, abil, tm


def type_line(types):
    names = [TYPE.get(t, t).upper() for t in types]
    return names[0] if names[0] == names[1] else f"{names[0]} {names[1]}"


def ability_line(abil):
    if not abil:
        return "Abilities: ???"
    a1, a2, ha = (ability_name(a) for a in abil)
    normal = a1 if a1 == a2 else f"{a1}, {a2}"
    return f"Abilities: {normal}; HA: {ha}"


def target_name(entry, method, args):
    target = args[-1]
    if method == "EVOLVE_ITEM" and entry["const"] in ITEM_FORM_SPECIES:
        form = ITEM_FORM_SPECIES[entry["const"]] if args[1] == "ODD_SOUVENIR" else "PLAIN_FORM"
    else:
        form = entry["form"]
    label = LABEL_FOR.get((target, form)) or LABEL_FOR.get((target, "PLAIN_FORM"))
    return NAME_FOR_LABEL.get(label, target.title())


def evolution_lines(entry):
    out = []
    for args in EVOS[entry["label"]]:
        method, rest = args[0], args[1:]
        if method == "EVOLVE_LEVEL":
            how = f"Level {rest[0]}"
        elif method == "EVOLVE_ITEM":
            how = f"Use {item_name(rest[0])}"
        elif method == "EVOLVE_HOLDING":
            how = f"Level up holding {item_name(rest[0])}"
        elif method == "EVOLVE_HAPPINESS":
            how = {"TR_ANYTIME": "High friendship",
                   "TR_MORNDAY": "High friendship (morning/day)",
                   "TR_EVENITE": "High friendship (night)"}.get(rest[0], "High friendship")
        elif method == "EVOLVE_STAT":
            cmp = {"ATK_GT_DEF": "Attack > Defense", "ATK_LT_DEF": "Attack < Defense",
                   "ATK_EQ_DEF": "Attack = Defense"}.get(rest[1], rest[1])
            how = f"Level {rest[0]} with {cmp}"
        elif method == "EVOLVE_LOCATION":
            how = f"Level up at {LANDMARK.get(rest[0], rest[0].replace('_', ' ').title())}"
        elif method == "EVOLVE_MOVE":
            levels = [lv for lv, mv in LEARNSET[entry["label"]] if mv == rest[0]]
            learned = f"learned at Level {levels[0]}" if levels else "not learned by level up"
            how = f"Level up knowing {move_name(rest[0])} ({learned})"
        elif method == "EVOLVE_EVS":
            how = f"Level up with {rest[0].replace('_', ' ').title()} EVs"
        else:
            how = " ".join(rest[:-1])
        out.append(f"{how} -> {target_name(entry, method, args)}")
    if not out:
        return ["Evolves: No"]
    return [f"Evolves: {out[0]}"] + [f"         {line}" for line in out[1:]]


def wrapped(label, items):
    lines, line = [], label
    for i, item in enumerate(items):
        piece = item + ("," if i < len(items) - 1 else "")
        if len(line) + 1 + len(piece) > WRAP and line.strip():
            lines.append(line)
            line = "  " + piece
        else:
            line = f"{line} {piece}" if line else piece
    lines.append(line)
    return lines


def entry_text(entry):
    types, abil, tmhm = base_stats(entry)
    lines = [entry["name"].upper(), type_line(types)]
    lines += evolution_lines(entry)
    lines.append(ability_line(abil))

    lines.append("Level-up moves:")
    evo_move = entry["evo_move"]
    if evo_move != "NO_MOVE":
        lines.append(f"  Evo  {move_name(evo_move)}")
    for level, move in LEARNSET[entry["label"]]:
        if move == evo_move and level == 1:
            continue
        lines.append(f"  {level:>3}  {move_name(move)}")

    eggs = EGG_MOVES.get(entry["egg_label"], [])
    if eggs:
        lines += wrapped("Egg moves:", [move_name(m) for m in eggs])

    groups = {"TM": [], "HM": [], "Tutor": []}
    for move in sorted(set(tmhm), key=lambda m: TMNUM.get(m, ("Tutor", 999))[1]):
        groups[TMNUM.get(move, ("Tutor", 0))[0]].append(move_name(move))
    for kind, moves in groups.items():
        if moves:
            lines += wrapped(f"{kind}s:" if kind != "Tutor" else "Tutor:", moves)
    return "\n".join(lines)


def main():
    text = "\n\n".join(entry_text(e) for e in entries) + "\n"
    OUTPUT.write_text(text, encoding="utf-8")
    print(f"Wrote {len(entries)} entries to {OUTPUT}")


if __name__ == "__main__":
    main()
