#!/usr/bin/env python3
"""Generate DraftKingdras data from the repo's own species, learnset, trainer and TM data.

Usage: python3 tools/gen_draft_kingdras.py .   (from the repo root)
Writes data/events/draft_kingdras_data.asm. Run it again after changing learnsets,
leader parties, the TM list or the lists below.
"""
import os, re, sys

root = sys.argv[1] if len(sys.argv) > 1 else '.'
rd = lambda p: open(os.path.join(root, p), encoding='utf-8', errors='replace').read()

LEVEL = 50

# Moves and items that stall or print a lot of text (decided with the user, Dec 2026).
# Keep in sync with DK_BannedMoves / DK_BannedItems in engine/events/draft_kingdras.asm.
BANNED_MOVES = {
    'DOUBLE_TEAM', 'MINIMIZE', 'SMOKESCREEN', 'FLASH', 'MUD_SLAP', 'OCTAZOOKA',
    'RECOVER', 'ROOST', 'REST', 'FRESH_SNACK', 'HEALINGLIGHT',
    'SANDSTORM', 'HAIL', 'RAIN_DANCE', 'SUNNY_DAY',
    'SUBSTITUTE', 'ATTRACT',
}
FAVORED_MOVE = 'SWAGGER'  # given its own weight at runtime, so not in the TM pool

LEGENDARY = {'RAIKOU', 'ENTEI', 'SUICUNE', 'LUGIA', 'HO_OH', 'CELEBI', 'HEATRAN'}
# Fully evolved, but their level-up moves can't make a working set
NOT_USABLE = {'UNOWN', 'SMEARGLE', 'WOBBUFFET', 'DITTO', 'EGG'}

JOHTO_LEADERS = ['Falkner', 'Bugsy', 'Whitney', 'Morty', 'Chuck', 'Jasmine', 'Pryce', 'Clair']
# Leader teams use the fully evolved mons from all three difficulty parties
# (normal first, then expert, then easy). A leader with fewer than three is left
# out (Bugsy: only Parasect).

ITEM_POOL = [  # 32 entries, picked with a random number & 31
    'LUM_BERRY', 'SITRUS_BERRY', 'SALAC_BERRY', 'LIECHI_BERRY', 'PETAYA_BERRY',
    'CUSTAP_BERRY', 'STARF_BERRY', 'PERSIM_BERRY', 'ORAN_BERRY', 'NO_ITEM',
    'LIFE_ORB', 'ASSAULT_VEST', 'BERSERK_GENE', 'KINGS_ROCK', 'QUICK_CLAW',
    'FOCUS_BAND', 'FOCUS_SASH', 'SCOPE_LENS', 'CHOICE_BAND', 'CHOICE_SCARF',
    'CHOICE_SPECS', 'ROCKY_HELMET', 'SHELL_BELL', 'WEAK_POLICY', 'RED_CARD',
    'EJECT_BUTTON', 'SCOPE_LENS', 'TOXIC_ORB', 'FLAME_ORB', 'IRON_BALL',
    'LAGGING_TAIL', 'AIR_BALLOON',
]
assert len(ITEM_POOL) == 32

TRAINER_CLASSES = [  # modern classes only (user, Dec 2026)
    'YOUNGSTER', 'BUG_CATCHER', 'CAMPER', 'PICNICKER', 'FISHER', 'BIRD_KEEPER', 'HIKER',
    'POKEFANM', 'POKEFANF', 'OFFICERM', 'OFFICERF', 'POKEMANIAC', 'COSPLAYER', 'SUPER_NERD',
    'LASS', 'BEAUTY', 'BUG_MANIAC', 'RUIN_MANIAC', 'FIREBREATHER', 'JUGGLER', 'SCHOOLBOY',
    'SCHOOLGIRL', 'PSYCHIC_T', 'GENTLEMAN', 'RICH_BOY', 'BREEDER', 'COWGIRL', 'SAILOR',
    'SWIMMERM', 'SCIENTIST', 'BOARDER', 'SKIER', 'BLACKBELT_T', 'BATTLE_GIRL', 'ENGINEER',
    'ARTIST', 'AROMA_LADY', 'SIGHTSEERM', 'SIGHTSEERF', 'COOLTRAINERM', 'COOLTRAINERF',
    'VETERANM', 'VETERANF',
]
CLASS_NAME_ROOM = 18  # "<Class> <Name>" must fit one text line


