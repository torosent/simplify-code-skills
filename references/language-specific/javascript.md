# JavaScript / TypeScript — Code Simplification Patterns

> **Scope**: ES2020–ES2024, TypeScript 5.x  
> **Usage**: AI agent detects verbose patterns (Before) and suggests concise alternatives (After).

---

## 1. Optional Chaining & Nullish Coalescing

| Before | After |
|--------|-------|
| `x && x.y && x.y.z` | `x?.y?.z` |
| `x !== null && x !== undefined ? x : def` | `x ?? def` |
| `if (obj.method) { obj.method() }` | `obj.method?.()` |
| `arr && arr[0]` | `arr?.[0]` |
| `x != null ? x : (x = val)` | `x ??= val` |
| `x \|\| default` (falsy 0/'' treated as missing) | `x ?? default` (only null/undefined) ⚠️ **Not equivalent**: `\|\|` treats `0`, `""`, `false`, `NaN` as falsy (uses default); `??` only triggers on `null`/`undefined`. Verify the intent before converting. |
| `x = x \|\| y` | `x \|\|= y` |
| `x = x && y` | `x &&= y` |

## 2. Destructuring

| Before | After |
|--------|-------|
| `const x = obj.x; const y = obj.y;` | `const { x, y } = obj` |
| `const first = arr[0]; const second = arr[1];` | `const [first, second] = arr` |
| `const b = obj.a.b;` | `const { a: { b } } = obj` |
| `const x = obj.x !== undefined ? obj.x : 0;` | `const { x = 0 } = obj` |
| `const a = obj.a; const rest = omit(obj, 'a');` | `const { a, ...rest } = obj` |
| `function f(opts) { const x = opts.x; }` | `function f({ x, y }) {}` |
| `const oldName = obj.x;` | `const { x: newName } = obj` |
| `const tmp = a; a = b; b = tmp;` | `[a, b] = [b, a]` |

## 3. Spread & Rest

| Before | After |
|--------|-------|
| `Object.assign({}, a, b)` | `{ ...a, ...b }` |
| `arr1.concat(arr2)` | `[...arr1, ...arr2]` |
| `arr.slice()` | `[...arr]` |
| `function f() { var args = [].slice.call(arguments); }` | `function f(...args) {}` |
| `const o = Object.assign({}, base); if (cond) Object.assign(o, extras);` | `{ ...base, ...(cond && extras) }` |
| `items.forEach(i => arr.push(i))` | `arr.push(...items)` |

## 4. Array Methods vs Loops

| Before | After |
|--------|-------|
| `for` loop building new array | `.map(x => ...)` |
| `for` loop with `if` pushing to array | `.filter(x => ...)` |
| `for` loop searching for item | `.find(x => ...)` / `.findIndex()` |
| `for` loop with boolean flag | `.some()` / `.every()` / `.includes()` |
| `for` loop accumulating value | `.reduce((acc, x) => ..., init)` |
| Nested array flatten | `arr.flat(depth)` / `arr.flatMap(fn)` |
| Manual grouping loop | `Object.groupBy(arr, fn)` *(ES2024)* |
| `arr[arr.length - 1]` | `arr.at(-1)` |
| `arr.sort()` (mutates) | `arr.toSorted()` *(ES2023, non-mutating)* |
| `arr.reverse()` (mutates) | `arr.toReversed()` *(ES2023)* |
| `arr.splice(i, 1)` (mutates) | `arr.toSpliced(i, 1)` *(ES2023)* |
| `arr.filter((v, i, a) => a.indexOf(v) === i)` | `[...new Set(arr)]` |
| `new Array(n).fill(0).map((_, i) => i)` | `Array.from({ length: n }, (_, i) => i)` |
| `for` + `Object.entries` → new obj | `Object.fromEntries(entries.map(...))` |

## 5. Object Methods

