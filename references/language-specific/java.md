# Java Code Simplification Patterns (Java 17–21+)

> Dense reference for AI agents. Each section: verbose pattern → modern alternative.

---

## 1. Streams vs Manual Loops

| Pattern | Before | After |
|---|---|---|
| Filter | `List<T> r=new ArrayList<>(); for(T x:list) if(pred(x)) r.add(x);` | `list.stream().filter(this::pred).toList()` |
| Map | `List<R> r=new ArrayList<>(); for(T x:list) r.add(f(x));` | `list.stream().map(this::f).toList()` |
| Find | `T r=null; for(T x:list) if(pred(x)){r=x;break;}` | `list.stream().filter(this::pred).findFirst()` |
| AnyMatch | `boolean found=false; for(T x:list) if(pred(x)){found=true;break;}` | `list.stream().anyMatch(this::pred)` |
| Collect | `List<T> r=new ArrayList<>(); for(T x:src) r.add(x);` | `src.stream().collect(Collectors.toList())` or `.toList()` (16+) |
| GroupBy | `Map<K,List<V>> m=new HashMap<>(); for(V v:list){m.computeIfAbsent(key(v),k->new ArrayList<>()).add(v);}` | `list.stream().collect(Collectors.groupingBy(this::key))` |
| Partition | Manual boolean grouping | `list.stream().collect(Collectors.partitioningBy(this::pred))` |
| Join | `StringBuilder sb=new StringBuilder(); for(String s:list){if(sb.length()>0)sb.append(",");sb.append(s);}` | `String.join(",", list)` or `list.stream().collect(Collectors.joining(","))` |
| FlatMap | `for(List<T> inner:outer) for(T x:inner) result.add(x);` | `outer.stream().flatMap(Collection::stream).toList()` |
| Reduce | `int sum=0; for(int x:list) sum+=x;` | `list.stream().reduce(0, Integer::sum)` or `mapToInt(…).sum()` |
| Distinct | Manual `Set<T>` dedup loop | `list.stream().distinct().toList()` |
| Sort | `list.sort((a,b)->a.getName().compareTo(b.getName()));` | `list.sort(Comparator.comparing(T::getName))` |
| ToMap | Manual loop into `HashMap` | `list.stream().collect(Collectors.toMap(T::key, T::val))` |
| Parallel | Manual thread splitting | `list.parallelStream().map(…).toList()` ⚠️ **Not a simplification** — `parallelStream()` is a performance optimization that introduces thread-safety requirements. All lambdas and shared state must be thread-safe. Only use for CPU-bound work on large datasets after benchmarking. |
| Primitives | Boxing in `Stream<Integer>` | `IntStream.range(0,n)` / `LongStream.of(…)` |
| Factories | `Arrays.asList(a,b).stream()` | `Stream.of(a,b)` / `Stream.iterate(seed, op)` / `Stream.generate(supplier)` |

> ⚠️ **Streams + checked exceptions**: Converting loops to streams prevents throwing checked exceptions from lambdas. If the loop body throws a checked exception, you must either wrap it in an unchecked exception inside the lambda (`throw new UncheckedIOException(e)`) or use a utility like `sneakyThrow`. This is a significant semantic difference — do not blindly convert loops that throw checked exceptions.

## 2. Optional vs Null Checks

| Pattern | Before | After |
|---|---|---|
| OrElse | `if(x!=null) return x; else return def;` | `Optional.ofNullable(x).orElse(def)` ⚠️ `orElse()` eagerly evaluates its argument. Use `orElseGet(() -> expensiveDefault())` when the default is expensive to compute. |
| Nested null | `if(a!=null){B b=a.getB();if(b!=null) return b.getC();}return null;` | `Optional.ofNullable(a).map(A::getB).map(B::getC).orElse(null)` |
| Map | `if(x!=null) return transform(x); return null;` | `Optional.ofNullable(x).map(this::transform).orElse(null)` |
| OrElseThrow | `if(x==null) throw new Ex(); return x;` | `Optional.ofNullable(x).orElseThrow(Ex::new)` |
| IfPresent | `if(opt.isPresent()) use(opt.get());` | `opt.ifPresent(this::use)` |
| Fallback | `Optional<T> r=primary(); if(r.isEmpty()) r=secondary();` | `primary().or(this::secondary)` (9+) |
| Stream | `opt.isPresent()?Stream.of(opt.get()):Stream.empty()` | `opt.stream()` (9+) |

## 3. Records (Java 16+)