def strip(line):
    return line.split(';')[0].strip()


# --- species constants ---------------------------------------------------
species = []  # index 0 = species 1
for line in rd('constants/pokemon_constants.asm').split('\n'):
    s = strip(line)
    m = re.match(r'const\s+(\w+)$', s)
    if m:
        species.append(m.group(1))
    if s.startswith('NUM_POKEMON'):
        break
# the file starts with const_def 1 and lists species first
species = species[:species.index('EGG') + 1] if 'EGG' in species else species
SPECIES_ID = {n: i + 1 for i, n in enumerate(species)}

# --- learnsets -----------------------------------------------------------
evos = {}
cur = None
for line in rd('data/pokemon/evos_attacks.asm').split('\n'):
    m = re.match(r'(\w+)EvosAttacks:', line)
    if m:
        cur = m.group(1)
        evos[cur] = {'evolves': False, 'moves': [], 'phase': 0}
        continue
    s = strip(line)
    if not cur or not s.startswith('db'):
        continue
    args = [a.strip() for a in s[2:].split(',')]
    e = evos[cur]
    if e['phase'] == 0:
        if args == ['0']:
            e['phase'] = 1
        else:
            e['evolves'] = True
    elif e['phase'] == 1:
        if args == ['0']:
            e['phase'] = 2
        else:
            e['moves'].append((int(args[0]), args[1]))

pointers = re.findall(r'dw\s+(\w+)EvosAttacks', rd('data/pokemon/evos_attacks_pointers.asm'))
egg = pointers.index('Egg')
base_labels = pointers[:egg]
variant_labels = pointers[egg + 1:]

vf = rd('data/pokemon/variant_forms.asm')
vf = vf[vf.index('VariantSpeciesAndFormTable'):]
variants = re.findall(r'dp\s+(\w+),\s*(\w+)', vf)
assert len(variants) >= len(variant_labels), (len(variants), len(variant_labels))

# --- gender ratios -------------------------------------------------------
def gender_code(name, label):
    fn = None
    for cand in (label.lower(), name.lower()):
        p = os.path.join(root, 'data/pokemon/base_stats', cand + '.asm')
        if os.path.exists(p):
            fn = p
            break
    txt = open(fn).read() if fn else ''
    m = re.search(r'dn\s+(GENDER_\w+)', txt)
    g = m.group(1) if m else 'GENDER_F50'
    return {'GENDER_F0': 'DK_MALE', 'GENDER_F100': 'DK_FEMALE', 'GENDER_UNKNOWN': 'DK_GENDERLESS'}.get(g, 'DK_RANDOM_GENDER')


def level_moves(label, keep=()):
    """Last 4 distinct non-banned moves learned by LEVEL, like FillMoves."""
    out = list(keep)
    for lvl, mv in evos[label]['moves']:
        if lvl > LEVEL or mv in BANNED_MOVES or mv in out or mv == 'NO_MOVE':
            continue
        out.append(mv)
        if len(out) > 4:
            out.pop(0)
    return out


pool = []
for i, label in enumerate(base_labels):
    name = species[i]
    if name in LEGENDARY or name in NOT_USABLE or evos[label]['evolves']:
        continue
    pool.append((name, 'PLAIN_FORM', label))
for (name, form), label in zip(variants, variant_labels):
    # regional forms only; the "other" forms (Ancestor, Immortal, Bloodmoon) are story forms
    if form not in ('ALOLAN_FORM', 'GALARIAN_FORM', 'HISUIAN_FORM'):
        continue
    if name in LEGENDARY or evos[label]['evolves']:
        continue
    pool.append((name, form, label))

