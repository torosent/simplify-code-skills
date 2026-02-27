# C# Code Simplification Patterns (up to C# 13 / .NET 9)

> Reference for AI agents: detect verbose patterns (Before) and suggest modern alternatives (After).

---

## 1. LINQ vs Manual Loops

| Pattern | Before | After |
|---------|--------|-------|
| Filter | `var r = new List<T>(); foreach (var x in src) if (x.IsActive) r.Add(x);` | `var r = src.Where(x => x.IsActive).ToList();` |
| Map | `var r = new List<string>(); foreach (var x in src) r.Add(x.Name);` | `var r = src.Select(x => x.Name).ToList();` |
| Find | `T r = null; foreach (var x in src) if (x.Id == id) { r = x; break; }` | `var r = src.FirstOrDefault(x => x.Id == id);` |
| Any check | `bool found = false; foreach (var x in src) if (x.IsValid) { found = true; break; }` | `bool found = src.Any(x => x.IsValid);` |
| All check | `bool all = true; foreach (var x in src) if (!x.Ok) { all = false; break; }` | `bool all = src.All(x => x.Ok);` |
| Count | `int c = 0; foreach (var x in src) if (x.Active) c++;` | `int c = src.Count(x => x.Active);` |
| Aggregate | `int sum = 0; foreach (var x in src) sum += x.Val;` | `int sum = src.Sum(x => x.Val);` or `.Aggregate(0, (a, x) => a + x.Val)` |
| Distinct | `var seen = new HashSet<int>(); var r = new List<T>(); foreach (var x in src) if (seen.Add(x.Key)) r.Add(x);` | `var r = src.DistinctBy(x => x.Key).ToList();` |
| GroupBy | Manual dictionary grouping loop | `var groups = src.GroupBy(x => x.Category);` |
| Sort | `list.Sort((a, b) => a.Name.CompareTo(b.Name));` | `var r = src.OrderBy(x => x.Name).ThenBy(x => x.Age);` |
| ToDictionary | `var d = new Dictionary<int,T>(); foreach (var x in src) d[x.Id] = x;` | `var d = src.ToDictionary(x => x.Id);` |
| Flatten | `foreach (var list in lists) foreach (var item in list) result.Add(item);` | `var result = lists.SelectMany(x => x).ToList();` |
| Min/Max | Manual loop tracking min/max | `var best = src.MaxBy(x => x.Score);` |
| Chunk | Manual index-based batching loop | `var batches = src.Chunk(100);` |

## 2. Pattern Matching (C# 7–12)

| Pattern | Before | After |
|---------|--------|-------|
| Type check + cast | `if (obj is Circle) { var c = (Circle)obj; use(c); }` | `if (obj is Circle c) { use(c); }` |
| Type switch | `if (s is A a) ... else if (s is B b) ...` | `var r = s switch { A a => ..., B b => ..., _ => ... };` |
| Null check | `if (x == null)` / `if (x != null)` | `if (x is null)` / `if (x is not null)` |
| Range check | `if (x >= 0 && x <= 100)` | `if (x is >= 0 and <= 100)` |
| Property pattern | `if (p.Age > 18 && p.Country == "US")` | `if (p is { Age: > 18, Country: "US" })` |
| List pattern | `if (a.Length > 0 && a[^1] == 0)` | `if (a is [.., 0])` |
| Tuple switch | Nested if/else on two state variables | `(state, action) switch { (S.Locked, A.Coin) => S.Unlocked, ... }` |
| Combining | `if (x != null && x is not string && x is > 0)` | `if (x is not null and not string and > 0)` |

## 3. Records & Data Types

| Pattern | Before | After |
|---------|--------|-------|
| POCO | Class with manual `Equals`, `GetHashCode`, `ToString`, constructor | `record Person(string Name, int Age);` |
| Mutable DTO | Class with get/set properties | `record struct Point(double X, double Y);` |
| Immutable copy | Manual clone + change fields | `var p2 = p1 with { Name = "New" };` |
| Deconstruction | Manual `void Deconstruct(out ...)` | Positional records get deconstruction free: `var (name, age) = person;` |

## 4. Modern Syntax Features

