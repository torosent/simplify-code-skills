# Refactoring Strategies Reference

Structural improvement patterns with before/after examples for each strategy.

## Strategies Catalog

| Strategy | When to Apply | Before → After |
|---|---|---|
| Extract Method | Function >30 lines, code block has clear purpose | Move block to named function |
| Inline Method | Method body is as clear as its name, called once | Replace call with body |
| Guard Clauses | Nested if/else with error/edge cases | Early return for edge cases, main logic at base indent |
| Replace Conditional with Polymorphism | Switch on type repeated in multiple places | Interface + implementations |
| Introduce Parameter Object | >3 related parameters | Wrap in record/dataclass/struct |
| Replace Loop with Pipeline | Loop that filters/maps/reduces | Stream/LINQ/comprehension/Array methods |
| Decompose Conditional | Complex boolean expression | Extract to well-named method/variable |
| Consolidate Duplicate Fragments | Same code in all branches of conditional | Move outside conditional |
| Replace Temp with Query | Temporary variable used once | Inline the expression or extract to method |
| Introduce Null Object | Repeated null checks for same object | Null object pattern or Optional/Option type |
| Replace Nested Conditional with Flat | Nested if/else/if | switch/match expression or lookup table |
| Extract Constant | Magic number/string used in logic | Named constant with descriptive name |
| Replace Constructor with Factory | Complex construction logic | Static factory method |

## Detailed Strategies

### Extract Method

**When:** A function exceeds 30 lines or contains a block of code with a clear, describable purpose.

```
// Before
function processOrder(order) {
    // validate
    if (!order.items || order.items.length === 0) {
        throw new Error("Empty order");
    }
    if (!order.customer) {
        throw new Error("No customer");
    }
    for (const item of order.items) {
        if (item.quantity <= 0) {
            throw new Error("Invalid quantity");
        }
    }

    // calculate total
    let total = 0;
    for (const item of order.items) {
        total += item.price * item.quantity;
    }
    if (order.discount) {
        total *= (1 - order.discount);
    }
    total *= 1.08; // tax

    order.total = total;
    order.status = "processed";
    return order;
}

// After
function processOrder(order) {
    validateOrder(order);
    order.total = calculateTotal(order);
    order.status = "processed";
    return order;
}

function validateOrder(order) {
    if (!order.items || order.items.length === 0) throw new Error("Empty order");
    if (!order.customer) throw new Error("No customer");
    for (const item of order.items) {
        if (item.quantity <= 0) throw new Error("Invalid quantity");
    }
}

function calculateTotal(order) {
    let total = order.items.reduce((sum, item) => sum + item.price * item.quantity, 0);
    if (order.discount) total *= (1 - order.discount);
    return total * TAX_RATE;
}
```

### Inline Method

**When:** A method's body is as clear as its name, or it's called only once and adds no abstraction value.

```
// Before
function getRating(driver) {
    return moreThanFiveLateDeliveries(driver) ? 2 : 1;
}
function moreThanFiveLateDeliveries(driver) {
    return driver.lateDeliveries > 5;
}

// After
function getRating(driver) {
    return driver.lateDeliveries > 5 ? 2 : 1;
}
```

### Guard Clauses

**When:** A function has nested if/else blocks handling error or edge cases before the main logic.

```
# Before
def calculate_pay(employee):
    if employee is not None:
        if employee.is_active:
            if employee.hours > 0:
                if employee.rate > 0:
                    return employee.hours * employee.rate
                else:
                    return 0
            else:
                return 0
        else:
            return 0
    else:
        return 0

# After
def calculate_pay(employee):
    if employee is None:
        return 0
    if not employee.is_active:
        return 0
    if employee.hours <= 0 or employee.rate <= 0:
        return 0
    return employee.hours * employee.rate
```

### Replace Conditional with Polymorphism

**When:** The same switch/match on type appears in multiple methods or files.

```
// Before
func area(shape Shape) float64 {
    switch shape.Type {
    case "circle":
        return math.Pi * shape.Radius * shape.Radius
    case "rectangle":
        return shape.Width * shape.Height
    case "triangle":
        return 0.5 * shape.Base * shape.Height
    }
    return 0
}

func perimeter(shape Shape) float64 {
    switch shape.Type {
    case "circle":
        return 2 * math.Pi * shape.Radius
    case "rectangle":
        return 2 * (shape.Width + shape.Height)
    case "triangle":
        return shape.SideA + shape.SideB + shape.SideC
    }
    return 0
}

// After
type Shape interface {
    Area() float64
    Perimeter() float64
}

type Circle struct{ Radius float64 }
func (c Circle) Area() float64      { return math.Pi * c.Radius * c.Radius }
func (c Circle) Perimeter() float64  { return 2 * math.Pi * c.Radius }

type Rectangle struct{ Width, Height float64 }
func (r Rectangle) Area() float64      { return r.Width * r.Height }
func (r Rectangle) Perimeter() float64  { return 2 * (r.Width + r.Height) }
```

### Introduce Parameter Object

**When:** A function takes more than 3 related parameters that travel together.