| Before | After |
|--------|-------|
| `for (k in obj) { if (obj.hasOwnProperty(k)) ... }` | `for (const k of Object.keys(obj))` or `Object.entries(obj)` |
| `obj.hasOwnProperty(k)` | `Object.hasOwn(obj, k)` *(ES2022)* |
| `JSON.parse(JSON.stringify(obj))` | `structuredClone(obj)` *(deep clone)* |
| Manual object filter loop | `Object.fromEntries(Object.entries(obj).filter(...))` |
| Manual key↔value swap | `Object.fromEntries(Object.entries(obj).map(([k,v]) => [v,k]))` |

## 6. Template Literals

| Before | After |
|--------|-------|
| `'Hello ' + name + '!'` | `` `Hello ${name}!` `` |
| `'line1\nline2\nline3'` | `` `line1↵line2↵line3` `` (actual newlines) |
| String building for SQL/GQL | Tagged templates: `` sql`SELECT * FROM ${table}` `` |
| Escaped regex string `'\\d+'` | `` String.raw`\d+` `` |

## 7. Arrow Functions & Shorthand

| Before | After |
|--------|-------|
| `function(x) { return x * 2; }` | `x => x * 2` |
| `x => { return { key: x }; }` | `x => ({ key: x })` |
| `{ method: function() {} }` | `{ method() {} }` |
| `{ x: x, y: y }` | `{ x, y }` |
| `var key = 'id'; var o = {}; o[key] = 1;` | `{ [key]: 1 }` |

## 8. Async/Await vs Promise Chains

| Before | After |
|--------|-------|
| `.then(a => ...).then(b => ...).catch(e => ...)` | `try { const a = await ...; const b = await ...; } catch(e) {}` |
| Sequential independent awaits | `const [a, b] = await Promise.all([fa(), fb()])` |
| Need all results even if some fail | `await Promise.allSettled([...])` |
| First successful result | `await Promise.any([...])` |
| Manual promise constructor for deferred | `Promise.withResolvers()` *(ES2024)* |
| `async function f() { return val; }` (unnecessary async) | `function f() { return val; }` |
| Manual abort flag | `AbortController` + signal |
| `for (const url of urls) { await fetch(url) }` (async iterable) | `for await (const chunk of stream)` |

## 9. Modern Control Flow

| Before | After |
|--------|-------|
| Long if/else chain on same value | Object lookup: `const map = { a: 1, b: 2 }; return map[val]` |
| `for (let i = 0; i < arr.length; i++)` | `for (const v of arr)` |
| `for` with index needed | `for (const [i, v] of arr.entries())` |
| `for (const k in obj)` (includes prototype) | `for (const k of Object.keys(obj))` |

## 10. Class Features (ES2022+)

| Before | After |
|--------|-------|
| `this._secret = val` (convention) | `#secret = val` (private field) |
| Underscore private method | `#privateMethod() {}` |
| Complex constructor-only init | Class field declarations: `count = 0` |
| Static setup in separate IIFE | `static { ... }` init block |
| Manual weak caching | `WeakRef` + `FinalizationRegistry` |

## 11. TypeScript-Specific

| Before | After |
|--------|-------|
| `const x = expr as Type` (widen then narrow) | `const x: Type = expr` (annotation) |
| Type assertion losing narrowing | `satisfies` *(TS 4.9)*: `const cfg = { ... } satisfies Config` |
| `let x: 'a' \| 'b' = 'a' as const` | `const x = 'a' as const` (literal type) |
| Complex generic conditionals | Discriminated unions: `type Shape = Circle \| Rect` |
| Manual partial/pick types | `Partial<T>`, `Pick<T, K>`, `Omit<T, K>`, `Record<K, V>`, `ReturnType<F>`, `Parameters<F>` |
| Manual string pattern types | Template literal types: `` type Route = `/${string}` `` |
| Manual mapped type keys | `as` clause: `{ [K in keys as NewK]: V }` |
| Manual resource cleanup (try/finally) | `using` declaration *(TS 5.2)*: `using file = openFile()` |
| Unwanted inference leaking | `NoInfer<T>` *(TS 5.4)* |
| Manual type guard functions | Inferred type predicates *(TS 5.5)* |
| Many type params `<A, B, C>` | Reduce: infer where possible |
| `typeof x === 'string'` repeated | `'prop' in obj` narrowing |
| Manual runtime validation + type duplication | Zod / Valibot schema → `z.infer<typeof schema>` |