| Pattern | Before | After |
|---------|--------|-------|
| Namespace | `namespace Foo { class Bar { } }` | `namespace Foo; class Bar { }` |
| Global usings | `using System.Linq;` in every file | `global using System.Linq;` in one file |
| Entry point | `class Program { static void Main(string[] args) { } }` | Top-level: `Console.WriteLine("Hello");` |
| Target-typed new | `List<string> list = new List<string>();` | `List<string> list = new();` or `List<string> list = [];` |
| String building | `string.Format("{0} is {1}", name, age)` | `$"{name} is {age}"` |
| Raw strings | Escaped `"He said \"hi\""` | `"""He said "hi" """` |
| Null-conditional | `if (obj != null) obj.Method();` | `obj?.Method();` |
| Null-coalescing | `if (x == null) x = defaultVal;` | `x ??= defaultVal;` |
| Null chain | `var z = a != null && a.B != null ? a.B.C : null;` | `var z = a?.B?.C;` |
| Using (dispose) | `using (var s = new Stream()) { ... }` | `using var s = new Stream();` |
| Collection expr | `new List<int> { 1, 2, 3 }` | `List<int> items = [1, 2, 3];` |
| Primary ctor | Class with ctor + field assignment for DI | `class MyService(ILogger logger, IRepo repo) { }` |

## 5. Async Simplifications

| Pattern | Before | After |
|---------|--------|-------|
| Blocking | `var r = GetAsync().Result;` | `var r = await GetAsync();` |
| Unnecessary wrapper | `async Task<int> F() { return await OtherAsync(); }` | `Task<int> F() => OtherAsync();` ⚠️ See warning below |
| Sequential awaits | `var a = await F1(); var b = await F2();` (independent) | `var t1 = F1(); var t2 = F2(); await Task.WhenAll(t1, t2); var a = t1.Result; var b = t2.Result;` |

> ⚠️ **Async elision warning**: Removing `async`/`await` from a wrapper method changes exception propagation behavior — exceptions are thrown at the call site rather than when the task is awaited, and stack traces differ. Only safe when no `try`/`catch`/`using` blocks wrap the call.
| Sync collection | `var items = await LoadAllAsync(); foreach (var i in items) ...` | `await foreach (var i in LoadAsyncStream()) ...` |
| ConfigureAwait | Verbose `ConfigureAwait(false)` on every await in libraries | Use `[assembly: ConfigureAwait(ConfigureAwaitOptions.None)]` or project-level setting |

## 6. Expression-Bodied Members

| Pattern | Before | After |
|---------|--------|-------|
| Method | `int GetArea() { return w * h; }` | `int GetArea() => w * h;` |
| Property | `string Name { get { return _name; } }` | `string Name => _name;` |
| ToString | `override string ToString() { return $"({X},{Y})"; }` | `override string ToString() => $"({X},{Y})";` |
| Operator | `public static bool operator ==(A a, A b) { return a.Equals(b); }` | `public static bool operator ==(A a, A b) => a.Equals(b);` |

## 7. Span/Memory & Performance

| Pattern | Before | After |
|---------|--------|-------|
| Substring | `string sub = s.Substring(2, 5);` | `ReadOnlySpan<char> sub = s.AsSpan(2, 5);` |
| Split first | `string first = s.Split(',')[0];` | `var first = s.AsSpan(0, s.IndexOf(','));` |
| Array copy | `Array.Copy(src, dst, len);` | `src.AsSpan(0, len).CopyTo(dst);` |
| Const strings | `static readonly string[] Items = { "a", "b" };` | `static ReadOnlySpan<byte> Items => "ab"u8;` ⚠️ **Not equivalent** — changes semantics from string array to UTF-8 byte span. This is a performance optimization, not a simplification. |
| SearchValues | Multiple `IndexOfAny` char arrays | `private static readonly SearchValues<char> sv = SearchValues.Create("aeiou");` |

## 8. Error Handling