# --- Johto gym leaders (normal difficulty) -------------------------------
parties = rd('data/trainers/parties.asm')
def parse_party(block):
    lines = [strip(l) for l in block.split('\n')]
    lines = [l for l in lines if l.startswith('db')]
    flags = lines[1]
    has = lambda f: f in flags
    mons = []
    j = 2
    while j < len(lines):
        args = [a.strip() for a in re.split(r',(?=(?:[^"]*"[^"]*")*[^"]*$)', lines[j][2:])]
        sp = args[1]
        k = 2
        form = 'PLAIN_FORM'
        nick = None
        if has('TRAINERTYPE_ITEM'): k += 1
        if has('TRAINERTYPE_EVS'): k += 1
        if has('TRAINERTYPE_DVS'): k += 1
        if has('TRAINERTYPE_PERSONALITY'):
            fm = re.search(r'(\w+_FORM)', args[k + 1])
            if fm: form = fm.group(1)
            k += 2
        if has('TRAINERTYPE_NICKNAME'):
            nick = args[k].strip('"').rstrip('@')
            k += 1
        moves = []
        j += 1
        if has('TRAINERTYPE_MOVES'):
            moves = [a.strip() for a in lines[j][2:].split(',')]
            j += 1
        mons.append((sp, form, nick, moves))
    return mons


def label_for(name, form):
    if form == 'PLAIN_FORM':
        return base_labels[SPECIES_ID[name] - 1]
    for (n, f), lab in zip(variants, variant_labels):
        if n == name and f == form:
            return lab
    raise KeyError((name, form))


leaders = []
for leader in JOHTO_LEADERS:
    grp = parties[parties.index(leader + 'Group:'):]
    blocks = grp.split('db -1')[:3]  # easy, normal, expert
    picked = []
    for bi in (1, 2, 0):
        for sp, form, nick, moves in parse_party(blocks[bi]):
            if sp in NOT_USABLE or sp in LEGENDARY or evos[label_for(sp, form)]['evolves']:
                continue
            if any(p[0] == sp and p[1] == form for p in picked):
                continue
            picked.append((sp, form, nick, moves))
    if len(picked) >= 3:
        leaders.append((leader, picked))


def fix_moves(name, form, moves):
    keep = [m for m in moves if m not in BANNED_MOVES and m != 'NO_MOVE']
    if len(keep) < len(moves) or len(keep) < 4:
        # refill from the mon's own level-up moves, newest first
        for mv in reversed(level_moves(label_for(name, form))):
            if len(keep) >= 4:
                break
            if mv not in keep:
                keep.append(mv)
    return keep[:4]


# --- TM / tutor pool -----------------------------------------------------
tm = rd('data/moves/tmhm_moves.asm')
tm_moves = re.findall(r'db\s+(\w+)\s*;\s*(TM|HM|MT)\d+', tm)
tm_pool = [m for m, kind in tm_moves if kind != 'HM' and m not in BANNED_MOVES and m != FAVORED_MOVE]

# --- trainer classes and names -------------------------------------------
consts = rd('constants/trainer_constants.asm')
class_order = re.findall(r'^\s*trainerclass\s+(\w+)', consts, re.M)
class_names = re.findall(r'^\s*li\s+"([^"]*)"', rd('data/trainers/class_names.asm'), re.M)
# class_names[0] is TRAINER_NONE; class_order[0] is TRAINER_NONE too
assert class_order[0] == 'TRAINER_NONE', class_order[:3]
gtxt = rd('data/trainers/genders.asm')
gbits = []
for line in gtxt.split('\n'):
    s = strip(line)
    if s.startswith('genders'):
        gbits += [a.strip() for a in s[len('genders'):].split(',')]
# BTTrainerClassGenders starts at class 1


GENDER_FIXES = {'VETERANF': 'FEMALE'}  # the Battle Tower gender table predates this class