| Pattern | Before | After |
|---|---|---|
| POJO | Class with fields, constructor, getters, `equals`, `hashCode`, `toString` (50+ lines) | `record Point(int x, int y) {}` |
| Validation | Validation in constructor body | `record Range(int lo, int hi) { Range { if(lo>hi) throw new IllegalArgumentException(); } }` (compact constructor) |
| Local data | Inner class for method-scoped tuples | `record Pair<A,B>(A first, B second) {}` inside method |
| Deconstruct | `if(obj instanceof Point p) { int x=p.x(); int y=p.y(); }` | `if(obj instanceof Point(int x, int y)) { … }` (21) |

## 4. Sealed Classes (Java 17+)

| Pattern | Before | After |
|---|---|---|
| Hierarchy | `abstract class Shape {}` + unknown subclasses | `sealed interface Shape permits Circle, Rect {}` |
| ADT | Visitor pattern for type dispatch | `sealed interface Expr permits Lit, Add {} record Lit(int v) implements Expr {} record Add(Expr a, Expr b) implements Expr {}` |
| Exhaustive switch | `if/else instanceof` chain with default | `switch(shape) { case Circle c -> …; case Rect r -> …; }` — compiler-checked exhaustive |

## 5. Pattern Matching

| Pattern | Before | After |
|---|---|---|
| instanceof | `if(obj instanceof String){String s=(String)obj;use(s);}` | `if(obj instanceof String s) { use(s); }` (16+) |
| Type switch | `if/else instanceof` chain | `switch(obj){case Integer i->…;case String s->…;default->…;}` (21) |
| Guard | Nested `if` inside case | `case String s when s.length()>5 -> …` (21) |
| Record pattern | Extract then access fields | `case Point(int x, int y) -> x + y` (21) |
| Null in switch | Separate null check before switch | `case null -> handleNull();` (21) |

## 6. Switch Expressions (Java 14+)

| Pattern | Before | After |
|---|---|---|
| Arrow | `switch(d){case MON: r="M"; break; …}` | `var r = switch(d){ case MON -> "M"; … };` |
| Multi-label | Separate `case A: case B:` | `case A, B -> …` |
| Yield | `switch` statement assigning variable in each case | `var r = switch(x){ case A -> val; default -> { complex(); yield v; } };` |

## 7. Text Blocks & Strings

| Pattern | Before | After |
|---|---|---|
| Multi-line | `"line1\n"+"line2\n"+"line3"` | `"""\n    line1\n    line2\n    line3"""` (15+) |
| JSON/SQL | Escaped quotes in concatenation | `"""\n    {"name": "%s"}\n    """.formatted(name)` |
| Format | `String.format("Hello %s", name)` | `"Hello %s".formatted(name)` (15+) |

## 8. Type Inference (`var`, Java 10+)

| Pattern | Before | After |
|---|---|---|
| Constructor | `HashMap<String,List<Integer>> m = new HashMap<String,List<Integer>>();` | `var m = new HashMap<String,List<Integer>>();` |
| Try resource | `InputStream is = new FileInputStream(f);` | `var is = new FileInputStream(f);` |
| ⚠️ Avoid | Method returns, unclear types | Keep explicit types for API boundaries & ambiguous expressions |

## 9. Try-with-Resources

| Pattern | Before | After |
|---|---|---|
| Basic | `InputStream is=…; try{use(is);}finally{is.close();}` | `try(var is=…){ use(is); }` |
| Existing var | `InputStream is=open(); try(InputStream is2=is){…}` | `try(is){…}` (9+, effectively final) |
| Multiple | Nested try-finally blocks | `try(var a=…; var b=…){ … }` |

## 10. Collections & Iteration

| Pattern | Before | After |
|---|---|---|
| Index loop | `for(int i=0;i<list.size();i++){T x=list.get(i);…}` | `for(T x : list) { … }` or `list.forEach(…)` |
| Immutable list | `Collections.unmodifiableList(new ArrayList<>(Arrays.asList(a,b)))` | `List.of(a,b)` (9+) |
| Copy | `Collections.unmodifiableList(new ArrayList<>(src))` | `List.copyOf(src)` (10+) |
| Small map | Manual `put()` calls | `Map.of(k1,v1, k2,v2)` or `Map.ofEntries(Map.entry(k,v),…)` (9+) |
| Indexed stream | Manual index counter | `IntStream.range(0,list.size()).mapToObj(i->…)` |
| Unmod collect | `.collect(Collectors.toList())` → wrap | `.collect(Collectors.toUnmodifiableList())` (10+) or `.toList()` (16+) |

## 11. Lambdas & Method References

