# Python Code Simplification Patterns (3.10–3.13)

> Quick-reference for AI agents: detect verbose patterns, suggest modern alternatives.

---

## 1. Comprehensions vs Loops

| Pattern | Before | After |
|---|---|---|
| List build | `result = []\nfor x in items:\n    result.append(f(x))` | `result = [f(x) for x in items]` |
| Filter | `result = []\nfor x in items:\n    if pred(x):\n        result.append(x)` | `result = [x for x in items if pred(x)]` |
| Nested loops | `for x in a:\n    for y in b:\n        result.append((x,y))` | `result = [(x,y) for x in a for y in b]` or `itertools.product(a, b)` |
| Dict build | `d = {}\nfor k,v in pairs:\n    d[k] = f(v)` | `d = {k: f(v) for k, v in pairs}` |
| Set build | `s = set()\nfor x in items:\n    s.add(f(x))` | `s = {f(x) for x in items}` |
| Generator (memory) | `sum([x*x for x in range(10**6)])` | `sum(x*x for x in range(10**6))` |
| Conditional value | `[x if x > 0 else 0 for x in items]` | Same — ensure ternary is *inside* comprehension |
| any/all | `flag = False\nfor x in items:\n    if pred(x):\n        flag = True; break` | `flag = any(pred(x) for x in items)` |

## 2. Modern Python Syntax (3.10+)

| Pattern | Before | After |
|---|---|---|
| Type/value dispatch | `if isinstance(x, int): ...\nelif isinstance(x, str): ...` | `match x:\n    case int(): ...\n    case str(): ...` |
| Match + guard | N/A | `case x if x > 0: ...` |
| Destructuring | `if isinstance(p, tuple) and len(p)==2:\n    x, y = p` | `match p:\n    case (x, y): ...` |
| Walrus `:=` | `line = f.readline()\nwhile line:\n    process(line)\n    line = f.readline()` | `while (line := f.readline()):\n    process(line)` |
| Union types | `Union[int, str]` | `int \| str` |
| Type alias (3.12) | `MyType = list[int]` | `type MyType = list[int]` |
| f-string (3.12) | `f"{''.join(items)}"` — quote restrictions | `f"{"".join(items)}"` — nested quotes allowed |
| ExceptionGroup (3.11) | Multiple sequential `except` | `except* ValueError as eg: ...` |

## 3. Data Classes & Typing

| Pattern | Before | After |
|---|---|---|
| Manual class | `class P:\n    def __init__(self,x,y):\n        self.x=x; self.y=y\n    def __repr__(self): ...\n    def __eq__(self): ...` | `@dataclass\nclass P:\n    x: int\n    y: int` |
| Immutable | `@dataclass` + manual freeze | `@dataclass(frozen=True)` |
| NamedTuple | `Point = namedtuple('Point', ['x','y'])` | `class Point(NamedTuple):\n    x: int\n    y: int` |
| Structured dict | `dict` with known keys | `class Config(TypedDict):\n    host: str\n    port: int` |
| Slots (3.10+) | Manual `__slots__` | `@dataclass(slots=True)` |
| Validation-heavy | Manual `__post_init__` checks | Use `pydantic.BaseModel` with field validators |

## 4. String Operations

| Pattern | Before | After |
|---|---|---|
| Formatting | `"Hello %s" % name` / `"Hello {}".format(name)` | `f"Hello {name}"` |
| Loop concat | `s = ""\nfor x in items:\n    s += str(x) + ","` | `s = ",".join(str(x) for x in items)` |
| String building | Repeated `+=` in loop | `io.StringIO()` or `"".join(parts)` |
| One-shot regex | `p = re.compile(r'\d+')\np.match(s)` | `re.match(r'\d+', s)` |
| Multi-prefix | `s.startswith('a') or s.startswith('b')` | `s.startswith(('a', 'b'))` |
| Remove prefix | `s[len(prefix):] if s.startswith(prefix) else s` | `s.removeprefix(prefix)` (3.9+) |

## 5. Path & File Operations

