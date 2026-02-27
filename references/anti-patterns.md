# Anti-Patterns Reference

Common code smells and anti-patterns with detection strategies and simplification approaches.

## Anti-Patterns Catalog

| Anti-Pattern | Detection Strategy | Simplification |
|---|---|---|
| God Class/Function | >500 lines, >20 methods, touches many domains | Extract classes/functions by responsibility |
| Feature Envy | Method uses more fields from another class than its own | Move method to the class it envies |
| Primitive Obsession | Related primitives passed together (x, y, width, height) | Introduce value objects/records |
| Long Parameter List | >4 parameters in function signature | Introduce parameter object |
| Data Clumps | Same group of fields/params appear repeatedly | Extract class/struct/record |
| Switch/Match Sprawl | Large switch on type/enum repeated in multiple places | Replace with polymorphism or strategy pattern |
| Shotgun Surgery | One change requires edits in many unrelated files | Consolidate related logic |
| Speculative Generality | Abstract class with single subclass, unused interfaces | Remove premature abstraction |
| Factory-of-Factories | Multiple layers of indirection for simple creation | Direct construction or simple factory |
| Boolean Blindness | Functions taking 2+ boolean parameters | Replace with enum/options object |
| Magic Numbers/Strings | Hardcoded values without explanation | Extract named constants |
| Arrow Code | Deeply nested if/else forming arrow shape | Guard clauses (early return) |
| Callback Hell | Deeply nested callbacks | async/await or promise chains |
| Copy-Paste Code | Near-identical code blocks | Extract shared function/method |
| Unnecessary Comments | Comments restating what code already says | Remove; improve naming instead |

## Detection Patterns

### God Class/Function

```bash
# Find large files (likely god classes)
find . -name '*.py' -o -name '*.cs' -o -name '*.java' -o -name '*.go' -o -name '*.ts' | xargs wc -l | sort -rn | head -20

# Count methods in a class (C#/Java)
grep -c '(public|private|protected)\s\+\w\+\s\+\w\+\s*(' <file>

# Count functions in a module (Python)
grep -c '^\s*def ' <file>
```

**Indicators:** Class touches multiple unrelated domains (database + UI + validation), has many unrelated fields, or requires importing many unrelated modules.

### Feature Envy

Look for methods that reference another object's fields/methods more than their own:

```bash
# Find methods with heavy external object usage
grep -n 'other\.\|self\._\|this\.' <file>
```

**Manual check:** In a method body, count references to `self`/`this` fields vs. references to fields of passed-in objects. If external references dominate, the method may belong elsewhere.

### Primitive Obsession

```bash
# Find functions with multiple same-type parameters (e.g., multiple strings or ints)
grep -nE '\(.*string.*string.*string|int.*int.*int|float.*float.*float' <file>

# Find repeated groups of related parameters across functions
grep -nE '(x, y|width, height|lat, lng|start, end|min, max)' <file>
```

### Long Parameter List

```bash
# Find functions with 5+ parameters (count commas in signature)
grep -nE '\([^)]*,[^)]*,[^)]*,[^)]*,[^)]*\)' <file>
```

### Data Clumps

Search for the same group of fields appearing in multiple places:

```bash
# Find repeated field groups in class definitions
grep -nE '(firstName.*lastName.*email|host.*port.*username.*password)' <file>
```

**Manual check:** If 3+ fields are always used together across multiple methods or classes, they should be extracted into a dedicated type.

### Switch/Match Sprawl

```bash
# Find large switch statements
grep -n 'switch\|case ' <file> | head -30

# Find pattern matching sprawl (C#)
grep -n 'switch.*{' <file>

# Find match statements (Python)
grep -n 'match ' <file>
```

**Red flag:** The same switch/match on the same type appears in multiple methods or files.

### Shotgun Surgery

No single grep pattern; detected by analyzing change impact:

- A feature change requires editing 5+ unrelated files
- Adding a new enum value requires updates in many switch statements
- Similar logic is scattered across layers (controller, service, repository all have the same conditional)

### Speculative Generality

```bash
# Find abstract classes with few implementations (C#/Java)
grep -rn 'abstract class\|interface ' <dir> | head -20

# Check implementation count
grep -rn 'extends <AbstractClass>\|implements <Interface>' <dir>

# Find unused interfaces (interfaces with 0-1 implementations)
grep -rl 'interface I' <dir>
```

**Red flag:** Abstract class with exactly one subclass, interface with one implementation, unused generic type parameters.

### Factory-of-Factories

```bash
# Find factory classes
grep -rn 'Factory' <dir> | grep -i 'class\|interface'

# Look for multiple levels of factory indirection
grep -rn 'FactoryFactory\|ProviderFactory\|BuilderFactory' <dir>
```

### Boolean Blindness

```bash
# Find functions with multiple boolean parameters
grep -nE '\(.*bool.*bool|.*boolean.*boolean|.*True.*True|.*False.*False' <file>

# Find calls with multiple true/false literals
grep -nE '\(true, true\|false, true\|true, false\|false, false' <file>
```

**Red flag:** Call sites like `createUser("John", true, false, true)` where the booleans' meaning is unclear without reading the function signature.

### Magic Numbers/Strings

```bash
# Find hardcoded numbers in logic (excluding 0, 1, -1)
grep -nE '== [2-9][0-9]*|> [2-9][0-9]*|< [2-9][0-9]*|\* [2-9][0-9]*' <file>

# Find hardcoded strings in logic
grep -nE '== ".*"|\.equals\(".*"\)' <file>

# Exclude constants definitions and imports
grep -nE '[^A-Z_]=[[:space:]]*[0-9]{2,}' <file>
```

### Arrow Code

```bash
# Detect deeply indented code (4+ levels)
grep -n '^\s\{16,\}' <file>

# Look for nested if/else chains
grep -c '^\s*if\|^\s*else' <file>
```

### Callback Hell

```bash
# JavaScript/TypeScript: nested callbacks
grep -nE 'function\s*\(' <file> | head -20
grep -nE '=>\s*{' <file> | head -20

# Look for deep indentation in JS files
grep -n '^\s\{16,\}' <file>
```

### Copy-Paste Code

No single grep pattern; detected by:

- Searching for identical or near-identical code blocks
- Looking for functions with very similar structure and logic
- `grep -c '<distinctive_line>' <dir>` to find duplicate occurrences

### Unnecessary Comments

```bash
# Find comments that likely restate the code
grep -nE '//\s*(set|get|return|increment|decrement|initialize|create|update|delete)\s' <file>

# Find trivial comments
grep -nE '//\s*(constructor|default|TODO: implement)$' <file>
```

**Examples of unnecessary comments:**
```
i++; // increment i
return result; // return the result
this.name = name; // set the name
```
