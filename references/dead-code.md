# Dead Code Detection Reference

Patterns and strategies for identifying unused, unreachable, and obsolete code.

## Unused Imports

| Language | Pattern | Detection |
|---|---|---|
| Python | `import \w+` / `from \w+ import \w+` not referenced elsewhere in file | `grep -n '^import\|^from .* import' <file>` then check each imported name |
| JS/TS | `import .* from` not referenced | `grep -n '^import ' <file>` then verify each binding is used |
| Java | `import .*` not referenced | `grep -n '^import ' <file>` then verify class name appears in code |
| C# | `using .*` not referenced | `grep -n '^using ' <file>` then verify namespace types are used |
| Go | Compiler enforces — but check `_ "pkg"` blank imports | `grep -n '_ "' <file>` for intentional suppression |

### Detection Strategy

For each import statement:
1. Extract the imported name(s)
2. Search the rest of the file for any reference to those names
3. If no reference found, flag as unused

```bash
# Python: list imports and check usage
grep -n '^import \|^from .* import ' <file>

# JS/TS: list imports
grep -n '^import ' <file>

# Java: list imports
grep -n '^import ' <file>

# C#: list usings
grep -n '^using ' <file>
```

## Unused Variables/Fields

| Language | Pattern | Detection |
|---|---|---|
| All | Variable assigned but never read | Search for assignment, then verify the variable is referenced after |
| Go | Compiler enforces — but check `_ =` suppression | `grep -n '_ =' <file>` |
| Python | Variables prefixed with `_` by convention (intentionally unused) | `grep -n '\b_\w* =' <file>` |
| JS/TS | `const`/`let`/`var` declared but unreferenced | `grep -n 'const \|let \|var ' <file>` then verify usage |
| C# | Private fields never accessed | `grep -n 'private .* _' <file>` then verify usage |
| Java | Private fields/locals never accessed | `grep -n 'private \|final ' <file>` then verify usage |

### Detection Strategy

```bash
# Find variable declarations
grep -nE '(const |let |var |val |:=)' <file>

# For each variable, check if it's referenced beyond its declaration
# Example: check if 'myVar' is used after declaration
grep -c 'myVar' <file>
```

**Watch for false positives:**
- Variables used in string interpolation or templates
- Variables passed to reflection-based APIs
- Variables used in serialization/deserialization
- Destructured variables where only some bindings are used

## Unreachable Code

### Code After Terminating Statements

Code appearing after these statements is unreachable:

| Statement | Languages |
|---|---|
| `return` | All |
| `throw` / `raise` | C#, Java, JS/TS, Python |
| `break` | All |
| `continue` | All |
| `os.Exit()` / `System.exit()` | Go, Java |
| `panic()` | Go |
| `process.exit()` | JS/TS |

```bash
# Find code after return statements (same block)
grep -nA2 'return ' <file> | grep -v '^--$\|^\s*}\s*$\|^\s*$'

# Find code after throw/raise
grep -nA2 'throw \|raise ' <file>
```

### Always-True/False Conditions

| Pattern | Example | Issue |
|---|---|---|
| Literal true | `if True:`, `if (true)` | Body always executes, else never executes |
| Literal false | `if False:`, `if (false)` | Body never executes |
| Tautology | `if x == x`, `if 1 == 1` | Always true |
| Contradiction | `if 1 == 2`, `if x != x` | Always false |
| Type impossibility | `if (obj is string && obj is int)` | Can never be both |

```bash
# Detect literal boolean conditions
grep -nE 'if\s*\(?\s*(true|false|True|False|1\s*==\s*2|1\s*==\s*1)\s*\)?' <file>
```

### Empty Branches

| Pattern | Language | Example |
|---|---|---|
| Empty if body | C#/Java/JS/Go | `if (...) {}` |
| Pass-only except | Python | `except: pass` or `except Exception: pass` |
| Empty catch | C#/Java | `catch (Exception e) {}` |
| Empty then/else | All | Conditional with no meaningful action |

```bash
# Empty if blocks
grep -nE 'if\s*\(.*\)\s*\{\s*\}' <file>

# Python pass-only handlers
grep -nA1 'except' <file> | grep 'pass'

# Empty catch blocks (C#/Java)
grep -nE 'catch\s*\(.*\)\s*\{\s*\}' <file>
```

### No-Op Catch Blocks

Catch blocks that swallow exceptions silently are a special case — they hide errors:

```bash
# Catch blocks with only a comment or empty body
grep -nA3 'catch\s*(' <file> | grep -E '^\s*\}\s*$|//.*ignore|//.*swallow'

# Python bare except
grep -n 'except:' <file>
```

## Commented-Out Code

### Large Blocks of Commented Code

More than 3 consecutive lines of code-like comments indicate dead code that should be removed:

```bash
# Detect commented-out code patterns
grep -nE '//\s*(if|for|while|return|var|let|const|func|def|class|import|public|private)\b' <file>

# Python commented-out code
grep -nE '#\s*(if|for|while|return|def|class|import|from)\b' <file>

# Multi-line comment blocks containing code
grep -nE '/\*.*\b(if|for|while|return|class)\b' <file>
```

### Stale TODO/FIXME Comments

```bash
# Find TODO/FIXME/HACK/XXX comments
grep -rn 'TODO\|FIXME\|HACK\|XXX' <dir>
```

**Red flag:** TODO comments in code that hasn't changed in months or years — they indicate abandoned intentions.

## Unused Functions/Methods

### Private/Unexported Functions

Functions that are not accessible outside their module and not called within it:

```bash
# C#: find private methods
grep -n 'private.*(' <file>

# Java: find private methods
grep -n 'private.*(' <file>

# Go: find unexported functions (lowercase start)
grep -n '^func [a-z]' <file>

# Python: find "private" functions (underscore prefix)
grep -n 'def _[^_]' <file>

# Then verify each is called somewhere in the project
grep -rn '<function_name>' <dir>
```

### Test Helper Functions

```bash
# Find test helper functions not used in any test
grep -n 'func.*Helper\|def.*helper\|function.*helper' <test_file>
```

## Dead Parameters

### Parameters Never Used in Function Body

```bash
# Find function definitions and check each parameter
# Look for parameters that don't appear in the function body
grep -nE '(def |func |function )\w+\(' <file>
```

**Detection approach:**
1. Parse the function signature to extract parameter names
2. Search the function body for each parameter name
3. If a parameter never appears in the body, flag it

### Parameters Always Passed the Same Value

This requires call-site analysis:

```bash
# Find all calls to a specific function
grep -rn '<function_name>(' <dir>
```

If every call site passes the same constant for a parameter, the parameter can be replaced with that constant inside the function.

## Prioritization

| Category | Impact | Action |
|---|---|---|
| Unused imports | Low | Remove — zero risk, improves clarity |
| Commented-out code | Low | Remove — use version control instead |
| Unused variables | Medium | Remove — may indicate logic errors |
| Unreachable code | Medium | Remove — may indicate bugs |
| Empty catch blocks | High | Review — likely hiding errors |
| Unused functions | Medium | Remove after confirming no reflection/dynamic usage |
| Dead parameters | Low | Remove — but check interface contracts first |