| Pattern | Before | After |
|---|---|---|
| Path join | `os.path.join(a, b, c)` | `Path(a) / b / c` |
| Read file | `f = open(p); data = f.read(); f.close()` | `data = Path(p).read_text()` |
| Write file | `with open(p,'w') as f: f.write(d)` | `Path(p).write_text(d)` |
| Make dirs | `os.makedirs(p, exist_ok=True)` | `Path(p).mkdir(parents=True, exist_ok=True)` |
| List/filter files | `[f for f in os.listdir(d) if f.endswith('.py')]` | `Path(d).glob('*.py')` |
| Recursive | `os.walk` + filter | `Path(d).rglob('*.py')` |

## 6. Collections & Iteration

| Pattern | Before | After |
|---|---|---|
| Counting | `d={}\nfor x in items:\n    d[x] = d.get(x,0)+1` | `Counter(items)` |
| Default dict | `if k not in d: d[k] = []\nd[k].append(v)` | `d = defaultdict(list); d[k].append(v)` |
| Index tracking | `i = 0\nfor x in items:\n    ...; i += 1` | `for i, x in enumerate(items):` |
| Parallel iter | `for i in range(len(a)):\n    use(a[i], b[i])` | `for x, y in zip(a, b, strict=True):` |
| Zip longest | Manual padding | `itertools.zip_longest(a, b, fillvalue=0)` |
| Grouping | Manual dict grouping | `itertools.groupby(sorted(items, key=k), key=k)` |
| Chunking | Manual slicing | `itertools.batched(items, n)` (3.12) |
| Chain | `result = list(a) + list(b) + list(c)` | `itertools.chain(a, b, c)` |
| Dict merge | `d = a.copy(); d.update(b)` | `d = a \| b` (3.9+) |
| Safe get | `try: v=d[k]\nexcept KeyError: v=default` | `v = d.get(k, default)` |

## 7. Functions & Decorators

| Pattern | Before | After |
|---|---|---|
| Caching | `_cache = {}\ndef f(n):\n    if n not in _cache:\n        _cache[n] = compute(n)\n    return _cache[n]` | `@functools.cache\ndef f(n):\n    return compute(n)` |
| LRU cache | Same with size limit | `@functools.lru_cache(maxsize=128)` |
| Partial | `def add_tax(x): return add(x, tax)` | `add_tax = functools.partial(add, tax=tax)` |
| Retry | Manual while/try loop | `@tenacity.retry(stop=stop_after_attempt(3))` |
| Timing | Manual `time.time()` bookends | Decorator or `contextmanager` |
| Property | Manual getter/setter methods | `@property` + `@x.setter` |

## 8. Error Handling

| Pattern | Before | After |
|---|---|---|
| Bare except | `except:` | `except Exception:` |
| Chain cause | `except E as e:\n    raise New(e)` | `raise NewError(...) from e` |
| Cleanup | Manual `try/finally` close | `with` context manager |
| Check → act | `if key in d:\n    return d[key]` | `try: return d[key]\nexcept KeyError: ...` (EAFP) |
| Multi except | `except T:\n    handle()\nexcept V:\n    handle()` | `except (TypeError, ValueError):\n    handle()` |
| Ignore error | `try: os.remove(f)\nexcept OSError: pass` | `contextlib.suppress(OSError):\n    os.remove(f)` |

## 9. Conditionals & Logic

| Pattern | Before | After |
|---|---|---|
| None check | `if x == None:` | `if x is None:` |
| Empty check | `if len(x) == 0:` | `if not x:` ⚠️ **Not equivalent** when `x` could be `None` (raises `TypeError` vs `AttributeError` with `len()`) or a NumPy array (`ValueError` on `bool()`). Only use when `x` is guaranteed to be a standard collection. |
| Bool check | `if x == True:` | `if x:` ⚠️ **Not equivalent**: `2 == True` is `False`, but `if 2:` is truthy. Only convert when `x` is known to be a `bool`. |
| Ternary | `if c:\n    a = x\nelse:\n    a = y` | `a = x if c else y` |
| Type dispatch | `if isinstance(x,int): ...\nelif isinstance(x,str): ...` | `@functools.singledispatch` |
| Guard clause | Deeply nested `if/else` | Early `return` / `continue` to flatten |
| Dict dispatch | Long `if/elif` value map | `result = {v1: r1, v2: r2}[value]` |

