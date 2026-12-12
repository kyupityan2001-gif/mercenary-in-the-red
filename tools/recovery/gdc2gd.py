"""Reconstruct GDScript source from Godot 4 binary token files (.gdc, tokenizer v101)."""
import struct, sys, math
import zstandard

NAMES = ["", "@ANN", "@ID", "@LIT", "<", "<=", ">", ">=", "==", "!=", "and", "or", "not", "&&", "||", "!",
         "&", "|", "~", "^", "<<", ">>", "+", "-", "*", "**", "/", "%", "=", "+=", "-=", "*=", "**=", "/=", "%=",
         "<<=", ">>=", "&=", "|=", "^=", "if", "elif", "else", "for", "while", "break", "continue", "pass", "return",
         "match", "when", "as", "assert", "await", "breakpoint", "class", "class_name", "const", "enum", "extends",
         "func", "in", "is", "namespace", "preload", "self", "signal", "static", "super", "trait", "var", "void",
         "yield", "[", "]", "{", "}", "(", ")", ",", ";", ".", "..", "...", ":", "$", "->", "_",
         "@NL", "@INDENT", "@DEDENT", "PI", "TAU", "INF", "NAN", "@VCS", "`", "?", "@ERR", "@EOF"]
assert len(NAMES) == 100, len(NAMES)
T = {n: i for i, n in enumerate(NAMES)}

def u32(b, p): return struct.unpack_from('<I', b, p)[0]

def read_str(b, p):
    n = u32(b, p); p += 4
    s = b[p:p + n].decode('utf-8'); p += n
    p += (-n) % 4
    return s, p

def decode_variant(b, p):
    h = u32(b, p); p += 4
    t = h & 0xFFFF; f64 = h & (1 << 16)
    if t == 0: return ('nil', None), p
    if t == 1: return ('bool', u32(b, p) != 0), p + 4
    if t == 2:
        if f64: return ('int', struct.unpack_from('<q', b, p)[0]), p + 8
        return ('int', struct.unpack_from('<i', b, p)[0]), p + 4
    if t == 3:
        if f64: return ('float', struct.unpack_from('<d', b, p)[0]), p + 8
        return ('float', struct.unpack_from('<f', b, p)[0]), p + 4
    if t == 4:
        s, p = read_str(b, p); return ('str', s), p
    if t == 21:
        s, p = read_str(b, p); return ('sname', s), p
    if t == 22:
        n = u32(b, p); p += 4
        if n & 0x80000000:
            n &= 0x7FFFFFFF
            sub = u32(b, p); p += 4
            flags = u32(b, p); p += 4
            parts = []
            for _ in range(n + sub):
                s, p = read_str(b, p); parts.append(s)
            path = '/'.join(parts[:n])
            if sub: path += ':' + ':'.join(parts[n:])
            if flags & 1: path = '/' + path
            return ('npath', path), p
        raise ValueError('old nodepath')
    raise ValueError('variant type %d' % t)

def quote(s):
    out = []
    for ch in s:
        if ch == '\\': out.append('\\\\')
        elif ch == '"': out.append('\\"')
        elif ch == '\n': out.append('\\n')
        elif ch == '\t': out.append('\\t')
        elif ch == '\r': out.append('\\r')
        elif ord(ch) < 32: out.append('\\u%04x' % ord(ch))
        else: out.append(ch)
    return '"' + ''.join(out) + '"'

def fmt_float(v):
    if math.isinf(v): return 'INF' if v > 0 else '-INF'
    if math.isnan(v): return 'NAN'
    r = repr(v)
    if 'e' in r or 'E' in r:
        if '.' not in r.split('e')[0]: r = r.replace('e', '.0e')
    elif '.' not in r: r += '.0'
    return r

def lit_text(c):
    k, v = c
    if k == 'nil': return 'null'
    if k == 'bool': return 'true' if v else 'false'
    if k == 'int': return str(v)
    if k == 'float': return fmt_float(v)
    if k == 'str': return quote(v)
    if k == 'sname': return '&' + quote(v)
    if k == 'npath': return '^' + quote(v)

def parse(data):
    assert data[:4] == b'GDSC'
    ver = u32(data, 4); assert ver == 101, ver
    dsz = u32(data, 8)
    body = data[12:] if dsz == 0 else zstandard.ZstdDecompressor().decompress(data[12:], max_output_size=dsz)
    b = body
    nid, nconst, nlines, ntok = struct.unpack_from('<IIII', b, 0); p = 16
    ids = []
    for _ in range(nid):
        n = u32(b, p); p += 4
        raw = bytes(x ^ 0xb6 for x in b[p:p + 4 * n]); p += 4 * n
        ids.append(''.join(chr(c) for c in struct.unpack('<%dI' % n, raw)))
    consts = []
    for _ in range(nconst):
        c, p = decode_variant(b, p); consts.append(c)
    lines = {}
    for _ in range(nlines):
        i, l = struct.unpack_from('<II', b, p); p += 8; lines[i] = l
    cols = {}
    for _ in range(nlines):
        i, c = struct.unpack_from('<II', b, p); p += 8; cols[i] = c
    toks = []
    for _ in range(ntok):
        if b[p] & 0x80:
            tt = u32(b, p); line = u32(b, p + 4); p += 8
        else:
            tt = b[p]; line = u32(b, p + 1); p += 5
        typ = tt & 0x7F; idx = tt >> 8
        if typ in (1, 2): text = ids[idx]
        elif typ in (3, 98): text = lit_text(consts[idx])
        else: text = NAMES[typ]
        toks.append((typ, text, line))
    assert p == len(b), (p, len(b))
    return toks, cols