| Pattern | Before | After |
|---|---|---|
| Anon class | `new Runnable(){public void run(){doIt();}}` | `(Runnable) this::doIt` or `() -> doIt()` |
| Wrapper lambda | `x -> x.toString()` | `Object::toString` |
| Constructor ref | `x -> new Foo(x)` | `Foo::new` |
| Comparator | `(a,b)->a.getName().compareTo(b.getName())` | `Comparator.comparing(T::getName)` |
| Chained sort | Multiple comparator fields | `Comparator.comparing(T::getA).thenComparing(T::getB)` |

## 12. Concurrency Modernization

| Pattern | Before | After |
|---|---|---|
| Async task | `executor.submit(()->{ return compute(); })` + `future.get()` | `CompletableFuture.supplyAsync(this::compute).thenApply(…)` |
| Callbacks | Nested callback handlers | `.thenApply(…).thenCompose(…).exceptionally(…)` |
| Virtual threads | `new Thread(runnable).start()` or thread pool | `Thread.ofVirtual().start(runnable)` (21) |
| VT executor | `Executors.newFixedThreadPool(n)` for I/O tasks | `Executors.newVirtualThreadPerTaskExecutor()` (21) |
| Synchronization | `synchronized(lock){…}` for simple state | `ReentrantLock` / `ConcurrentHashMap` / atomic classes |

## 13. Error Handling

| Pattern | Before | After |
|---|---|---|
| Multi-catch | `catch(IOException e){h();}catch(SQLException e){h();}` | `catch(IOException \| SQLException e){ h(); }` |
| Rethrow | `catch(Ex e){throw new RuntimeException(e.getMessage());}` | `catch(Ex e){throw new RuntimeException(e);}` (preserve cause) |
| Unnecessary | `try{…}catch(Ex e){throw e;}` | Remove try-catch entirely |
| Unchecked IO | `catch(IOException e){throw new RuntimeException(e);}` | `throw new UncheckedIOException(e)` |

## 14. Miscellaneous

| Pattern | Before | After |
|---|---|---|
| Equals | Manual null-safe `if(a==null?b==null:a.equals(b))` | `Objects.equals(a, b)` |
| HashCode | Manual prime-based hash | `Objects.hash(f1, f2, f3)` |
| Null check | `if(x==null) throw new NullPointerException("x");` | `Objects.requireNonNull(x, "x")` |
| BigDecimal | `new BigDecimal(0.1)` (imprecise) | `BigDecimal.valueOf(0.1)` |
| Deprecation | `@Deprecated` | `@Deprecated(since="17", forRemoval=true)` (9+) |
| String to num | `Integer.valueOf(s).intValue()` | `Integer.parseInt(s)` |

## 15. Sequenced Collections (Java 21)

| Pattern | Before | After |
|---|---|---|
| First element | `list.get(0)` | `list.getFirst()` |
| Last element | `list.get(list.size()-1)` | `list.getLast()` |
| Reversed view | `Collections.reverse(new ArrayList<>(list))` | `list.reversed()` |

## 16. Map Utilities

| Pattern | Before | After |
|---|---|---|
| Get or create | `List<V> l = map.get(key); if (l == null) { l = new ArrayList<>(); map.put(key, l); }` | `map.computeIfAbsent(key, k -> new ArrayList<>())` |
| Increment counter | `map.put(key, map.getOrDefault(key, 0) + 1);` | `map.merge(key, 1, Integer::sum)` |
| Safe get | `Integer v = map.get(key); if (v == null) v = 0;` | `map.getOrDefault(key, 0)` |

## Detection Priority
1. **High**: Manual loops → Stream operations
2. **High**: Null check chains → Optional
3. **High**: POJO boilerplate → Records (Java 16+)
4. **Medium**: instanceof + cast → Pattern matching (Java 16+)
5. **Medium**: Traditional switch → Switch expressions (Java 14+)
6. **Medium**: Anonymous classes → Lambdas
7. **Low**: String concat → Text blocks
8. **Low**: Explicit types → var (when obvious)

## 15. Spring Boot Simplifications

| Pattern | Before | After |
|---------|--------|-------|
| Field injection | `@Autowired private Service svc;` | Constructor injection: `Service svc; MyClass(Service svc) { this.svc = svc; }` (or `@RequiredArgsConstructor` with Lombok) |
| Explicit controller | `@Controller` + `@ResponseBody` on every method | `@RestController` |
| Manual repository queries | Custom SQL for simple CRUD | Spring Data `JpaRepository` method naming: `findByNameAndStatus(name, status)` |
| Manual property binding | `@Value("${prop}")` on each field | `@ConfigurationProperties(prefix="app")` on a record |
| Exception handling | try/catch in every controller | `@ControllerAdvice` + `@ExceptionHandler` |
| Manual mapper | Manual field-by-field DTO mapping | MapStruct `@Mapper` interface |