## 10. Async Patterns

| Pattern | Before | After |
|---|---|---|
| Sequential awaits | `a = await f1()\nb = await f2()` | `a, b = await asyncio.gather(f1(), f2())` |
| TaskGroup (3.11) | Manual task tracking | `async with asyncio.TaskGroup() as tg:\n    tg.create_task(f())` |
| Event loop | `loop = asyncio.get_event_loop()\nloop.run_until_complete(main())` | `asyncio.run(main())` |
| Async ctx mgr | Manual `__aenter__/__aexit__` | `@asynccontextmanager` |
| Async comprehension | Manual async loop | `[x async for x in aiter()]` |
| Async file I/O | Blocking `open()` in async | `async with aiofiles.open(p) as f:` |

## 11. Testing Simplifications

| Pattern | Before | After |
|---|---|---|
| Test class | `class TestX(unittest.TestCase):\n    def test_a(self): ...` | `def test_a(): ...` (pytest) |
| Setup/teardown | `setUp()`/`tearDown()` methods | `@pytest.fixture` |
| Parameterize | Multiple similar test methods | `@pytest.mark.parametrize("input,expected", [...])` |
| Mocking | `unittest.mock.patch(...)` in every test | `mocker` fixture (pytest-mock) |

## 12. Class Design

| Pattern | Before | After |
|---|---|---|
| One-method class | `class Processor:\n    def __init__(self, cfg): ...\n    def run(self): ...` | `def process(cfg): ...` |
| Stateless class | Class with no instance state | Module-level functions |
| ABC one method | `class Handler(ABC):\n    @abstractmethod\n    def handle(self): ...` | `class Handler(Protocol):\n    def handle(self) -> None: ...` |
| Inheritance reuse | Deep inheritance tree | Composition / mixins |
| Slots | Manual `__slots__ = ('x','y')` | `@dataclass(slots=True)` (3.10+) |

---

## 13. Python 3.11 Additions

| Pattern | Before | After |
|---|---|---|
| StrEnum (3.11) | `RED = "red"; BLUE = "blue"` as string constants | `class Color(StrEnum): RED = "red"; BLUE = "blue"` |
| tomllib (3.11) | `import toml; data = toml.load(f)` (third-party) | `import tomllib; data = tomllib.load(f)` (stdlib) |
| typing.Self (3.11) | `def method(self) -> "MyClass":` (manual forward ref) | `from typing import Self`<br>`def method(self) -> Self:` |

### Detection Priorities

1. **High impact**: Comprehensions, f-strings, pathlib, dataclasses, walrus operator
2. **Medium impact**: match/case, itertools, functools.cache, context managers
3. **Medium impact**: StrEnum, tomllib, typing.Self (3.11+)
4. **Low impact**: Testing patterns, async patterns, class design (larger refactors)

> **Rule**: Only suggest simplification when it improves readability *and* doesn't reduce debuggability. Avoid over-condensing complex logic into single expressions.

## 13. Django / FastAPI Simplifications

| Pattern | Before | After |
|---------|--------|-------|
| Manual queryset filtering | Multiple `.filter()` chains with if/else | `Q` objects or `django-filter` |
| Function-based views | Long `if request.method ==` chains | Class-based views or `@api_view` decorator (DRF) |
| Manual serialization | Dict comprehension for JSON response | DRF `ModelSerializer` or Pydantic model |
| Manual form validation | `if form.is_valid(): ... else:` | DRF serializer validation / Pydantic `@validator` |
| Manual pagination | Slicing querysets manually | DRF pagination classes / `Paginator` |
| FastAPI manual validation | `if not isinstance(x, int): raise` | Pydantic model as parameter type |
| FastAPI manual deps | Repeated auth check in every endpoint | `Depends()` injection |
