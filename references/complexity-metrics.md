# Complexity Metrics Reference

Thresholds and detection patterns for identifying overly complex code.

## Thresholds Table

| Metric | Threshold | Severity | Notes |
|---|---|---|---|
| Function length | >50 lines | High | Likely doing too much; extract methods |
| Function length | >30 lines | Medium | Review for extraction opportunities |
| Nesting depth | >3 levels | High | Flatten with guard clauses or extraction |
| Nesting depth | >2 levels | Medium | Consider restructuring |
| Parameter count | >5 | High | Introduce parameter object |
| Parameter count | >3 | Medium | Review for grouping opportunities |
| Class/module length | >500 lines | High | Likely a god class; split by responsibility |
| Class/module length | >300 lines | Medium | Review for single responsibility |
| Methods per class | >20 | High | Class has too many responsibilities |
| Cyclomatic complexity | >10 | High | Too many branching paths |
| Cyclomatic complexity | >5 | Medium | Consider simplifying conditionals |

## Detection Patterns

### Deep Nesting

Look for multiple levels of indentation with control flow statements. Four or more levels of `{`, `if`, `for`, `while`, or `try` indicate excessive nesting.

**Grep patterns:**

```bash
# Detect 4+ levels of indentation (spaces)
grep -n '^\s\{16,\}' <file>

# Detect nested control flow (rough heuristic)
grep -n 'if\|for\|while\|try' <file> | head -50
```

**What to look for:**
- Nested `if` inside `for` inside `if` inside `try`
- Arrow-shaped code (indentation increases then decreases)
- Nested callbacks or promise chains

### Long Functions

Use `view` with line counting between function boundaries.

```bash
# Count lines per function (rough)
grep -n 'def \|func \|function \|public \|private \|protected ' <file>
```

Then use `view` with line ranges to measure the span between consecutive function definitions.

### Large Files

```bash
# Find source files exceeding 300 lines
find . -name '*.py' -o -name '*.cs' -o -name '*.java' -o -name '*.go' -o -name '*.ts' -o -name '*.js' | xargs wc -l | sort -rn | head -20
```

### Long Parameter Lists

```bash
# Detect functions with many commas in signature (5+ parameters)
grep -n '(.*, .*, .*, .*, .*)' <file>
```

### Cognitive Complexity Indicators

These patterns add disproportionate mental load:

| Indicator | Example | Why It's Complex |
|---|---|---|
| Nested ternaries | `a ? b ? c : d : e` | Requires mental stack to parse |
| Nested lambdas | `x => y => z => ...` | Hard to trace data flow |
| Deeply chained calls | `a.b().c().d().e().f()` | Hard to debug, unclear intermediate types |
| Boolean expressions with mixed operators | `a && b \|\| c && !d` | Ambiguous without parentheses |
| Multiple return points in nested blocks | `if { if { return } return } return` | Hard to trace which return executes |

## Language-Specific Function Boundaries

Use these patterns to identify function start/end boundaries for line counting:

### C# / Java

```bash
# Function start
grep -nE '(public|private|protected|internal|static)\s+\w+\s+\w+\s*\(' <file>

# Function end (approximate): closing brace at method-level indentation
grep -n '^\s\{4\}}' <file>
```

### Python

```bash
# Function start
grep -n 'def ' <file>

# Function boundaries are the next `def`, `class`, or file end
# Use dedent detection: next line at same or lower indentation level
```

### Go

```bash
# Function start
grep -n '^func ' <file>

# Function end: closing brace at column 0
grep -n '^}' <file>
```

### JavaScript / TypeScript

```bash
# Function start (multiple patterns)
grep -nE '(function |=> |const \w+ = \(|async function )' <file>

# Named exports
grep -nE 'export (default )?(function|const|class) ' <file>
```

## Applying Thresholds

When scanning a file:

1. **Identify all functions/methods** using language-specific boundary patterns
2. **Count lines** between boundaries for function length
3. **Measure indentation depth** within each function for nesting
4. **Count parameters** in each function signature
5. **Report findings** using the severity levels from the thresholds table

Prioritize High severity findings first, then Medium. Group findings by file for easier review.
