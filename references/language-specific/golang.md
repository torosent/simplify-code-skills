# Go Code Simplification Patterns (Go 1.18–1.23+)

> Reference for AI code simplification agents. Detect verbose Go patterns → suggest modern, concise alternatives.

---

## 1. Error Handling Idioms

| Pattern | Before | After |
|---|---|---|
| Inline err check | `err := fn()`<br>`if err != nil { return err }` | `if err := fn(); err != nil { return err }` |
| Error wrapping | `return fmt.Errorf("failed: %v", err)` | `return fmt.Errorf("open config: %w", err)` |
| Sentinel comparison | `if err == ErrNotFound` | `if errors.Is(err, ErrNotFound)` |
| Type assertion error | `if e, ok := err.(*PathError); ok` | `var e *PathError`<br>`if errors.As(err, &e)` |
| Multi-error (1.20+) | Manual collect + return first | `return errors.Join(err1, err2, err3)` |
| Redundant else | `if err != nil { return err } else { x := 1 }` | `if err != nil { return err }`<br>`x := 1` |

## 2. Generics (Go 1.18+)

| Pattern | Before | After |
|---|---|---|
| Type-specific funcs | `func ContainsInt(s []int, v int) bool`<br>`func ContainsStr(s []string, v string) bool` | `func Contains[T comparable](s []T, v T) bool` |
| interface{} assertion | `func Print(v interface{}) { s := v.(string) }` | `func Print[T any](v T)` |
| Generic data structure | Separate `IntStack`, `StringStack` | `type Stack[T any] struct { items []T }` |
| Map/Filter/Reduce | Manual loops per type | `func Map[T, U any](s []T, f func(T) U) []U` |
| Type inference | `Contains[int](nums, 5)` | `Contains(nums, 5)` |
| Map key constraint | `func Keys(m map[string]int)` | `func Keys[K comparable, V any](m map[K]V) []K` |

## 3. Range & Iteration (Go 1.22+)

| Pattern | Before | After |
|---|---|---|
| Range over int (1.22) | `for i := 0; i < n; i++ { ... }` | `for i := range n { ... }` |
| Index not used | `for i := range s { _ = s[i]; use(s[i]) }` | `for _, v := range s { use(v) }` |
| Range-over-func (1.23) | Manual iterator struct with Next() | `func All(yield func(int, T) bool)` — `iter.Seq2[int, T]` |
| slices.All (1.23) | `for i, v := range s { ... }` | `for i, v := range slices.All(s) { ... }` ⚠️ **Not a simplification** for normal iteration — `range s` already provides index and value. `slices.All` is only useful when you need an `iter.Seq2[int, V]` to pass to iterator-consuming APIs. |
| slices.Backward (1.23) | `for i := len(s)-1; i >= 0; i--` | `for i, v := range slices.Backward(s)` |
| maps.Keys (1.23) | `keys := make([]K, 0, len(m))`<br>`for k := range m { keys = append(keys, k) }` | `for k := range maps.Keys(m)` |
| maps.Values (1.23) | Manual collect values loop | `for v := range maps.Values(m)` |

## 4. Slices & Maps Package (Go 1.21+)

| Pattern | Before | After |
|---|---|---|
| Contains check | `for _, v := range s { if v == x { return true } }` | `slices.Contains(s, x)` |
| Sort slice | `sort.Slice(s, func(i,j int) bool { return s[i]<s[j] })` | `slices.Sort(s)` |
| Sort custom | `sort.Slice(s, func(i,j int) bool { return s[i].Name < s[j].Name })` | `slices.SortFunc(s, func(a,b T) int { return cmp.Compare(a.Name, b.Name) })` |
| Find index | Manual loop to find index | `slices.Index(s, x)` |
| Min/Max | Manual loop tracking min | `slices.Min(s)` / `slices.Max(s)` |
| Remove duplicates | Manual seen-map dedup | `slices.Sort(s); slices.Compact(s)` |
| Reverse | Manual swap loop | `slices.Reverse(s)` |
| Clone | `c := make([]T, len(s)); copy(c, s)` | `c := slices.Clone(s)` |
| Delete range | Manual append+shift | `s = slices.Delete(s, i, j)` |
| Binary search | Manual binary search impl | `idx, found := slices.BinarySearch(s, x)` |
| Clone map | Manual loop copy | `m2 := maps.Clone(m)` |
| Compare maps | Manual key-by-key check | `maps.Equal(m1, m2)` |
| Filter map | Loop + delete | `maps.DeleteFunc(m, func(k K, v V) bool { return v == 0 })` |

## 5. Strings & Formatting