```
// Before
public void sendEmail(String to, String from, String subject,
                      String body, boolean isHtml, int priority) {
    // ...
}

// After
public record EmailMessage(String to, String from, String subject,
                           String body, boolean isHtml, int priority) {}

public void sendEmail(EmailMessage message) {
    // ...
}
```

### Replace Loop with Pipeline

**When:** A loop filters, maps, or reduces a collection.

```
# Before
result = []
for item in items:
    if item.is_active:
        if item.price > 100:
            result.append(item.name.upper())
result.sort()

# After
result = sorted(
    item.name.upper()
    for item in items
    if item.is_active and item.price > 100
)
```

### Decompose Conditional

**When:** A complex boolean expression is hard to understand at a glance.

```
// Before
if (date.before(SUMMER_START) || date.after(SUMMER_END)) {
    charge = quantity * winterRate + winterServiceCharge;
} else {
    charge = quantity * summerRate;
}

// After
bool isSummer = !date.before(SUMMER_START) && !date.after(SUMMER_END);
if (isSummer) {
    charge = summerCharge(quantity);
} else {
    charge = winterCharge(quantity);
}
```

### Consolidate Duplicate Fragments

**When:** The same code appears in every branch of a conditional.

```
// Before
if (isSpecialDeal) {
    total = price * 0.95;
    send(order);    // duplicate
    log(order);     // duplicate
} else {
    total = price * 0.98;
    send(order);    // duplicate
    log(order);     // duplicate
}

// After
total = isSpecialDeal ? price * 0.95 : price * 0.98;
send(order);
log(order);
```

### Replace Temp with Query

**When:** A temporary variable is assigned once and used only once, adding no clarity, and the expression is short and obvious.

```
// Before
func getDiscount(order Order) float64 {
    basePrice := order.Quantity * order.ItemPrice
    return max(0, basePrice - 100)
}

// After — temp used only once, expression is clear
func getDiscount(order Order) float64 {
    return max(0, order.Quantity*order.ItemPrice - 100)
}
```

**Note:** Keep the temp if the expression is complex, has side effects, or is used multiple times — duplicating the expression hurts both readability and maintainability.

### Introduce Null Object

**When:** Repeated null checks for the same object clutter the code.

```
// Before
String customerName = "Occupant";
if (customer != null) {
    customerName = customer.getName();
}
String plan = "Basic";
if (customer != null) {
    plan = customer.getPlan().getName();
}

// After (using Optional)
String customerName = Optional.ofNullable(customer)
    .map(Customer::getName)
    .orElse("Occupant");
String plan = Optional.ofNullable(customer)
    .map(Customer::getPlan)
    .map(Plan::getName)
    .orElse("Basic");
```

### Replace Nested Conditional with Flat

**When:** Deeply nested if/else/if chains can be flattened to a switch, match, or lookup.

```
// Before
func statusMessage(code int) string {
    if code == 200 {
        return "OK"
    } else {
        if code == 404 {
            return "Not Found"
        } else {
            if code == 500 {
                return "Server Error"
            } else {
                return "Unknown"
            }
        }
    }
}

// After
func statusMessage(code int) string {
    messages := map[int]string{
        200: "OK",
        404: "Not Found",
        500: "Server Error",
    }
    if msg, ok := messages[code]; ok {
        return msg
    }
    return "Unknown"
}
```

### Extract Constant

**When:** A magic number or string appears in logic without explanation.

```
# Before
if response.status_code == 429:
    time.sleep(60)
    retry()

if len(password) < 8:
    raise ValueError("Too short")

# After
RATE_LIMIT_STATUS = 429
RATE_LIMIT_COOLDOWN_SECONDS = 60
MIN_PASSWORD_LENGTH = 8

if response.status_code == RATE_LIMIT_STATUS:
    time.sleep(RATE_LIMIT_COOLDOWN_SECONDS)
    retry()

if len(password) < MIN_PASSWORD_LENGTH:
    raise ValueError("Too short")
```

### Replace Constructor with Factory

**When:** Construction logic is complex, requires validation, or needs to return different subtypes.

```
// Before
public class Connection {
    public Connection(String host, int port, String protocol,
                      int timeout, boolean useSsl, int retries) {
        if (protocol.equals("https")) useSsl = true;
        if (timeout <= 0) timeout = 30;
        if (retries < 0) retries = 3;
        // ... complex initialization
    }
}

// After
public class Connection {
    private Connection(Config config) { /* simple assignment */ }

    public static Connection create(String host, int port) {
        return new Connection(Config.withDefaults(host, port));
    }

    public static Connection createSecure(String host, int port) {
        return new Connection(Config.withDefaults(host, port).withSsl());
    }
}
```

## Choosing the Right Strategy

1. **Start with guard clauses** — they're the simplest and highest-impact refactoring for nested code
2. **Extract methods** for any code block you can name — if you can describe what it does in a short phrase, it should be a function
3. **Replace loops with pipelines** when the intent is filter/map/reduce — the pipeline makes the data flow explicit
4. **Introduce parameter objects** early — they prevent parameter lists from growing further
5. **Defer polymorphism** until you see the same switch in 2+ places — don't over-abstract prematurely