def class_gender(c):
    return GENDER_FIXES.get(c) or gbits[class_order.index(c) - 1]


def text_len(s):
    return len(re.sub(r'<PK>|<MN>|<[A-Z]+>', 'x', s))


def names_of(group):
    g = parties[parties.index(group + ':') + len(group) + 1:]
    g = g[:g.index('Group:')]
    out = []
    for n in re.findall(r'db\s+"([^"@]*)@"', g):
        if n not in out:
            out.append(n)
    return sorted(out, key=lambda n: (len(n), n))


male_names = names_of('FacilityBrigaderGroup')
female_names = names_of('FacilityNomadFGroup')

classes = []
for c in TRAINER_CLASSES:
    cname = class_names[class_order.index(c)]
    room = CLASS_NAME_ROOM - text_len(cname) - 1
    g = class_gender(c)
    names = female_names if g == 'FEMALE' else male_names
    count = sum(1 for n in names if len(n) <= room)
    assert count > 0, c
    classes.append((c, g, count, cname))

# --- write ---------------------------------------------------------------
out = []
w = out.append
w('; Generated by tools/gen_draft_kingdras.py. Do not edit by hand.\n')
w('DK_SpeciesPool:')
w('; species, form, gender, 4 moves (last 4 non-banned level-up moves at Lv%d)' % LEVEL)
for name, form, label in pool:
    mv = level_moves(label)
    mv += ['NO_MOVE'] * (4 - len(mv))
    w('\tdb %s, %s, %s, %s' % (name, form, gender_code(name, label), ', '.join(mv)))
w('DK_NUM_POOL EQU %d' % len(pool))
w('')
w('DK_LeaderTeams:')
w('; per leader: count, then species, form, gender, 4 moves, nickname (normal difficulty party,')
w('; banned moves replaced with the mon\'s own level-up moves)')
for leader, mons in leaders:
    w('\tdw .%s' % leader)
for leader, mons in leaders:
    w('.%s' % leader)
    w('\tdb %d' % len(mons))
    for sp, form, nick, moves in mons:
        mv = fix_moves(sp, form, moves)
        mv += ['NO_MOVE'] * (4 - len(mv))
        w('\tdb %s, %s, %s, %s' % (sp, form, gender_code(sp, label_for(sp, form)), ', '.join(mv)))
        w('\tdk_nick "%s"' % (nick or ''))
w('DK_NUM_LEADERS EQU %d' % len(leaders))
w('')
w('DK_TMPool:')
w('; TM and tutor moves for the random move slot (no HMs, no banned moves;')
w('; %s has its own weight)' % FAVORED_MOVE)
for i in range(0, len(tm_pool), 8):
    w('\tdb ' + ', '.join(tm_pool[i:i + 8]))
w('DK_NUM_TM_POOL EQU %d' % len(tm_pool))
w('')
w('DK_ItemPool:')
for i in range(0, 32, 8):
    w('\tdb ' + ', '.join(ITEM_POOL[i:i + 8]))
w('')
w('DK_TrainerClasses:')
w('; class, gender, how many names (shortest first) still fit after the class name')
for c, g, count, cname in classes:
    w('\tdb %s, %s, %d ; %s' % (c, 'DK_FEMALE' if g == 'FEMALE' else 'DK_MALE', count, cname))
w('DK_NUM_CLASSES EQU %d' % len(classes))
w('')
w('DK_MaleNames:')
for n in male_names:
    w('\tdb "%s@"' % n)
w('DK_FemaleNames:')
for n in female_names:
    w('\tdb "%s@"' % n)

path = os.path.join(root, 'data/events/draft_kingdras_data.asm')
open(path, 'w').write('\n'.join(out) + '\n')
print('pool', len(pool), 'leaders', [(l, len(m)) for l, m in leaders], 'tm pool', len(tm_pool),
      'classes', len(classes), 'male names', len(male_names), 'female names', len(female_names))