| Pattern | Before | After |
|---|---|---|
| Loop concat | `s := ""; for _, v := range items { s += v }` | `var b strings.Builder`<br>`for _, v := range items { b.WriteString(v) }`<br>`s := b.String()` |
| Simple concat | `fmt.Sprintf("%s/%s", dir, file)` | `dir + "/" + file` (2–3 parts) |
| Join slice | Manual loop with separator | `strings.Join(parts, ", ")` |
| strings.Cut (1.18) | `i := strings.Index(s, "="); k, v := s[:i], s[i+1:]` | `k, v, ok := strings.Cut(s, "=")` |
| CutPrefix (1.20) | `if strings.HasPrefix(s, "v") { s = s[1:] }` | `s, found := strings.CutPrefix(s, "v")` |
| CutSuffix (1.20) | `if strings.HasSuffix(s, ".go") { s = s[:len(s)-3] }` | `s, found := strings.CutSuffix(s, ".go")` |
| Single conversion | `fmt.Sprintf("%d", n)` | `strconv.Itoa(n)` |
| Buffer vs Builder | `bytes.Buffer` for string-only building | `strings.Builder` (no copy, string-optimized) |

## 6. Defer Patterns

| Pattern | Before | After |
|---|---|---|
| Resource cleanup | `f, _ := os.Open(p)`<br>`// ... lots of code ...`<br>`f.Close()` | `f, err := os.Open(p)`<br>`if err != nil { return err }`<br>`defer f.Close()` |
| Mutex | `mu.Lock()`<br>`// ... code ...`<br>`mu.Unlock()` | `mu.Lock()`<br>`defer mu.Unlock()` |
| Defer in loop ⚠️ | `for _, f := range files { r, _ := os.Open(f); defer r.Close() }` | `for _, f := range files { func() { r, err := os.Open(f); if err != nil { log.Println(err); return }; defer r.Close(); process(r) }() }` |
| Capture updated val | `defer log.Println(result)` (captures early) | `defer func() { log.Println(result) }()` |

## 7. Interface Design

| Pattern | Before | After |
|---|---|---|
| Fat interface | `type Store interface { Get; Set; Delete; List; Watch; ... }` | `type Reader interface { Get }`<br>`type Writer interface { Set; Delete }` |
| Compile-time check | (runtime panic on wrong type) | `var _ Interface = (*Type)(nil)` |
| Accept/return | Accept concrete, return interface | Accept interfaces, return structs |
| Embedding | Manual delegation of 5 methods | `type ReadWriter struct { io.Reader; io.Writer }` |
| Single impl | Interface + single implementation | Remove interface; use struct directly |

## 8. Concurrency Patterns

| Pattern | Before | After |
|---|---|---|
| WaitGroup + errors | `var wg sync.WaitGroup` + manual error collection | `g, ctx := errgroup.WithContext(ctx)`<br>`g.Go(func() error { ... })`<br>`err := g.Wait()` |
| Atomic counter | `var mu sync.Mutex; mu.Lock(); count++; mu.Unlock()` | `var count atomic.Int64; count.Add(1)` |
| Lazy init | `var once sync.Once; var db *DB`<br>`func GetDB() *DB { once.Do(func(){ db = connect() }); return db }` | _(same, but pattern is correct—flag if manual bool-check used instead)_ |
| Unbounded goroutines | `for _, item := range items { go process(item) }` | `sem := make(chan struct{}, maxWorkers)`<br>`for _, item := range items { sem <- struct{}{}; go func(it T) { defer func(){ <-sem }(); process(it) }(item) }` |
| Non-blocking send | `ch <- val` (may block) | `select { case ch <- val: default: }` |
| Dedup calls | Concurrent identical requests | `singleflight.Group.Do(key, fn)` |

## 9. Struct & Type Design

| Pattern | Before | After |
|---|---|---|
| Many optional params | `func New(host string, port int, tls bool, timeout time.Duration)` | `func New(host string, opts ...Option)`<br>Functional options pattern |
| Manual enum | `const StatusOK = 0; const StatusErr = 1` | `type Status int`<br>`const ( OK Status = iota; Err )` |
| Manual delegation | Method forwarding for 5+ methods | Embed the type: `type S struct { Inner }` |
| Named returns | `func f() (result int, err error) { ... return }` (naked) | `func f() (result int, err error) { ... return result, err }` |

## 10. Testing Simplifications

| Pattern | Before | After |
|---|---|---|
| Manual teardown | `setup(); defer teardown()` with manual state | `t.Cleanup(func() { teardown() })` |
| Repeated tests | Copy-paste test with different inputs | Table-driven: `tests := []struct{ ... }{ ... }`<br>`for _, tt := range tests { t.Run(tt.name, func(t *testing.T) { ... }) }` |
| Helper without marker | `func helper(t *testing.T) { ... }` | Add `t.Helper()` as first line |
| Sequential subtests | Independent subtests running sequentially | Add `t.Parallel()` in each subtest |
| FS tests | Create temp files on disk | `fstest.MapFS{"a.txt": &fstest.MapFile{Data: []byte("hi")}}` |

## 11. Context Patterns