KW_SPACE_AFTER = {T[k] for k in ['if', 'elif', 'for', 'while', 'return', 'match', 'when', 'as', 'assert', 'await',
                                 'class', 'class_name', 'const', 'enum', 'extends', 'func', 'in', 'is', 
                                 'signal', 'static', 'var', 'and', 'or', 'not']} - {None}
BINOPS = {T[k] for k in ['<', '<=', '>', '>=', '==', '!=', 'and', 'or', '&&', '||', '&', '|', '^', '<<', '>>', '+',
                         '-', '*', '**', '/', '%', '=', '+=', '-=', '*=', '**=', '/=', '%=', '<<=', '>>=', '&=',
                         '|=', '^=', '->', 'in', 'is', 'as', 'when']}
VALUE_END = {T['@ID'], T['@LIT'], T['self'], T[']'], T['}'], T[')'], T['PI'], T['TAU'], T['INF'], T['NAN'],
             T['_'], T['super'], T['void']}
NO_SPACE_BEFORE = {T[')'], T[']'], T[','], T['.'], T[':'], T[';']}
NO_SPACE_AFTER = {T['('], T['['], T['.'], T['$'], T['~'], T['!']}
KEYWORDS_WORD = {T[k] for k in NAMES if k.isalpha() or k == 'class_name'} if False else None

def is_word(typ):
    n = NAMES[typ]
    return typ in (1, 2, 3) or n.replace('_', '').isalpha()

def render(toks, cols, indent_unit=None):
    # Decide indentation unit: if any column-1 is not a multiple of 4 -> tabs.
    starts = [c - 1 for c in cols.values()]
    tabs = indent_unit != 'spaces'
    out_lines = {}
    cur_line = None
    buf = ''
    prev = None  # previous token type on current line
    prev2 = None
    depth_stack = []
    res = []
    line_no = 1
    prev_was_unary = prev_was_unique = prev_was_unary_amp = False
    prev_text_word = True

    def flush():
        nonlocal buf
        res.append(buf.rstrip())
        buf = ''

    for i, (typ, text, line) in enumerate(toks):
        if cur_line is None or line > cur_line:
            if cur_line is not None:
                if i not in cols and line > cur_line:
                    # backslash continuation
                    buf += ' \\'
                flush()
                for _ in range(line - cur_line - 1):
                    res.append('')
            else:
                for _ in range(line - 1):
                    res.append('')
            col = cols.get(i, 1 if i == 0 else None)
            if col is None:
                col = 1 + (len(buf) if False else 0)
                buf = '\t\t'  # continuation indent
            else:
                buf = ('\t' * (col - 1)) if tabs else (' ' * (col - 1))
            cur_line = line
            prev = None
        # spacing
        sp = ''
        if prev is not None:
            unary = typ in (T['-'], T['+']) and (prev not in VALUE_END)
            prev_unary = prev_was_unary
            if typ in NO_SPACE_BEFORE:
                sp = ''
            elif typ == T[':'] :
                sp = ''
            elif typ == T['='] and prev == T[':']:
                sp = ''
            elif typ == T['}'] and prev == T['{']:
                sp = ''
            elif prev in NO_SPACE_AFTER or prev_unary:
                sp = ''
            elif typ == T['('] and (prev in (T['@ID'], T['self'], T['super'], T['preload'], T['assert'], T[']'], T[')'], T['@LIT'], T['func']) and prev_text_word):
                sp = '' if prev != T['func'] else ''
            elif typ == T['['] and prev in VALUE_END:
                sp = ''
            elif typ == T['('] and prev == T['func']:
                sp = ''
            elif prev == T['@ANN'] and typ == T['(']:
                sp = ''
            elif prev in (T['$'],) or (prev == T['%'] and prev_was_unique):
                sp = ''
            elif prev == T['&'] and prev_was_unary_amp:
                sp = ''
            else:
                sp = ' '
        else:
            unary = typ in (T['-'], T['+'])
        # unique node %Name: '%' not after value
        prev_was_unique = (typ == T['%'] and (prev is None or prev not in VALUE_END))
        prev_was_unary_amp = False
        prev_was_unary = (typ in (T['-'], T['+']) and unary) or typ == T['~'] or typ == T['!']
        buf += sp + text
        prev_text_word = typ in (T['@ID'], T['self'], T['super'], T['preload'], T['assert'], T[']'], T[')'], T['@LIT'], T['func'], T['await']) or True
        prev = typ
    if buf: flush()
    return '\n'.join(res) + '\n'

def convert(data):
    toks, cols = parse(data)
    return render(toks, cols)

if __name__ == '__main__':
    src, dst = sys.argv[1], sys.argv[2]
    open(dst, 'w', encoding='utf-8').write(convert(open(src, 'rb').read()))