## 12. React / Next.js Simplifications

| Pattern | Before | After |
|---------|--------|-------|
| Class component | `class Comp extends React.Component` with state/lifecycle | Function component with hooks |
| Multiple useState | `const [a, setA] = useState(); const [b, setB] = useState();` (related state) | `useReducer` or single state object |
| Prop drilling | Passing props through 3+ levels | `useContext` or state management |
| useEffect for data | `useEffect(() => { fetch(...).then(...) }, [])` | React Query / SWR / `use()` hook (React 19) |
| Manual memoization | Inline `useMemo`/`useCallback` everywhere | React Compiler (React 19) auto-memoization |
| getServerSideProps | Next.js Pages Router SSR | Next.js App Router Server Components (direct async) |
| API route handler | `export default function handler(req, res)` | `export async function GET(request)` (App Router) |

## 13. Module & Import Patterns

| Before | After |
|--------|-------|
| `const x = require('x')` | `import x from 'x'` |
| Conditional require | `const mod = await import('./mod')` |
| `module.exports = { a }; // then import + re-export` | `export { a } from './mod'` |
| `const data = require('./data.json')` | `import data from './data.json' with { type: 'json' }` |
| Many named imports from subfolder | Barrel: `export * from './sub'` in index.ts ⚠️ Barrel exports risk circular dependencies and can hurt tree-shaking — bundlers may include unused modules. Use with caution in large projects. |
| `import { a, b, c, d } from './utils'` (many) | `import * as utils from './utils'` ⚠️ Namespace imports (`import *`) defeat tree-shaking in most bundlers — prefer named imports for production builds. |

## 14. Error Handling

| Before | After |
|--------|-------|
| Giant try/catch around everything | Targeted try/catch around fallible ops only |
| `if (e.constructor.name === 'TypeError')` | `if (e instanceof TypeError)` |
| Plain `throw new Error(msg)` losing context | `throw new Error(msg, { cause: origErr })` *(ES2022)* |
| Custom error without proper chain | `class AppError extends Error { constructor(m, opts) { super(m, opts); this.name = 'AppError'; } }` |
| `.catch()` on every promise | Single try/catch with `await` |

## 15. Regex Modernization

| Before | After |
|--------|-------|
| `const m = /(\d+)-(\d+)/.exec(s); m[1], m[2]` | `/(?<year>\d+)-(?<month>\d+)/.exec(s).groups.year` |
| `/[\s\S]*/` to match newlines | `/pattern/s` (dotAll flag) |
| `while ((m = re.exec(s)) !== null) { ... }` | `for (const m of s.matchAll(re))` |
| `/[a-zA-Z]/` for letters | `/\p{Letter}/u` (Unicode property escape) |
| Manual match position tracking | `/pattern/d` flag for `.indices` *(ES2022)* |
| `(?=prefix)` only (no lookbehind) | `(?<=prefix)pattern` (lookbehind) |

## 15. Set Methods (ES2024)

| Before | After |
|--------|-------|
| Manual array intersection via filter+includes | `setA.intersection(setB)` |
| Manual array union via concat+dedup | `setA.union(setB)` |
| Manual array difference via filter+!includes | `setA.difference(setB)` |

## 16. Iterator Helpers (ES2025)

| Before | After |
|--------|-------|
| `arr.filter(fn).map(fn).slice(0, 5)` (eager, intermediate arrays) | `arr.values().filter(fn).map(fn).take(5).toArray()` — lazy iteration without intermediate arrays |

## Detection Priority
1. **High**: Nested null checks → Optional chaining (?.)
2. **High**: Promise chains → async/await
3. **High**: Manual loops → Array methods (map/filter/reduce)
4. **Medium**: Object.assign → Spread operator
5. **Medium**: var → const/let
6. **Medium**: String concatenation → Template literals
7. **Low**: Function expressions → Arrow functions
8. **Low**: CommonJS require → ES import