| Pattern | Before | After |
|---|---|---|
| Manual timeout | `timer := time.NewTimer(5*time.Second); select { case <-timer.C: ... }` | `ctx, cancel := context.WithTimeout(ctx, 5*time.Second)`<br>`defer cancel()` |
| TODO cleanup | `context.TODO()` in production code | Pass parent context from caller |
| Handler context | `context.Background()` in HTTP handler | `r.Context()` |
| AfterFunc (1.21) | Manual goroutine waiting for ctx.Done() | `context.AfterFunc(ctx, func() { cleanup() })` |

## 12. HTTP Patterns (Go 1.22+)

| Pattern | Before | After |
|---|---|---|
| Enhanced routing (1.22) | `if r.Method != "GET" { ... }`<br>+ manual path parsing | `mux.HandleFunc("GET /users/{id}", handler)` |
| JSON response | `data, _ := json.Marshal(v); w.Write(data)` | `json.NewEncoder(w).Encode(v)` |
| JSON request | `data, _ := io.ReadAll(r.Body); json.Unmarshal(data, &v)` | `json.NewDecoder(r.Body).Decode(&v)` |
| Path value (1.22) | Manual regex or split parsing | `r.PathValue("id")` |
| Middleware | Manual wrapping | `func MW(next http.Handler) http.Handler { return http.HandlerFunc(func(w, r) { ... next.ServeHTTP(w, r) }) }` |

## 13. File & I/O

| Pattern | Before | After |
|---|---|---|
| Read file | `f, _ := os.Open(p); defer f.Close(); data, _ := io.ReadAll(f)` | `data, err := os.ReadFile(p)` |
| Write file | `f, _ := os.Create(p); f.Write(data); f.Close()` | `os.WriteFile(p, data, 0644)` |
| Walk dir | `filepath.Walk(root, fn)` (follows symlinks, uses os.FileInfo) | `filepath.WalkDir(root, fn)` (faster, uses fs.DirEntry) |
| Copy streams | Manual buf read/write loop | `io.Copy(dst, src)` |
| Testable FS | Direct `os` calls | Accept `fs.FS` interface; use `os.DirFS` in prod |

## 14. Go Vet & Static Analysis Hints

| Pattern | Fix |
|---|---|
| `x = x` | Remove self-assignment |
| `_ = fn()` (no error use) | Handle or explicitly document why ignored |
| `var x int = 0` | `var x int` (zero value is implicit) |
| `if x == true` | `if x` |
| `return x; fmt.Println("after")` | Remove unreachable code |
| `int(x)` where x is already int | Remove unnecessary conversion |
| `for i, _ := range s` | `for i := range s` |
| `&bytes.Buffer{}` for strings | Use `strings.Builder` |

## 15. Go 1.21–1.22 Modern Additions

| Pattern | Before | After |
|---|---|---|
| Loop variable capture (1.22) | `for _, v := range items { go func() { use(v) }() }` + `v := v` shadow fix | `for _, v := range items { go func() { use(v) }() }` — each iteration captures its own copy |
| Min/Max builtins (1.21) | `if a < b { return a } else { return b }` | `min(a, b)` / `max(a, b)` |
| Clear builtin (1.21) | `for k := range m { delete(m, k) }` | `clear(m)` — clears maps and slices |
| Structured logging (1.21) | `log.Printf("user=%s action=%s", user, action)` | `slog.Info("action", "user", user, "action", action)` |
| First non-zero value (1.22) | `if preferred != "" { return preferred } else if fallback1 != "" { return fallback1 } ...` | `cmp.Or(preferred, fallback1, fallback2)` |

## Detection Priority
1. **High**: Manual loops replaceable by slices/maps package functions
2. **High**: Pre-1.22 loop variable captures (`v := v`)
3. **Medium**: String concatenation in loops (use strings.Builder)
4. **Medium**: Manual error wrapping without %w
5. **Medium**: Missing context.WithTimeout on external calls
6. **Low**: os.ReadFile/WriteFile vs manual open/read/close

## 15. Gin / Echo Framework Simplifications

| Pattern | Before | After |
|---------|--------|-------|
| Manual JSON response | `json.NewEncoder(w).Encode(data)` | `c.JSON(http.StatusOK, data)` (Gin/Echo) |
| Manual param extraction | `r.URL.Query().Get("id")` + validation | `c.Param("id")` + binding validation |
| Manual middleware | Wrapping handlers with custom function | `r.Use(middleware)` middleware chain |
| Manual request binding | `json.NewDecoder(r.Body).Decode(&req)` + validation | `c.ShouldBindJSON(&req)` with `binding:"required"` tags |
| Manual error responses | `http.Error(w, "msg", 500)` in each handler | Error handling middleware + `c.Error(err)` |
| Manual route groups | Repeated prefix in each route | `v1 := r.Group("/api/v1")` |