| Pattern | Before | After |
|---------|--------|-------|
| Rethrow | `catch (Exception ex) { throw ex; }` | `catch (Exception) { throw; }` |
| Null guard | `if (arg == null) throw new ArgumentNullException(nameof(arg));` | `ArgumentNullException.ThrowIfNull(arg);` |
| Empty guard | `if (string.IsNullOrEmpty(s)) throw ...` | `ArgumentException.ThrowIfNullOrEmpty(s);` |
| Whitespace guard | `if (string.IsNullOrWhiteSpace(s)) throw ...` | `ArgumentException.ThrowIfNullOrWhiteSpace(s);` |
| Range guard | `if (val < 0) throw new ArgumentOutOfRangeException(...)` | `ArgumentOutOfRangeException.ThrowIfNegative(val);` |

## 9. Collections & Iteration

| Pattern | Before | After |
|---------|--------|-------|
| Collection init | `var l = new List<int>(); l.Add(1); l.Add(2);` | `List<int> l = [1, 2];` |
| Spread | `var merged = list1.Concat(list2).ToList();` | `List<int> merged = [..list1, ..list2];` |
| Dict init | `var d = new Dictionary<string,int>(); d["a"]=1;` | `var d = new Dictionary<string,int> { ["a"] = 1 };` |
| String switch | Large `switch(s) { case "a": ... case "b": ... }` | `var actions = new Dictionary<string, Action> { ["a"] = DoA, ["b"] = DoB }; actions[s]();` |
| Foreach+index | `for (int i = 0; i < list.Count; i++) Use(i, list[i]);` | `foreach (var (item, i) in list.Select((x, i) => (x, i))) Use(i, item);` |
| FrozenSet/Dict | `static readonly Dictionary/HashSet` for lookup | `FrozenDictionary`/`FrozenSet` (.NET 8+) for read-heavy |

## 10. Minimal APIs (ASP.NET)

| Pattern | Before | After |
|---------|--------|-------|
| Controller | `[ApiController] [Route("api/items")] class ItemsController : ControllerBase { [HttpGet] public IActionResult Get() => Ok(db.Items); }` | `app.MapGet("/api/items", (MyDb db) => db.Items);` |
| DI setup | `services.AddScoped<IService, Service>(); services.AddSingleton<IOther, Other>();` | `builder.Services.AddScoped<IService, Service>().AddSingleton<IOther, Other>();` |
| Startup | Separate `Startup.cs` with `ConfigureServices` + `Configure` | Single `Program.cs`: `var builder = WebApplication.CreateBuilder(args); var app = builder.Build(); app.Run();` |
| Typed results | `return StatusCode(201, item);` | `return TypedResults.Created($"/items/{item.Id}", item);` |

---

## 11. C# 11 Features

| Pattern | Before | After |
|---------|--------|-------|
| Required members (C# 11+) | Manual constructor validation for required properties | `public required string Name { get; init; }` — compiler-enforced at call site |
| File-scoped types (C# 11+) | Helper class visible across assembly | `file class HelperClass { }` — visible only within the declaring file |

### Detection Priority (for agents)
1. **High impact**: LINQ replacements, records (C# 9+), pattern matching (C# 7–12), null-conditional/coalescing
2. **Medium impact**: Expression bodies, async fixes, collection expressions (C# 12+), primary constructors (C# 12+)
3. **Medium impact**: Required members (C# 11+), file-scoped types (C# 11+)
4. **Low impact**: Span optimizations, minimal API rewrites, global usings (C# 10+)

## 11. Entity Framework Core Simplifications

| Pattern | Before | After |
|---------|--------|-------|
| Load + modify + save | `var e = db.Find(id); e.Name = n; db.SaveChanges();` | `db.Users.Where(u => u.Id == id).ExecuteUpdate(s => s.SetProperty(u => u.Name, n));` (EF7+) |
| Load + delete | `var e = db.Find(id); db.Remove(e); db.SaveChanges();` | `db.Users.Where(u => u.Id == id).ExecuteDelete();` (EF7+) |
| Manual includes | Multiple `.Include()` chains | Auto-include via `modelBuilder.Navigation().AutoInclude()` |
| Raw SQL | `db.Database.ExecuteSqlRaw(...)` for simple queries | LINQ queries where possible |
| Manual mapping | `Select(x => new Dto { ... })` everywhere | AutoMapper or Mapster projections |
